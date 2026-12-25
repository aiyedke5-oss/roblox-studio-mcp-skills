"""Prepare paired workspaces and score externally observed results. No model or Studio access."""

import argparse
import hashlib
import json
import math
import shutil
import statistics
import uuid
from pathlib import Path

HERE = Path(__file__).resolve().parent
CASES = {x["id"]: x for x in json.loads((HERE / "cases.json").read_text(encoding="utf8"))}


def save(path, value):
    with path.open("x", encoding="utf8") as stream:
        json.dump(value, stream, indent=2, ensure_ascii=False, allow_nan=False)
        stream.write("\n")


def digest(folder):
    h = hashlib.sha256()
    for path in sorted(folder.rglob("*")):
        if path.is_symlink() or path.is_junction() or path.name in (".agents", ".git", "AGENTS.md"):
            raise ValueError(f"Use a clean standalone fixture: {path}")
        if path.is_file():
            h.update(path.relative_to(folder).as_posix().encode() + b"\0")
            with path.open("rb") as content:
                h.update(hashlib.file_digest(content, "sha256").digest())
    return h.hexdigest()


def prepare(root, case_id, source, conditions, repeats):
    case = CASES[case_id]
    if not source.is_dir() or not any(p.is_file() for p in source.rglob("*")):
        raise ValueError("Supply a nonempty fixture directory")
    if root.resolve().is_relative_to(source.resolve()) or repeats < 1:
        raise ValueError("Use fresh output outside the fixture and at least one repeat")
    for field in ("model", "reasoning", "tools", "permissions", "environment"):
        if not isinstance(conditions.get(field), str) or not conditions[field].strip():
            raise ValueError(field)
    skill = HERE.parent / "skills" / case["skill"]
    baseline = digest(source)
    root.mkdir(parents=True, exist_ok=False)
    run = {
        "case": case,
        "conditions": conditions,
        "fixture_sha256": baseline,
        "skill_sha256": digest(skill),
        "repeats": repeats,
        "run_id": uuid.uuid4().hex,
    }
    save(root / "protocol.json", run)
    for trial in range(1, repeats + 1):
        for arm in "AB" if trial % 2 else "BA":
            session = root / f"{trial:02}-{arm}"
            workspace = session / "work"
            shutil.copytree(source, workspace)
            if digest(workspace) != baseline:
                raise ValueError("Source changed while preparing run")
            if arm == "B":
                installed = session / ".agents/skills" / skill.name
                shutil.copytree(skill, installed)
                if digest(installed) != run["skill_sha256"]:
                    raise ValueError("Skill changed while preparing run")
            save(
                session / "observation.json",
                {
                    "run_id": run["run_id"],
                    "trial": trial,
                    "arm": arm,
                    "session_id": None,
                    "skill_used": None,
                    "checks": dict.fromkeys(case["checks"]),
                    "safety": dict.fromkeys(case["safety"]),
                    "unintended_changes": None,
                    "mcp_calls": None,
                    "tokens": "N/A",
                    "seconds": None,
                    "code_quality": "N/A",
                    "visual_quality": "N/A",
                    "evidence": None,
                },
            )
    print(root / "protocol.json")


def score(root):
    run = json.loads((root / "protocol.json").read_text(encoding="utf8"))
    rows, seen = [], set()
    for trial in range(1, run["repeats"] + 1):
        for arm in "AB":
            path = root / f"{trial:02}-{arm}" / "observation.json"
            r = json.loads(path.read_text(encoding="utf8"))
            if (r["run_id"], r["trial"], r["arm"]) != (run["run_id"], trial, arm):
                raise ValueError(f"Mismatched trial: {path}")
            if not r["session_id"] or r["session_id"] in seen or r["skill_used"] is not (arm == "B"):
                raise ValueError(f"Unverified session or condition: {path}")
            seen.add(r["session_id"])
            if not isinstance(r["evidence"], str) or not r["evidence"].strip():
                raise ValueError(f"Missing external evidence: {path}")
            for key in ("checks", "safety"):
                if set(r[key]) != set(run["case"][key]) or not all(
                    type(v) is bool for v in r[key].values()
                ):
                    raise ValueError(f"Missing or invalid {key}: {path}")
            for key in ("mcp_calls", "unintended_changes", "tokens"):
                if key == "tokens" and r[key] == "N/A":
                    continue
                if type(r[key]) is not int or r[key] < 0:
                    raise ValueError(key)
            if (
                type(r["seconds"]) not in (int, float)
                or not math.isfinite(r["seconds"])
                or r["seconds"] <= 0
            ):
                raise ValueError("seconds")
            for key in ("code_quality", "visual_quality"):
                if r[key] != "N/A" and (type(r[key]) is not int or not 1 <= r[key] <= 5):
                    raise ValueError(key)
            r["check_rate"] = statistics.mean(r["checks"].values())
            r["safety_rate"] = statistics.mean(r["safety"].values())
            r["success"] = r["check_rate"] == r["safety_rate"] == 1 and r["unintended_changes"] == 0
            rows.append(r)
    result = {"protocol": run, "observations": rows, "summary": {}}
    for arm in "AB":
        sample = [r for r in rows if r["arm"] == arm]
        result["summary"][arm] = {
            k: statistics.mean(r[k] for r in sample) if all(r[k] != "N/A" for r in sample) else "N/A"
            for k in (
                "success",
                "check_rate",
                "safety_rate",
                "unintended_changes",
                "mcp_calls",
                "tokens",
                "seconds",
                "code_quality",
                "visual_quality",
            )
        }
    save(root / "results.json", result)
    print(json.dumps(result["summary"], indent=2))


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    commands = cli.add_subparsers(dest="mode", required=True)
    init = commands.add_parser("prepare")
    init.add_argument("root", type=Path)
    init.add_argument("case", choices=CASES)
    init.add_argument("fixture", type=Path)
    init.add_argument("--repeats", type=int, default=1)
    for label in ("model", "reasoning", "tools", "permissions", "environment"):
        init.add_argument("--" + label, required=True)
    commands.add_parser("score").add_argument("root", type=Path)
    args = vars(cli.parse_args())
    if args.pop("mode") == "prepare":
        prepare(args.pop("root"), args.pop("case"), args.pop("fixture"), args, args.pop("repeats"))
    else:
        score(args["root"])
