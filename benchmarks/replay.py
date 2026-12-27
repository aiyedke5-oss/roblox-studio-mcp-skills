"""Run evaluator checks on an already-reviewed, offline Luau module."""

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import tempfile
import threading
from pathlib import Path

HERE = Path(__file__).resolve().parent
CASES = {
    case["id"]: case
    for case in json.loads((HERE / "cases.json").read_text(encoding="utf8"))
    if case["id"] in set("QRSTUVW")
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def run_luau(work):
    """Use a trusted CLI. The timeout and output cap do not sandbox the process."""
    exe = shutil.which("luau")
    if not exe or not Path(exe).is_absolute() or Path(exe).suffix.lower() in (".bat", ".cmd"):
        raise ValueError("Place the trusted Luau CLI on an absolute PATH directory")
    env = {k: os.environ[k] for k in ("SystemRoot", "WINDIR") if k in os.environ}
    with subprocess.Popen(
        [exe, "grade.luau"],
        cwd=work,
        env=env,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
    ) as proc:
        timer = threading.Timer(5, proc.kill)
        timer.start()
        try:
            data = proc.stdout.read(4097)
            if len(data) > 4096:
                proc.kill()
                raise ValueError("Exceeded output cap")
            if proc.wait() != 0:
                raise ValueError("Luau failed or timed out. Inspect the candidate in isolation.")
            return data.decode("ascii").splitlines()
        finally:
            timer.cancel()


def read_answer(candidate):
    if (
        candidate.suffix != ".luau"
        or candidate.is_symlink()
        or not candidate.is_file()
        or not 0 < candidate.stat().st_size <= 128 * 1024
    ):
        raise ValueError("Expected one reviewed Luau module no larger than 128 KiB")
    answer = candidate.read_bytes()
    if not answer.decode("utf8").strip() or b"\0" in answer:
        raise ValueError("Expected nonempty UTF-8 Luau source")
    return answer


def identity(case_id, answer, checks, grader):
    return {
        "case": case_id,
        "candidate_sha256": sha(answer),
        "checks_sha256": sha(checks),
        "grader_sha256": sha(grader),
    }


def oracle(case_id):
    if case_id not in CASES:
        raise ValueError("Unknown replay case")
    checks = (HERE / "oracles" / f"{case_id}.luau").read_bytes()
    grader = (HERE / "oracles/grade.luau").read_bytes()
    return checks, grader


def replay(case_id, candidate):
    case = CASES[case_id]
    answer = read_answer(candidate)
    checks, grader = oracle(case_id)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        (work / "Answer.luau").write_bytes(answer)
        (work / "Checks.luau").write_bytes(checks)
        (work / "grade.luau").write_bytes(grader)
        lines = run_luau(work)
    result = identity(case_id, answer, checks, grader)
    index = 0
    for section in ("checks", "safety"):
        result[section] = {}
        for criterion in case[section]:
            index += 1
            row = lines[index - 1].split() if index <= len(lines) else []
            if row not in ([str(index), "PASS"], [str(index), "FAIL"]):
                raise ValueError("Invalid grader output")
            result[section][criterion] = row[1] == "PASS"
    if len(lines) != index:
        raise ValueError("Unexpected extra grader output")
    return result


def passed(result):
    return all(result["checks"].values()) and all(result["safety"].values())


def controls():
    rows = []
    for case_id, case in CASES.items():
        fixture = (HERE.parent / case["fixture"]).parent / "Answer.luau"
        broken = replay(case_id, fixture)
        repaired = replay(case_id, HERE / "controls" / f"{case_id}.luau")
        if passed(broken) or not passed(repaired):
            raise ValueError(f"Control mismatch for {case_id}: {broken}, {repaired}")
        rows.append({"broken": broken, "reference": repaired})
    return {"kind": "offline oracle controls only", "rows": rows}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="mode", required=True)
    commands.add_parser("controls", help="test trusted repository controls without invoking a model")
    run = commands.add_parser("grade")
    run.add_argument("case", choices=CASES)
    run.add_argument("candidate", type=Path)
    run.add_argument("--output", type=Path, help="Also save the result in a new JSON file")
    run.add_argument("--reviewed", action="store_true", required=True)
    args = parser.parse_args()
    try:
        output = controls() if args.mode == "controls" else replay(args.case, args.candidate)
        text = json.dumps(output, indent=2)
        if args.mode == "grade" and args.output:
            with args.output.open("x", encoding="utf8", newline="\n") as stream:
                stream.write(text + "\n")
        print(text)
    except (OSError, ValueError) as error:
        parser.error(str(error))
    return int(args.mode == "grade" and not passed(output))


if __name__ == "__main__":
    raise SystemExit(main())
