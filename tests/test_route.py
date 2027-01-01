import json
import subprocess
import sys
import unittest
from pathlib import Path

from scripts import install, route

MESH, FX, GUI = "roblox-3d-modeling", "roblox-vfx", "roblox-gui-design"


def names(task, **options):
    return [item["skill"] for item in route.recommend(task, **options)["steps"]]


class Routing(unittest.TestCase):
    def test_creative_briefs(self):
        self.assertEqual(names("Bana bir hazine sandığı modelle"), [MESH])
        self.assertEqual(names("Türkçe günlük ödül menüsü tasarla"), [GUI])
        self.assertEqual(names("Create an inventory GUI"), [GUI])
        self.assertEqual(names("Kılıç modeli, ateş efekti ve envanter arayüzü yap"), [MESH, FX, GUI])
        self.assertEqual(names("Create a Unity inventory GUI"), [])
        self.assertEqual(names("Godot 3D character model"), [])
        self.assertEqual(names("Roblox " + "detailed " * 500 + "sword model"), [MESH])

    def test_catalog(self):
        self.assertEqual(set(route.NAMES), {MESH, FX, GUI})
        self.assertEqual(sorted(route.NAMES), install.NAMES)
        self.assertEqual(names("Roblox sword model, impact particles and inventory GUI"), [MESH, FX, GUI])
        self.assertEqual(names("Roblox inventory buttons and layout"), [GUI])
        self.assertEqual(names("Roblox PBR mesh"), [MESH])
        self.assertEqual(names("Roblox 3D modeling"), [MESH])
        self.assertEqual(names("Roblox pathfinding and character animation"), [])
        self.assertEqual(names("Roblox shop server only"), [])
        self.assertEqual(names("outside Roblox shop"), [])

    def test_selection_and_json(self):
        claude = route.recommend("Roblox HUD", client="claude")
        self.assertEqual([s["skill"] for s in claude["steps"]], [GUI])
        self.assertEqual([tool["tool"] for tool in claude["tools"]], ["Roblox Studio"])
        self.assertEqual(names("Roblox GUI", include=[FX], exclude=[GUI]), [FX])
        with self.assertRaises(ValueError):
            names("Roblox", include=[GUI], exclude=[GUI])
        with self.assertRaises(ValueError):
            names("Roblox", include=["unknown"])
        result = subprocess.check_output([
            sys.executable, Path(route.__file__), "Roblox HUD", "--json", "--available", "Codex Image Gen"
        ])
        plan = json.loads(result)
        self.assertEqual(plan["steps"][0]["skill"], GUI)
        self.assertEqual({item["tool"] for item in plan["tools"]}, {"Codex Image Gen", "Roblox Studio"})
