"""Route recommendations only. These checks do not run a Codex discovery session."""

import importlib.util
import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/route.py"
spec = importlib.util.spec_from_file_location("route", SCRIPT)
route = importlib.util.module_from_spec(spec)
spec.loader.exec_module(route)


def names(description, **kw):
    return [entry["skill"] for entry in route.recommend(description, **kw)["steps"]]


class RoutingTest(unittest.TestCase):
    def test_catalog_and_order(self):
        self.assertCountEqual(route.NAMES, [p.parent.name for p in (ROOT / "skills").glob("*/SKILL.md")])
        result = route.recommend("Build a Roblox combat encounter with NPCs, GUI and server validation")
        self.assertEqual([s["skill"] for s in result["steps"]], [
            route.WORLD, route.SERVER, route.NPC, route.COMBAT, route.MOTION, route.FX,
            route.LAYOUT, route.GUI, route.PERF, route.TEST,
        ])
        self.assertTrue(result["baseline_before_edits"])
        self.assertEqual(
            names("Build a Roblox boss arena with mobile HUD and timed attacks"),
            [s["skill"] for s in result["steps"]],
        )
        self.assertEqual(names("Roblox boss arena layout only"), [route.WORLD])
        self.assertEqual(names("Roblox combat encounter without GUI"), [
            route.WORLD, route.SERVER, route.NPC, route.COMBAT, route.MOTION,
            route.FX, route.PERF, route.TEST,
        ])
        self.assertEqual(names("Roblox combat encounter, server only"), [
            route.WORLD, route.SERVER, route.NPC, route.COMBAT, route.PERF, route.TEST,
        ])
        for step in result["steps"]:
            self.assertTrue((ROOT / step["entry"]).is_file())
            self.assertTrue(step["owns"] and step["verify"])

    def test_progression_scope(self):
        self.assertEqual(names("Roblox daily rewards"), [
            route.SERVER, route.DATA, route.LAYOUT, route.GUI, route.TEST,
        ])
        self.assertEqual(names("Roblox daily rewards UI only"), [route.LAYOUT, route.GUI])
        self.assertEqual(names("Roblox inventory GUI-only"), [route.LAYOUT, route.GUI])
        self.assertEqual(names("Luau inventory, server-only"), [route.SERVER, route.DATA, route.TEST])
        self.assertEqual(names("Roblox session-only shop"), [
            route.SERVER, route.LAYOUT, route.GUI, route.TEST,
        ])

    def test_focused_and_negative_requests(self):
        self.assertEqual(names("Roblox button animation"), [route.GUI])
        self.assertEqual(names("Roblox UI layout for portrait phones"), [route.LAYOUT])
        self.assertEqual(names("R15 locomotion and animation tracks"), [route.MOTION])
        self.assertEqual(names("Roblox melee"), [route.SERVER, route.COMBAT])
        for text in ("Proofread a museum inventory", "non-Roblox combat encounter", "Compile a cookbook"):
            self.assertEqual(names(text), [])

    def test_explicit_overrides_and_json(self):
        self.assertEqual(names("Button", include=[route.GUI]), [route.GUI])
        with self.assertRaises(ValueError):
            route.recommend("Roblox UI", [route.GUI], [route.GUI])
        with self.assertRaises(ValueError):
            route.recommend("Roblox UI", ["../file"])
        result = json.loads(subprocess.check_output([
            sys.executable, SCRIPT, "Roblox UI for confidential project", "--include", route.GUI,
            "--exclude", route.LAYOUT, "--json",
        ], timeout=10))
        self.assertEqual(result["kind"], "recommendation")
        self.assertEqual(result["omitted"], [route.LAYOUT])
        self.assertEqual([s["skill"] for s in result["steps"]], [route.GUI])
        self.assertNotIn("confidential", str(result))
