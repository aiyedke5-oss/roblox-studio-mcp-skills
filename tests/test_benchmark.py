import contextlib
import collections
import importlib.util
import io
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

BENCH = Path(__file__).resolve().parents[1] / "benchmarks"
spec = importlib.util.spec_from_file_location("bench", BENCH / "run.py")
bench = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bench)
CONDITIONS = dict.fromkeys(bench.SETTINGS, "unit test")


def observed(record, name, skills):
    record.update(
        status="RUN",
        session_id=name,
        skills_read=skills,
        evidence="unit test only",
        seconds=12,
        first_attempt=True,
        **dict.fromkeys(bench.COUNTS, 0),
    )
    for key in ("checks", "safety"):
        record[key] = dict.fromkeys(record[key], True)
    return record


class BenchmarkTest(unittest.TestCase):
    def test_no_art_brief(self):
        source = BENCH / "fixtures/driftglass"
        self.assertEqual(list(source.iterdir()), [source / "brief.txt"])
        brief = (source / "brief.txt").read_text(encoding="utf8")
        self.assertEqual(brief.splitlines()[0], bench.CASES["L"]["prompt"])
        self.assertNotIn("rbxassetid://", brief)

    def test_full_screen_pair(self):
        images = BENCH / "fixtures/mothpost"
        prompt = (images / "brief.txt").read_text(encoding="utf8")
        self.assertEqual(bench.CASES["K"]["prompt"], prompt.splitlines()[0])
        for name, dims in {
            "Couriers.png": (1024, 1024),
            "Finishes.png": (1024, 1024),
            "Paper.png": (352, 352),
            "Valley.png": (1440, 810),
        }.items():
            head = (images / name).read_bytes()[:26]
            self.assertEqual(int.from_bytes(head[16:20], "big"), dims[0])
            self.assertEqual(int.from_bytes(head[20:24], "big"), dims[1])
            self.assertEqual(head[24:], bytes([8, 6]))
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root = Path(tmp) / "trial"
            conditions = dict.fromkeys(
                ("model", "reasoning", "tools", "permissions", "environment"), "offline"
            )
            bench.prepare(root, "K", images, conditions, 1)
            a, b = root / "01-A", root / "01-B"
            self.assertEqual(bench.digest(a / "work"), bench.digest(b / "work"))
            self.assertFalse((a / ".agents").exists())
            art = b / ".agents/skills/roblox-ui-auto-layout/references/visual-style"
            self.assertEqual({p.name for p in art.glob("*.jpg")}, {"arcade.jpg", "fables.jpg"})

    def test_case_catalog(self):
        ids = {f"{n:02d}" for n in range(1, 11)} | set("ABCDEFGHIJKLMNOPQRSTUVWX")
        cases = json.loads((BENCH / "cases.json").read_text(encoding="utf8"))
        self.assertCountEqual([c["id"] for c in cases], ids)
        skills = {p.parent.name for p in (BENCH.parent / "skills").glob("*/SKILL.md")}
        self.assertEqual({c["skill"] for c in cases}, skills)
        for case in cases:
            companions = case.get("companions", [])
            self.assertLessEqual(set(companions), skills - {case["skill"]})
            self.assertEqual(len(companions), len(set(companions)))
            for key in ("checks", "safety"):
                self.assertTrue(case[key])
                self.assertEqual(len(case[key]), len(set(case[key])))

    def test_new_comparison_inputs(self):
        conditions = dict.fromkeys(("model", "reasoning", "tools", "permissions", "environment"), "test")
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            for case_id in "MNOPQRSTUVW":
                case = bench.CASES[case_id]
                brief = BENCH.parent / case["fixture"]
                self.assertEqual(brief.read_text(encoding="utf8").splitlines()[0], case["prompt"])
                root = Path(tmp) / case_id
                bench.prepare(root, case_id, brief.parent, conditions, 1)
                a, b = root / "01-A", root / "01-B"
                self.assertEqual(bench.digest(a / "work"), bench.digest(b / "work"))
                self.assertFalse((a / ".agents").exists())
                skills = b / ".agents/skills"
                self.assertEqual(list(skills.iterdir()), [skills / case["skill"]])
                self.assertTrue((skills / case["skill"] / "SKILL.md").is_file())

    def test_pairs_and_rejections(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root = Path(tmp) / "fixture-run"
            conditions = dict.fromkeys(
                ["model", "reasoning", "tools", "permissions", "environment"], "test"
            )
            bench.prepare(root, "04", BENCH / "fixtures/credit", conditions, 2)
            a, b = root / "01-A", root / "01-B"
            self.assertEqual(bench.digest(a / "work"), bench.digest(b / "work"))
            self.assertFalse((a / ".agents").exists())
            self.assertTrue((b / ".agents/skills/mcp-playtest-debugger/SKILL.md").is_file())
            (a / "work/Credit.luau").write_text("changed", encoding="utf8")
            self.assertNotEqual(bench.digest(a / "work"), bench.digest(b / "work"))
            with self.assertRaisesRegex(ValueError, "Fixture digest changed"):
                bench.score(root)
            (a / "work/Credit.luau").write_bytes((b / "work/Credit.luau").read_bytes())
            for path in (root / "records").glob("*.json"):
                skills = [] if path.stem.endswith("A") else ["mcp-playtest-debugger"]
                record = observed(bench.read(path), path.stem, skills)
                if record["trial"] == 1:
                    record["unintended_changes"] = 1
                path.write_text(json.dumps(record), encoding="utf8")
            with contextlib.redirect_stdout(io.StringIO()):
                bench.score(root)
            result = json.loads((root / "results.json").read_text(encoding="utf8"))
            self.assertEqual(result["summary"]["A"]["success"], 0.5)
            self.assertEqual(result["summary"]["B"]["tokens"], "N/A")
            with self.assertRaises(FileExistsError):
                bench.score(root)

    def test_verify_packet_integrity_before_and_after_trials(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root, source = Path(tmp) / "study", Path(tmp) / "input"
            source.mkdir()
            for entry in (BENCH / "fixtures/raid").iterdir():
                (source / entry.name).write_bytes(entry.read_bytes())
            copied_grader = source / "grade.luau"
            copied_grader.write_text("Accidental extra file")
            with self.assertRaisesRegex(ValueError, "unmodified"):
                bench.prepare(root, "Q", source, CONDITIONS, 1)
            self.assertFalse(root.exists())
            copied_grader.unlink()
            bench.prepare(root, "Q", source, CONDITIONS, 1)
            bench.score(root, verify_only=True)
            self.assertFalse((root / "results.json").exists())
            extra = root / "01-A" / "observation.json"
            extra.write_text("{}")
            with self.assertRaisesRegex(ValueError, "Unexpected packet"):
                bench.score(root, verify_only=True)
            extra.unlink()
            skill = next((root / "01-B" / ".agents/skills").glob("*/SKILL.md"))
            skill.write_text("changed")
            with self.assertRaisesRegex(ValueError, "Skill digest changed"):
                bench.score(root, verify_only=True)

    def test_only_skill_source_can_omit_python_caches(self):
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp)
            (source / "SKILL.md").write_bytes(b"input")
            (source / "__pycache__").mkdir()
            (source / "__pycache__" / "foo.pyc").write_bytes(b"cache")
            self.assertEqual(bench.snapshot(source, skill=True, skip_cache=True), {
                Path("SKILL.md"): b"input"
            })
            with self.assertRaisesRegex(ValueError, "caches"):
                bench.digest(source)

    def test_blinded_inputs_and_grades_are_separate_and_tamper_evident(self):
        def invoke(script, *args, expected=0):
            result = subprocess.run(
                [sys.executable, "-B", BENCH / script, *args],
                timeout=30, capture_output=True, encoding="utf-8",
            )
            self.assertEqual(result.returncode, expected, result.stderr)
            return result.stdout

        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root = Path(tmp) / "study"
            bench.prepare(root, "Q", BENCH / "fixtures/raid", CONDITIONS, 1)
            reviewed = root / "reviewed"
            reviewed.mkdir()
            raw = bench.read(BENCH / "results/controls.json")["rows"][0]
            for arm, kind, candidate in (
                ("A", "broken", BENCH / "fixtures/raid/Answer.luau"),
                ("B", "reference", BENCH / "controls/Q.luau"),
            ):
                slot = "01-" + arm
                (reviewed / f"{slot}.luau").write_bytes(candidate.read_bytes())
                path = root / "records" / f"{slot}.json"
                row = observed(bench.read(path), slot, [] if arm == "A" else [bench.CASES["Q"]["skill"]])
                row.update(checks=raw[kind]["checks"], safety=raw[kind]["safety"], first_attempt=arm == "B")
                path.write_text(json.dumps(row), encoding="utf8")
            extra = reviewed / "extra.luau"
            extra.write_bytes(b"unexpected")
            invoke("blind.py", "prepare", root, expected=2)
            extra.unlink()
            invoke("blind.py", "prepare", root)
            invoke("blind.py", "prepare", root, expected=2)
            key = bench.read(root / "key.json")
            labels = key["labels"]
            self.assertEqual(len(set(labels.values())), 2)
            self.assertCountEqual([p.name for p in (root / "masked").iterdir()], labels.values())
            for slot, label in labels.items():
                self.assertRegex(label, "^[0-9a-f]{16}$")
                packet = root / "masked" / label
                self.assertCountEqual([p.name for p in packet.iterdir()], ["brief.txt", "Answer.luau"])
                answer = packet / "Answer.luau"
                self.assertEqual(answer.read_bytes(), (reviewed / f"{slot}.luau").read_bytes())
                target = root / "grades" / f"{label}.json"
                invoke("replay.py", "grade", "Q", answer, "--output", target, expected=2)
                self.assertFalse(target.exists())
                invoke("replay.py", "grade", "Q", answer, "--reviewed", "--output", target,
                       expected=1 if slot == "01-A" else 0)
            invoke("blind.py", "verify", root)
            self.assertFalse((root / "results.json").exists())
            a, b = [root / "grades" / f"{labels[s]}.json" for s in ["01-A", "01-B"]]
            real = b.read_bytes()
            b.write_bytes(a.read_bytes())
            invoke("blind.py", "verify", root, expected=2)
            invalid = json.loads(real)
            invalid["checks"][next(iter(invalid["checks"]))] = 1
            b.write_text(json.dumps(invalid), encoding="utf8")
            invoke("blind.py", "verify", root, expected=2)
            b.write_bytes(real)
            (root / "masked" / labels["01-A"] / "Answer.luau").write_text("changed")
            invoke("blind.py", "verify", root, expected=2)
            self.assertFalse((root / "results.json").exists())

    def test_balanced_cycles_and_private_grading(self):
        for arms, cycle in bench.ORDERS.items():
            for row in cycle:
                self.assertCountEqual(row, arms)
            for column in zip(*cycle):
                self.assertEqual(len(set(collections.Counter(column).values())), 1)
            pairs = collections.Counter(p for row in cycle for p in zip(row, row[1:]))
            self.assertEqual(len(pairs), len(arms) * (len(arms) - 1))
            self.assertEqual(len(set(pairs.values())), 1)
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root = Path(tmp) / "study"
            bench.prepare(root, "Q", BENCH / "fixtures/raid", CONDITIONS, 1, arms="ABCD")
            run = bench.read(root / "protocol.json")
            for arm, expected in run["arms"].items():
                packet = root / f"01-{arm}"
                self.assertEqual(bench.digest(packet / "work"), run["fixture_sha256"])
                self.assertEqual(
                    {p.name for p in packet.iterdir()}, {"work", ".agents"} if expected else {"work"}
                )
                self.assertCountEqual(
                    [p.parent.name for p in packet.glob(".agents/skills/*/SKILL.md")], expected
                )
                self.assertCountEqual(
                    [p.name for p in (packet / "work").iterdir()], ["Answer.luau", "brief.txt"]
                )
                for name in ("observation.json", "protocol.json", "results.json", "grade.luau"):
                    self.assertFalse(list(packet.rglob(name)))
            self.assertEqual(len(run["arms"]["C"]), 3)
            self.assertEqual(len(run["arms"]["D"]), len(list(bench.SKILLS.glob("*/SKILL.md"))))

    def test_misses_blockers_safety_and_timing_remain_visible(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root = Path(tmp) / "study"
            # The packet integration test above uses all installed files. Small stand-ins
            # keep repeated scoring tests independent of art and catalog size.
            small = Path(tmp) / "skills"
            for name in ("roblox-vfx", "roblox-character-animation", "roblox-combat-hitbox"):
                (small / name).mkdir(parents=True)
                (small / name / "SKILL.md").write_text(name)
            with patch.object(bench, "SKILLS", small):
                bench.prepare(root, "R", BENCH / "fixtures/cue-pool", CONDITIONS, 1, arms="ABCD", budget=12)
            run = bench.read(root / "protocol.json")
            for arm, skills in run["arms"].items():
                path = root / "records" / f"01-{arm}.json"
                record = bench.read(path)
                if arm == "C":
                    record.update(status="NOT RUN", evidence="unit test blocked")
                else:
                    observed(record, arm, [] if arm == "D" else skills)
                    if arm == "A":
                        record["seconds"] = 13
                        record["first_attempt"] = False
                    if arm == "B":
                        record["safety"][run["case"]["safety"][0]] = False
                        record["first_attempt"] = False
                path.write_text(json.dumps(record), encoding="utf8")
            bench.score(root)
            scores = bench.read(root / "results.json")["summary"]
            self.assertEqual(scores["A"]["success"], 0)
            self.assertEqual(scores["B"]["safety"]["failed"], 1)
            self.assertEqual(scores["B"]["success"], 0)
            self.assertEqual(scores["C"]["not_run"], 1)
            self.assertEqual(scores["C"]["success"], "N/A")
            self.assertEqual(scores["C"]["paired_with_A"]["trials"], [])
            self.assertEqual(scores["D"]["activation_match"], 0)
            self.assertEqual(scores["D"]["success"], 1)
            self.assertEqual(scores["D"]["paired_with_A"]["seconds_delta"], [-1])

    def test_negative_control_and_protocol_drift(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root = Path(tmp) / "study"
            fixture = BENCH / "fixtures/copy"
            with self.assertRaises(ValueError):
                bench.prepare(root, "X", fixture, CONDITIONS, 1)
            small = Path(tmp) / "skills"
            (small / "roblox-gui-design").mkdir(parents=True)
            (small / "roblox-gui-design/SKILL.md").write_text("UI")
            with patch.object(bench, "SKILLS", small):
                bench.prepare(root, "X", fixture, CONDITIONS, 1, arms="AD")
            protocol = root / "protocol.json"
            for arm in "AD":
                path = root / "records" / f"01-{arm}.json"
                record = observed(bench.read(path), arm, [])
                path.write_text(json.dumps(record), encoding="utf8")
            original = protocol.read_bytes()
            protocol.write_bytes(original.replace(b"600", b"601", 1))
            with self.assertRaises(ValueError):
                bench.score(root)
            protocol.write_bytes(original)
            bench.score(root)
            self.assertEqual(bench.read(root / "results.json")["summary"]["D"]["activation_match"], 1)

    def test_stage_rejects_mixed_sources_and_hidden_instructions(self):
        with tempfile.TemporaryDirectory() as tmp:
            source, root = Path(tmp) / "source", Path(tmp) / "study"
            source.mkdir()
            for item in ("agents.MD", "SKILL.md", ".codex", ".git"):
                path = source / item
                path.write_text("instructions")
                with self.assertRaises(ValueError):
                    bench.prepare(root, "04", source, CONDITIONS, 1)
                path.unlink()
            for path in (BENCH, BENCH / "controls", BENCH / "oracles", BENCH / "fixtures/raid"):
                with self.assertRaises(ValueError):
                    bench.prepare(root, "V", path, CONDITIONS, 1)
            with self.assertRaises(ValueError):
                bench.prepare(BENCH / "trial", "04", BENCH / "fixtures/credit", CONDITIONS, 1)
            self.assertFalse(root.exists())

    def test_reject_duplicate_session_contamination_and_incomplete_records(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            root = Path(tmp) / "study"
            bench.prepare(root, "04", BENCH / "fixtures/credit", CONDITIONS, 1)
            a, b = [root / "records" / f"01-{arm}.json" for arm in "AB"]
            first = observed(bench.read(a), "one", [])
            second = observed(bench.read(b), "two", ["mcp-playtest-debugger"])
            b.write_text(json.dumps(second))
            for bad in (
                {"session_id": "two "}, {"skills_read": ["mcp-playtest-debugger"]}, {"checks": {}},
                {"seconds": float("nan")}, {"first_attempt": 1}, {"tool_errors": -2},
                {"tokens": True}, {"p95_ms": float("inf")}, {"status": "NOT RUN"},
            ):
                a.write_text(json.dumps({**first, **bad}))
                with self.subTest(bad=bad), self.assertRaises(ValueError):
                    bench.score(root)
            self.assertFalse((root / "results.json").exists())

    def test_historical_scores_reproduce_without_inventing_metrics(self):
        for study in ("credit-pilot", "credit-repeats"):
            data = bench.read(BENCH / "results" / f"{study}.json")
            run = data["protocol"]
            self.assertEqual(run["fixture_sha256"], bench.digest(BENCH / "fixtures/credit"))
            with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
                root = Path(tmp)
                bench.save(root / "protocol.json", run)
                for row in data["observations"]:
                    path = root / f'{row["trial"]:02}-{row["arm"]}'
                    path.mkdir()
                    bench.save(path / "observation.json", row)
                bench.score(root)
                summary = bench.read(root / "results.json")["summary"]
                for arm, previous in data["summary"].items():
                    self.assertEqual({key: summary[arm][key] for key in previous}, previous)
                    self.assertEqual(summary[arm]["first_attempt"], "N/A")

    def test_offline_oracle_positive_and_negative_controls(self):
        out = subprocess.run(
            [sys.executable, BENCH / "replay.py", "controls"],
            check=True,
            stdout=subprocess.PIPE,
            timeout=90,
        )
        result = json.loads(out.stdout)
        recorded = bench.read(BENCH / "results/controls.json")
        self.assertEqual(result["rows"], recorded["rows"])
        self.assertEqual([r["reference"]["case"] for r in result["rows"]], list("QRSTUVW"))
        for row in result["rows"]:
            self.assertTrue(any(
                not all(row["broken"][key].values()) for key in ("checks", "safety")
            ))
            for key in ("checks", "safety"):
                self.assertTrue(all(row["reference"][key].values()))
