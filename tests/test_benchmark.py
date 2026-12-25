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
    def test_pairs_and_rejections(self):
        self.assertEqual(set(bench.CASES), {f"{n:02d}" for n in range(1, 11)} | set("ABCDEFGHIJ"))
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
