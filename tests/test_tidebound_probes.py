"""Compile the assembled Play checks and guard the documented evidence against drift."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / "docs/evidence"
PROBE = ROOT / "scripts/tidebound_probe.py"


class TideboundChecks(unittest.TestCase):
    def test_bounded_play_inputs(self):
        with tempfile.TemporaryDirectory() as folder:
            for case in ("view", "pose", "wake", "selection", "fallback", "coast", "latency"):
                with self.subTest(case=case):
                    dest = Path(folder) / (case + ".luau")
                    args = [sys.executable, "-B", PROBE, case, dest]
                    subprocess.run(args, check=True, capture_output=True)
                    text = dest.read_text("utf8")
                    self.assertIn("game.PlaceId == 0 and game.GameId == 0", text)
                    self.assertIn("run:IsServer()" if case == "coast" else "run:IsClient()", text)
                    self.assertEqual("settings().Network" in text, case == "latency")
                    subprocess.run(["luau-compile", "--null", dest], check=True, capture_output=True)
                    self.assertNotEqual(subprocess.run(args, capture_output=True).returncode, 0)
                    self.assertEqual(text, dest.read_text("utf8"))

    def test_recorded_observations(self):
        data = json.loads((EVIDENCE / "tidebound-client.json").read_text("utf8"))
        for closed, opened in data["gui"].values():
            self.assertFalse(closed["open"])
            self.assertTrue(opened["open"])
            for entry in (closed, opened):
                self.assertGreater(entry["buttons"], 0)
                for failure in ("small", "outside", "clip", "overlap"):
                    self.assertEqual(entry[failure], [])
        self.assertEqual([trial["before"]["cap"] for trial in data["wake"]], [132, 58])
        for trial in data["wake"]:
            self.assertEqual(trial["cycles"], 100)
            self.assertGreater(trial["before"]["refused"], 0)
            self.assertLessEqual(trial["before"]["peak"], trial["before"]["cap"])
            self.assertTrue(all(trial["after"][key] == 0 for key in ("allocated", "active", "used", "pooled")))
        self.assertTrue(data["slash"]["finished"])
        latency = json.loads((EVIDENCE / "latency.json").read_text("utf8"))
        self.assertEqual(latency["before"], latency["after"])
        self.assertEqual(len(latency["after"]), 6)
        self.assertTrue(all(t > 0 for t in latency["baselineMs"] + latency["shapedMs"]))
        coast = json.loads((EVIDENCE / "coast.json").read_text("utf8"))
        self.assertFalse(coast["scan"]["partial"])
        self.assertEqual(len(coast["assertions"]), 7)
        self.assertTrue(all(a["expected"] == a["actual"] for a in coast["assertions"]))
        self.assertEqual(coast["scan"]["metrics"]["parts"], 1638)
