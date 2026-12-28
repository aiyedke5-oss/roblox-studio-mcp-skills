"""Read the Blender interchange independently of the Roblox decoder."""
import base64
import json
import struct
import unittest
from pathlib import Path

from scripts import route

ROOT = Path(__file__).resolve().parents[1] / "demo" / "tidebound"


def payload(name):
    text = (ROOT / (name + ".luau")).read_text("utf8").strip()
    return json.loads(text.removeprefix("return [=[").removesuffix("]=]"))


class Atelier(unittest.TestCase):
    def test_motion(self):
        bank = payload("Breakwater")
        n = len(bank["slots"])
        self.assertEqual(n, 15)
        self.assertEqual(len(bank["clips"]), 14)
        for name, clip in bank["clips"].items():
            f, ev = clip["frames"], clip["events"]
            self.assertEqual(f, sorted(set(f)))
            self.assertEqual((f[0], f[-1]), (0, ev["End"]))
            self.assertTrue(set(ev.values()) <= set(f))
            raw = base64.b64decode(clip["blob"], validate=True)
            poses = list(struct.iter_unpack(f"<{3 + n * 4}h", raw))
            self.assertEqual(len(poses), len(f))
            if "Open" not in ev:
                self.assertEqual(poses[0], poses[-1], name)
            for row in poses:
                for i in range(3, len(row), 4):
                    self.assertAlmostEqual(sum((v / 30000)**2 for v in row[i:i+4]), 1, delta=.00015)
        for name, at in dict(Slash1=14, Slash2=14, Slash3=14, Dash=7, Guard=0, Wave=32).items():
            self.assertEqual(bank["clips"][name]["events"]["Open"], at)

    def test_mesh(self):
        assets = payload("Enamel")
        self.assertEqual(set(assets), set("Blade Trident Port0 Starboard0 Mantle Vertebra Shrine".split()))
        for name, (count, colors, encoded) in assets.items():
            raw = base64.b64decode(encoded, validate=True)
            vertices = list(struct.iter_unpack("<3h", raw[:count * 6]))
            triangles = list(struct.iter_unpack("<3HB", raw[count * 6:]))
            self.assertEqual(len(vertices), count)
            self.assertTrue(0 < len(triangles) <= (6000 if name == "Blade" else 2400))
            for a, b, c, color in triangles:
                self.assertLess(max(a, b, c), count)
                self.assertLess(color, len(colors))
                self.assertEqual(len({vertices[a], vertices[b], vertices[c]}), 3)
            if name == "Blade":
                self.assertLess(min(y for _, y, _ in vertices), -2048)
                self.assertGreater(max(y for _, y, _ in vertices), 4.9 * 2048)

    def test_discovery(self):
        plan = route.recommend("Roblox textured map with VFX and GUI", available=["Blender"])
        self.assertEqual([t["status"] for t in plan["tools"]], ["available"] + ["missing"] * 3)
        self.assertFalse(route.recommend("Roblox button animation")["tools"])
        self.assertFalse(route.recommend("non-Roblox full game")["tools"])
