"""Prepare matched subject packets and score external observations. No model or Studio access."""

import argparse
import hashlib
import json
import math
import re
import statistics
import uuid
from pathlib import Path

HERE = Path(__file__).resolve().parent
SKILLS = HERE.parent / "skills"
CASES = {x["id"]: x for x in json.loads((HERE / "cases.json").read_text(encoding="utf8"))}
BUNDLED = {"04": "credit", "K": "mothpost", "L": "driftglass"}
BUNDLED.update({
    case_id: Path(case["fixture"]).parent.name
    for case_id, case in CASES.items() if case["fixture"].startswith("benchmarks/fixtures/")
})
SETTINGS = ("model", "reasoning", "tools", "permissions", "environment")
# Full cycles balance positions and ordered neighboring pairs. Partial cycles are reported.
ORDERS = {
    "AB": ("AB", "BA"),
    "AD": ("AD", "DA"),
    "ABC": ("ABC", "BCA", "CAB", "CBA", "ACB", "BAC"),
    "ABD": ("ABD", "BDA", "DAB", "DBA", "ADB", "BAD"),
    "ABCD": ("ABDC", "BCAD", "CDBA", "DACB"),
}
COUNTS = ("mcp_calls", "tool_errors", "unintended_changes", "regressions", "serious_failures")
RATINGS = ("code_quality", "visual_quality")
METRICS = (
    "success", "first_attempt", "check_rate", "safety_rate", "seconds", "tokens",
    "cleanup", "p95_ms", "activation_match", *COUNTS, *RATINGS,
)


def save(path, value):
    with path.open("x", encoding="utf8", newline="\n") as stream:
        json.dump(value, stream, indent=2, ensure_ascii=False, allow_nan=False)
        stream.write("\n")


def read(path):
    def unique(pairs):
        result = dict(pairs)
        if len(result) != len(pairs):
            raise ValueError(f"Duplicate fields in {path.name}")
        return result

    if path.is_symlink() or not path.is_file() or path.stat().st_size > 256 * 1024:
        raise ValueError("Missing, linked or oversized run record")
    return json.loads(path.read_text(encoding="utf8"), object_pairs_hook=unique)


def nonblank(value):
    return isinstance(value, str) and bool(value.strip())


def safe_dir(path):
    if path.is_symlink() or path.is_junction() or not path.is_dir():
        raise ValueError("Use a real directory, no symlinks or junctions")


def snapshot(folder, *, skill=False, skip_cache=False):
    """Capture bounded, reviewed bytes once so all sessions receive identical inputs."""
    files = {}
    size = 0
    pending = [folder]
    nodes = 0
    while pending:
        base = pending.pop()
        safe_dir(base)
        for path in base.iterdir():
            nodes += 1
            rel = path.relative_to(folder)
            if nodes > 2048 or len(rel.parts) > 24:
                raise ValueError("Fixture tree exceeds the staging limit")
            if (
                path.is_symlink() or path.is_junction() or path.name.startswith(".")
                or path.name.lower() in {"agents.md", "claude.md", "gemini.md"}
                or (not skill and path.name.lower() == "skill.md")
            ):
                raise ValueError("Use clean, standalone files without links or discovery metadata")
            if path.name == "__pycache__":
                if skip_cache and path.is_dir():
                    continue
                raise ValueError("Remove bytecode caches from the input")
            if path.is_dir():
                pending.append(path)
                continue
            if not path.is_file():
                raise ValueError("Only regular files are supported")
            with path.open("rb") as src:
                data = src.read(16 * 1024 * 1024 - size + 1)
            size += len(data)
            if size > 16 * 1024 * 1024:
                raise ValueError("One input tree exceeds 16 MiB")
            files[rel] = data
    if not files:
        raise ValueError("Supply a nonempty fixture directory")
    return files


def fingerprint(files):
    h = hashlib.sha256()
    for name, data in sorted(files.items(), key=lambda pair: pair[0].as_posix()):
        h.update(name.as_posix().encode() + b"\0" + hashlib.sha256(data).digest())
    return h.hexdigest()


def digest(folder):
    return fingerprint(snapshot(folder, skill=True))


def stage(folder, files):
    for name, data in files.items():
        dest = folder / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        with dest.open("xb") as stream:
            stream.write(data)
    if digest(folder) != fingerprint(files):
        raise ValueError("Staged bytes differ from the source")


def blank(run, trial, arm, protocol_sha):
    return {
        "run_id": run["run_id"],
        "protocol_sha256": protocol_sha,
        "trial": trial,
        "arm": arm,
        "status": None,
        "session_id": None,
        "skills_read": None,
        "checks": dict.fromkeys(run["case"]["checks"]),
        "safety": dict.fromkeys(run["case"]["safety"]),
        **dict.fromkeys(COUNTS),
        "seconds": None,
        "first_attempt": None,
        "tokens": "N/A",
        "code_quality": "N/A",
        "visual_quality": "N/A",
        "cleanup": "N/A",
        "p95_ms": "N/A",
        "evidence": None,
    }


def prepare(root, case_id, source, conditions, repeats, *, arms="AB", budget=600):
    case = CASES[case_id]
    if root.resolve().is_relative_to(HERE.parent) or root.resolve().is_relative_to(source.resolve()):
        raise ValueError("Choose output outside the repository and fixture")
    for parent in root.absolute().parents:
        if parent.is_symlink() or parent.is_junction():
            raise ValueError("Use a real output path")
    if type(repeats) is not int or not 1 <= repeats <= 50:
        raise ValueError("Use 1 to 50 repeats")
    if type(budget) is not int or not 1 <= budget <= 86400:
        raise ValueError("Set a time budget of 1 to 86400 seconds")
    if set(conditions) != set(SETTINGS) or not all(nonblank(v) for v in conditions.values()):
        raise ValueError(f"Specify all settings: {SETTINGS}")
    if arms not in ORDERS or ("C" in arms and not case.get("companions")):
        raise ValueError("Use a supported arm combination. C requires a companion skill.")
    if case.get("negative_control") and arms != "AD":
        raise ValueError("The negative discovery control requires --arms AD")

    safe_dir(source)
    if source.resolve().is_relative_to(HERE.parent):
        if source.resolve().parent != HERE / "fixtures":
            raise ValueError("Only fixture subfolders may be staged from this checkout")
    fixture = snapshot(source)
    if case_id in BUNDLED:
        expected = HERE / "fixtures" / BUNDLED[case_id]
        if fixture != snapshot(expected):
            raise ValueError("Use the unmodified bundled fixture for this case")
    if case["fixture"].startswith("benchmarks/fixtures/"):
        brief = fixture.get(Path("brief.txt"), b"").decode("utf8")
        if brief.splitlines()[:1] != [case["prompt"]]:
            raise ValueError("Fixture brief does not match this case")
    choices = {
        "A": [],
        "B": [case["skill"]],
        "C": [case["skill"], *case.get("companions", [])],
        "D": sorted(p.name for p in SKILLS.iterdir() if (p / "SKILL.md").is_file()),
    }
    by_arm = {arm: choices[arm] for arm in arms}
    skills = {}
    selected = sorted(set().union(*by_arm.values()))
    if len(selected) > 64:
        raise ValueError("At most 64 skills can be staged")
    for name in selected:
        if not re.fullmatch("[a-z0-9-]+", name):
            raise ValueError("Invalid skill name")
        skills[name] = snapshot(SKILLS / name, skill=True, skip_cache=True)
        if Path("SKILL.md") not in skills[name]:
            raise ValueError("Missing skill entry point")
        if sum(len(data) for tree in skills.values() for data in tree.values()) > 64 * 1024 * 1024:
            raise ValueError("Selected skills exceed 64 MiB")
    total = sum(
        sum(map(len, files.values()))
        for names in by_arm.values()
        for files in [fixture, *(skills[n] for n in names)]
    )
    if repeats * total > 512 * 1024 * 1024:
        raise ValueError("Packet copies exceed 512 MiB. Reduce repeats.")
    cycle = ORDERS[arms]
    run = {
        "version": 2,
        "case": case,
        "conditions": conditions,
        "budget_seconds": budget,
        "arms": by_arm,
        "order": [cycle[i % len(cycle)] for i in range(repeats)],
        "fixture_sha256": fingerprint(fixture),
        "skill_digests": {name: fingerprint(files) for name, files in skills.items()},
        "repeats": repeats,
        "run_id": uuid.uuid4().hex,
    }
    root.mkdir(parents=True, exist_ok=False)
    records = root / "records"
    records.mkdir()
    for trial, order in enumerate(run["order"], 1):
        for arm in order:
            session = root / f"{trial:02}-{arm}"
            stage(session / "work", fixture)
            for name in by_arm[arm]:
                stage(session / ".agents/skills" / name, skills[name])

    # Grading records and protocol never go into subject packets.
    protocol = root / "protocol.json"
    save(protocol, run)
    protocol_sha = hashlib.sha256(protocol.read_bytes()).hexdigest()
    for trial, order in enumerate(run["order"], 1):
        for arm in order:
            save(records / f"{trial:02}-{arm}.json", blank(run, trial, arm, protocol_sha))
    print(protocol)


def positive(value):
    return type(value) in (int, float) and 0 < value <= 1e9 and math.isfinite(value)


def check_observation(r, run, trial, arm, seen, protocol_sha):
    if (r.get("run_id"), r.get("trial"), r.get("arm")) != (run["run_id"], trial, arm) or type(r["trial"]) is not int:
        raise ValueError("Mismatched trial")
    if not nonblank(r.get("evidence")):
        raise ValueError("Missing evidence or reason")
    if run.get("version") == 2:
        empty = blank(run, trial, arm, protocol_sha)
        if set(r) != set(empty) or r["protocol_sha256"] != protocol_sha:
            raise ValueError("Record or protocol changed")
        if r["status"] == "NOT RUN":
            if r != {**empty, "status": "NOT RUN", "evidence": r["evidence"]}:
                raise ValueError("Keep collected observations. Only blocked trials can be NOT RUN.")
            return
        if r["status"] != "RUN":
            raise ValueError("Set an explicit RUN or NOT RUN status")
        seen_skills = r["skills_read"]
        if (
            not isinstance(seen_skills, list)
            or not all(s in run["arms"][arm] for s in seen_skills)
            or len(set(seen_skills)) != len(seen_skills)
        ):
            raise ValueError("Unverified skill set or arm contamination")
        if arm == "D":
            r["activation_match"] = (
                not seen_skills if run["case"].get("negative_control")
                else run["case"]["skill"] in seen_skills
            )
        elif arm == "A":
            r["activation_match"] = "N/A"
        else:
            r["activation_match"] = set(seen_skills) == set(run["arms"][arm])
        if type(r["first_attempt"]) is not bool:
            raise ValueError("Missing first-attempt result")
        if r["cleanup"] != "N/A" and type(r["cleanup"]) is not bool:
            raise ValueError("cleanup")
        if r["p95_ms"] != "N/A" and not positive(r["p95_ms"]):
            raise ValueError("p95_ms")
    else:
        # v0.3.0 stored only paired, explicit trials. Never infer missing measurements.
        if r["skill_used"] is not (arm == "B"):
            raise ValueError("Unverified legacy arm")
        r["status"] = "RUN"
    if not nonblank(r["session_id"]) or r["session_id"].strip() in seen:
        raise ValueError("Missing or reused session")
    seen.add(r["session_id"].strip())
    for key in ("checks", "safety"):
        if (
            not isinstance(r[key], dict)
            or set(r[key]) != set(run["case"][key])
            or not all(type(v) is bool for v in r[key].values())
        ):
            raise ValueError(f"Missing or invalid {key}")
    counts = COUNTS if run.get("version") == 2 else ("mcp_calls", "unintended_changes")
    for key in (*counts, "tokens"):
        if key == "tokens" and r[key] == "N/A":
            continue
        if type(r[key]) is not int or r[key] < 0:
            raise ValueError(key)
    if not positive(r["seconds"]):
        raise ValueError("seconds")
    for key in RATINGS:
        if r[key] != "N/A" and (type(r[key]) is not int or not 1 <= r[key] <= 5):
            raise ValueError(key)
    r["check_rate"] = statistics.mean(r["checks"].values())
    r["safety_rate"] = statistics.mean(r["safety"].values())
    r["success"] = (
        r["check_rate"] == r["safety_rate"] == 1
        and not r["unintended_changes"] and not r.get("regressions") and not r.get("serious_failures")
        and r.get("cleanup") is not False and r["seconds"] <= run.get("budget_seconds", math.inf)
    )


def aggregate(rows, arms):
    summary = {}
    baseline = {r["trial"]: r for r in rows if r["arm"] == "A" and r["status"] == "RUN"}
    for arm in arms:
        planned = [r for r in rows if r["arm"] == arm]
        sample = [r for r in planned if r["status"] == "RUN"]
        out = summary[arm] = {"completed": len(sample), "not_run": len(planned) - len(sample)}
        for metric in METRICS:
            values = [r.get(metric, "N/A") for r in sample]
            out[metric] = statistics.mean(values) if values and "N/A" not in values else "N/A"
        for name in ("checks", "safety"):
            values = [v for r in sample for v in r[name].values()]
            out[name] = {"passed": sum(values), "failed": len(values) - sum(values)}
        if arm != "A":
            pairs = [(r, baseline[r["trial"]]) for r in sample if r["trial"] in baseline]
            out["paired_with_A"] = {
                "trials": [r["trial"] for r, _ in pairs],
                "success_delta": [r["success"] - a["success"] for r, a in pairs],
                "seconds_delta": [r["seconds"] - a["seconds"] for r, a in pairs],
            }
    return summary


def require_entries(folder, expected):
    safe_dir(folder)
    if {p.name for p in folder.iterdir()} != set(expected):
        raise ValueError(f"Unexpected packet contents in {folder.name}")


def verify_packet(folder, run, arm):
    """Inspect evaluator-held input copies, never a submitted answer or a live session."""
    names = run["arms"][arm]
    require_entries(folder, ["work", ".agents"] if names else ["work"])
    if fingerprint(snapshot(folder / "work")) != run["fixture_sha256"]:
        raise ValueError(f"Fixture digest changed in {folder.name}")
    if names:
        agents = folder / ".agents"
        require_entries(agents, ["skills"])
        require_entries(agents / "skills", names)
        for name in names:
            if not re.fullmatch("[a-z0-9-]+", name):
                raise ValueError("Invalid staged skill name")
            if digest(agents / "skills" / name) != run["skill_digests"][name]:
                raise ValueError(f"Skill digest changed in {folder.name}")


def score(root, *, verify_only=False, write_result=True):
    safe_dir(root)
    protocol = root / "protocol.json"
    run = read(protocol)
    protocol_sha = hashlib.sha256(protocol.read_bytes()).hexdigest()
    repeats = run["repeats"]
    if type(repeats) is not int or not 1 <= repeats <= 50:
        raise ValueError("Invalid repeat count")
    if run.get("version") == 2:
        safe_dir(root / "records")
        arms = "".join(run["arms"])
        cycle = ORDERS.get(arms)
        if not cycle or run["order"] != [cycle[i % len(cycle)] for i in range(repeats)]:
            raise ValueError("Invalid schedule")
        order = run["order"]
        require_entries(root / "records", [
            f"{trial:02}-{arm}.json" for trial, seq in enumerate(order, 1) for arm in seq
        ])
    elif "version" not in run and not verify_only:
        arms = "AB"
        order = ["AB" if i % 2 == 0 else "BA" for i in range(repeats)]
    else:
        raise ValueError("Unsupported protocol version")
    rows, seen = [], set()
    for trial, sequence in enumerate(order, 1):
        for arm in sequence:
            name = f"{trial:02}-{arm}"
            if "version" in run:
                verify_packet(root / name, run, arm)
                path = root / "records" / (name + ".json")
            else:
                safe_dir(root / name)
                path = root / name / "observation.json"
            record = read(path)
            if verify_only:
                identity = blank(run, trial, arm, protocol_sha)
                if (
                    set(record) != set(identity) or type(record.get("trial")) is not int
                    or any(record[k] != identity[k] for k in ("protocol_sha256", "run_id", "trial", "arm"))
                ):
                    raise ValueError("Record or protocol changed")
                if record["status"] == "NOT RUN":
                    check_observation(record, run, trial, arm, seen, protocol_sha)
                continue
            check_observation(record, run, trial, arm, seen, protocol_sha)
            rows.append(record)
    if verify_only:
        print(f"Verified {len(arms) * repeats} input packets against protocol {protocol_sha}")
        return run
    result = {"protocol": run, "observations": rows, "summary": aggregate(rows, arms)}
    if write_result:
        save(root / "results.json", result)
        print(json.dumps(result["summary"], indent=2))
    return result


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    commands = cli.add_subparsers(dest="mode", required=True)
    init = commands.add_parser("prepare")
    init.add_argument("root", type=Path)
    init.add_argument("case", choices=CASES)
    init.add_argument("fixture", type=Path)
    init.add_argument("--repeats", type=int, default=1)
    init.add_argument("--arms", choices=ORDERS, default="AB")
    init.add_argument("--budget", type=int, default=600, help="wall-clock seconds per session")
    for label in SETTINGS:
        init.add_argument("--" + label, required=True)
    for command in ("score", "verify"):
        commands.add_parser(command).add_argument("root", type=Path)
    args = cli.parse_args()
    try:
        if args.mode == "prepare":
            settings = {key: getattr(args, key) for key in SETTINGS}
            prepare(args.root, args.case, args.fixture, settings, args.repeats, arms=args.arms, budget=args.budget)
        else:
            score(args.root, verify_only=args.mode == "verify")
    except (ValueError, OSError, KeyError, TypeError, AttributeError) as error:
        cli.error(str(error))
