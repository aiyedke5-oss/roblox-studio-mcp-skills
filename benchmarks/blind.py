"""Mask reviewed Q–W answers for independent evaluation or check returned grades. Never runs Luau."""

import argparse
import re
import secrets
from pathlib import Path

if __package__:
    from . import replay, run
else:
    import replay
    import run


def inputs(root):
    protocol = run.score(root, verify_only=True)
    case = protocol["case"]
    case_id = case["id"]
    if case_id not in replay.CASES or case != replay.CASES[case_id]:
        raise ValueError("Use the original checkout and a Q–W protocol")
    brief = (run.HERE.parent / case["fixture"]).read_bytes()
    slots = []
    for trial, sequence in enumerate(protocol["order"], 1):
        for arm in sequence:
            slot = f"{trial:02}-{arm}"
            status = run.read(root / "records" / f"{slot}.json")["status"]
            if status == "RUN":
                slots.append(slot)
            elif status != "NOT RUN":
                raise ValueError("Record RUN or a documented NOT RUN for every slot first")
    if not slots:
        raise ValueError("No completed sessions")
    run.require_entries(root / "reviewed", [f"{s}.luau" for s in slots])
    answers = {s: replay.read_answer(root / "reviewed" / f"{s}.luau") for s in slots}
    return case_id, brief, answers


def manifest(root, case_id, answers, mapping):
    if (
        not isinstance(mapping, dict)
        or set(mapping) != set(answers)
        or not all(isinstance(k, str) and re.fullmatch("[0-9a-f]{16}", k) for k in mapping.values())
        or len(set(mapping.values())) != len(answers)
    ):
        raise ValueError("Invalid or duplicate labels")
    checks, grader = replay.oracle(case_id)
    return {
        "protocol_sha256": replay.sha((root / "protocol.json").read_bytes()),
        "labels": mapping,
        "identities": {
            slot: replay.identity(case_id, content, checks, grader)
            for slot, content in answers.items()
        },
    }


def prepare(root):
    case_id, brief, answers = inputs(root)
    labels = {slot: secrets.token_hex(8) for slot in answers}
    key = manifest(root, case_id, answers, labels)
    if (root / "key.json").exists() or (root / "grades").exists():
        raise ValueError("Use a fresh study without previous keys or grades")
    masked = root / "masked"
    masked.mkdir()
    # Even the creation order of the reviewer directories is independent of trial order.
    for slot, label in sorted(labels.items(), key=lambda item: item[1]):
        run.stage(masked / label, {Path("brief.txt"): brief, Path("Answer.luau"): answers[slot]})
    run.save(root / "key.json", key)
    (root / "grades").mkdir()
    print(f"Prepared {len(answers)} reviewer packets. Keep key.json and all other study files private.")


def verify(root):
    case_id, brief, answers = inputs(root)
    key = run.read(root / "key.json")
    labels = key["labels"]
    if key != manifest(root, case_id, answers, labels):
        raise ValueError("Protocol, reviewed answers or grader changed")
    run.require_entries(root / "masked", labels.values())
    run.require_entries(root / "grades", [f"{label}.json" for label in labels.values()])
    # Validate the original evaluator records without replacing them or emitting results.
    run.score(root, write_result=False)
    for slot, label in labels.items():
        folder = root / "masked" / label
        run.require_entries(folder, ["brief.txt", "Answer.luau"])
        if run.snapshot(folder) != {Path("brief.txt"): brief, Path("Answer.luau"): answers[slot]}:
            raise ValueError(f"Masked input changed for {label}")
        record = run.read(root / "records" / f"{slot}.json")
        grade = run.read(root / "grades" / f"{label}.json")
        for group in ("checks", "safety"):
            if not isinstance(grade[group], dict) or any(type(v) is not bool for v in grade[group].values()):
                raise ValueError(f"Expected Boolean grading criteria for {label}")
        expected = {**key["identities"][slot], "checks": record["checks"], "safety": record["safety"]}
        if grade != expected:
            raise ValueError(f"Grade or evidence mismatch for {label}")
    print(f"Verified {len(answers)} masked grades against inputs and evaluator records. No code executed.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("mode", choices=["prepare", "verify"])
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    try:
        (prepare if args.mode == "prepare" else verify)(args.root)
    except (ValueError, OSError, KeyError, TypeError, AttributeError) as error:
        parser.error(str(error))
