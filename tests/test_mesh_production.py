"""Offline geometry contracts and optional Blender round trips on a clean skill install."""
from collections import Counter
import runpy
from types import SimpleNamespace
import json
import math
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from scripts import route

ROOT = Path(__file__).resolve().parents[1]
NAME = "roblox-mesh-materials"
SKILL = ROOT / "skills" / NAME
# Keep the installed skill free of bytecode.
sections = SimpleNamespace(**runpy.run_path(str(SKILL / "scripts/sections.py")))


class MeshProduction(unittest.TestCase):
    def test_briefs_and_exclusions(self):
        for brief in ["Roblox realistic vehicle model", "Roblox model a modular house",
                      "Roblox 3D anime character model", "Roblox 3D modeling from a sketch",
                      "Roblox 3D asset from reference", "Roblox görselden modelle",
                      "Roblox sculpt a creature", "Roblox model a chair", "Roblox voxel model",
                      "Roblox anime character", "Roblox bir araba modelle", "Roblox cartoon prop"]:
            plan = route.recommend(brief)
            self.assertIn(NAME, [s["skill"] for s in plan["steps"]], brief)
            self.assertIn("Blender", [s["tool"] for s in plan["tools"]])
        for brief in ["Roblox data model", "Roblox shop GUI", "Roblox model viewer button",
                      "outside Roblox 3D model", "Roblox character animation"]:
            self.assertNotIn(NAME, [s["skill"] for s in route.recommend(brief)["steps"]])

    def test_sections_and_shared_pivot(self):
        batch = sections.Batch()
        batch.loft([sections.rectangle(z, 2, 1, .05) for z in (0, 1)], caps=(2, 3))
        batch.loft([sections.ellipse(z, r, r, 12) for z, r in
                    ((1, .4), (2, .4), (2, .3), (1, .3))], lambda j, i: j, loop=True)
        self.assertEqual(len(batch.vertices), 16 + 48)
        self.assertEqual(len(batch.faces), 10 + 48)
        self.assertEqual(len(batch.faces), len(batch.tags))
        self.assertEqual(batch.tags[8:10], [2, 3])
        self.assertEqual(sum(len(f)-2 for f in batch.faces), 28 + 96)
        edges = Counter((i, j) for f in batch.faces for i, j in zip(f, f[1:] + f[:1]))
        self.assertTrue(all(c == 1 and edges[j, i] == 1 for (i, j), c in edges.items()))
        self.assertTrue(all(min(f) >= 16 for f in batch.faces[10:]))

    def test_reject_invalid_rails(self):
        a = sections.rectangle(0, 1, 1)
        bad = [(math.nan, 0, 0), *a[1:]]
        for rings in [[], [a], [a, a], [a, a[:-1]], [a, bad], [a, [a[0]] * 4]]:
            b = sections.Batch()
            with self.assertRaises(ValueError):
                b.loft(rings)
            self.assertEqual(b.vertices, [])
        with self.assertRaises(ValueError):
            sections.rectangle(0, 1, 1, .5)

    def test_atlas(self):
        self.assertEqual(sections.tile_uv(3, (1, 0), 2, 64, 4), (124/128, 68/128))
        for i, u, g in [(4, 0, 3), (-1, 0, 3), (2, 1.1, 3), (0, 0, 32)]:
            with self.assertRaises(ValueError):
                sections.tile_uv(i, (u, 0), 2, 64, g)


@unittest.skipUnless(os.getenv("BLENDER_BIN"), "Set BLENDER_BIN for installed Blender checks")
class InstalledBlender(unittest.TestCase):
    def test_round_trip(self):
        with tempfile.TemporaryDirectory() as tmp:
            dest = Path(tmp).resolve()
            root = dest / "skill set"
            install = [sys.executable, "-I", str(ROOT / "scripts/install.py")]
            flags = ["--root", str(root), "--skill", NAME]
            subprocess.run(install + ["install"] + flags, check=True)
            tools = root / NAME / "scripts"
            command = [os.environ["BLENDER_BIN"], "-b", "--factory-startup", "--disable-autoexec"]
            opts = ["--python-exit-code", "1", "-P"]

            def run(args, expected=0):
                result = subprocess.run(command + list(map(str, args)), cwd=tmp, timeout=120,
                                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
                self.assertEqual(result.returncode, expected, result.stdout[-2000:])

            for name, count in [("portal", 180), ("vessel", 1084)]:
                build = opts + [tools / "section_study.py", "--", name, dest / name]
                run(build)
                run(build, expected=1)
                review = [dest / name / "study.blend"] + opts + [tools / "mesh_review.py",
                          "--", "--root", "Asset", "--contacts", "0.00001"]
                run(review + ["--wire", "--glb", dest / name / "study.glb", "--out", dest / (name+" check")])
                out = dest / (name+" check")
                data = json.loads((out / "review.json").read_text("utf8"))
                self.assertTrue((out / "triangles-1.png").stat().st_size > 1000)
                src = data["source"]["1"]
                self.assertEqual(len(src["contacts"]), 1)
                self.assertEqual(src["totals"]["bad_edges"], 0)
                self.assertEqual(src["totals"]["degenerate"], 0)
                self.assertEqual(src["totals"]["triangles"], count)
                self.assertEqual(data["reimport"]["totals"]["triangles"], count)
                self.assertEqual(src["totals"]["missing_uv"], int(name == "vessel"))
                if name == "portal":
                    for scene in (src, data["reimport"]):
                        self.assertTrue(scene["scene_images"][0]["packed"])
                        self.assertEqual(scene["totals"]["collapsed_uv"], 0)
            run(review + ["--glb", dest / "portal/study.glb", "--out", dest / "wrong"], expected=1)
            wrong = json.loads((dest / "wrong/review.json").read_text("utf8"))
            self.assertIn("triangles", wrong["mismatch"])
            subprocess.run(install + ["check"] + flags, check=True)
