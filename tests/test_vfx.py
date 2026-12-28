"""Portable VFX discovery, installation and optional procedural rebuild checks."""

import importlib.util
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET

from scripts import route

ROOT = Path(__file__).resolve().parents[1]
NAME = "roblox-vfx"


class Production(unittest.TestCase):
    def test_intents(self):
        for brief in (
            "Roblox FPS muzzle flash",
            "Roblox racing speed lines",
            "Roblox rain splashes",
            "Roblox boss telegraph",
            "Roblox HUD reward particles UI only",
            "bana kaliteli bir VFX yap",
            "Roblox portal efekti",
            "Roblox flipbook",
        ):
            with self.subTest(brief=brief):
                result = route.recommend(brief, available={"Roblox Studio"})
                self.assertIn(NAME, [row["skill"] for row in result["steps"]])
                status = {row["tool"]: row["status"] for row in result["tools"]}
                self.assertEqual(status["VFX Studio"], "missing")
                self.assertEqual(status["Roblox Studio"], "available")
        for brief in (
            "Roblox inventory GUI",
            "Roblox particle server only",
            "Unity VFX yap",
            "non-Roblox VFX yap",
            "Blender VFX yap",
        ):
            self.assertNotIn(
                NAME, [s["skill"] for s in route.recommend(brief)["steps"]]
            )

    def install(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name) / "skills"

        def action(verb):
            subprocess.run(
                [
                    sys.executable,
                    ROOT / "scripts/install.py",
                    verb,
                    "--skill",
                    NAME,
                    "--root",
                    root,
                ],
                check=True,
                cwd=temp.name,
                stdout=subprocess.PIPE,
            )

        action("install")
        action("check")
        self.assertEqual([p.name for p in root.iterdir()], [NAME])
        return root / NAME, action

    def test_standalone(self):
        dest, action = self.install()
        for name in ("Brush", "BurstBudget", "Impact", "Wake", "CueTrack", "Shot"):
            self.assertTrue((dest / "assets/templates" / (name + ".luau")).is_file())
        action("remove")
        self.assertFalse(dest.exists())

    @unittest.skipUnless(
        importlib.util.find_spec("numpy"), "Optional Nova study needs NumPy"
    )
    def test_rebuild(self):
        import base64

        dest, _ = self.install()
        out = dest.parents[1] / "study.rbxmx"
        command = [sys.executable, dest / "scripts/nova.py", out]
        subprocess.run(command, cwd=out.parent, check=True, timeout=120)
        model = ET.parse(out)
        self.assertEqual(model.find("Item").get("class"), "Tool")
        self.assertEqual(len(model.findall('.//Item[@class="ParticleEmitter"]')), 6)
        props = {
            x.find("Properties/string").text: x.find('Properties/*[@name="Value"]').text
            for x in model.findall(".//Item")
            if x.get("class") in {"IntValue", "StringValue"}
        }
        dims = dict(
            Whirlpool=1024 * 1024,
            Plume=448 * 448,
            Umbra=320 * 320,
            Vault=1024 * 512,
            Dusk=32 * 512,
            Dawn=32 * 512,
            Glass=512 * 256,
            Beacon=256 * 256,
        )
        for name, count in dims.items():
            raw = base64.b64decode(
                "".join(
                    props[name + str(i + 1)] for i in range(int(props[name + "Count"]))
                ),
                validate=True,
            )
            if model.find('.//Item[@class="BoolValue"]') is None:
                import zstandard

                raw = zstandard.ZstdDecompressor().decompress(
                    raw, max_output_size=count * 4
                )
            self.assertEqual(len(raw), count * 4)
            self.assertGreater(max(raw[3::4]), 0)
        self.assertNotEqual(
            subprocess.run(command, cwd=out.parent, stderr=subprocess.PIPE).returncode,
            0,
        )
