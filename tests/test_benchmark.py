import contextlib
import importlib.util
import io
import json
import tempfile
import unittest
from pathlib import Path

BENCH = Path(__file__).resolve().parents[1] / "benchmarks"
spec = importlib.util.spec_from_file_location("bench", BENCH / "run.py")
bench = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bench)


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
        ids = {f"{n:02d}" for n in range(1, 11)} | set("ABCDEFGHIJKLMNOP")
        cases = json.loads((BENCH / "cases.json").read_text(encoding="utf8"))
        self.assertCountEqual([c["id"] for c in cases], ids)
        skills = {p.parent.name for p in (BENCH.parent / "skills").glob("*/SKILL.md")}
        self.assertEqual({c["skill"] for c in cases}, skills)
        for case in cases:
            for key in ("checks", "safety"):
                self.assertTrue(case[key])
                self.assertEqual(len(case[key]), len(set(case[key])))

    def test_new_comparison_inputs(self):
        conditions = dict.fromkeys(("model", "reasoning", "tools", "permissions", "environment"), "test")
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            for case_id in "MNOP":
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
        with tempfile.TemporaryDirectory() as tmp:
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
            with self.assertRaises(ValueError):
                bench.score(root)
            for path in root.glob("*/observation.json"):
                record = json.loads(path.read_text(encoding="utf8"))
                record.update(
                    session_id=path.parent.name,
                    skill_used=record["arm"] == "B",
                    evidence="unit test only",
                    seconds=1,
                    mcp_calls=0,
                    unintended_changes=0,
                )
                for k in ("safety", "checks"):
                    record[k] = dict.fromkeys(record[k], True)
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
