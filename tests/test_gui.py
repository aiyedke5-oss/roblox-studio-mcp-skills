import hashlib
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from scripts.validate import GUI_EXAMPLES

ROOT = Path(__file__).resolve().parents[1]
NAME = "roblox-gui-design"


class GuiInstallTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="skill case ")
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name)
        self.target = self.root / NAME

    def call(self, action, success=True):
        p = subprocess.run([sys.executable, str(ROOT / "scripts/install.py"), action, "--skill", NAME, "--root", str(self.root)],
                           capture_output=True, text=True)
        self.assertEqual(p.returncode == 0, success, p.stdout + p.stderr)

    def test_lifecycle(self):
        adjacent = self.root / "other"
        adjacent.write_text("keep")
        self.call("list")
        self.call("install")
        self.call("check")
        self.assertEqual((self.target / "SKILL.md").read_bytes(), (ROOT / "skills" / NAME / "SKILL.md").read_bytes())
        self.call("install")
        self.call("update")
        self.call("check")
        self.call("remove")
        self.assertFalse(self.target.exists())
        self.assertEqual(adjacent.read_text(), "keep")

    def test_unmanaged(self):
        self.target.mkdir()
        self.call("install")
        for action in ("check", "update", "remove"):
            self.call(action, False)
        self.assertTrue(self.target.is_dir())

    def test_edits_survive(self):
        self.call("install")
        file = self.target / "SKILL.md"
        file.write_text("local work")
        for action in ("check", "update", "remove"):
            self.call(action, False)
        self.assertEqual(file.read_text(), "local work")

    def test_extra_file_and_invalid_receipt(self):
        self.call("install")
        note = self.target / "notes.md"
        note.write_text("custom text")
        for action in ("check", "update", "remove"):
            self.call(action, False)
        self.assertEqual(note.read_text(), "custom text")
        note.unlink()
        (self.target / ".roblox-studio-mcp-skills.sha256").write_text("[]")
        self.call("remove", False)
        self.assertTrue((self.target / "SKILL.md").is_file())

    def test_visual_references(self):
        self.call("install")
        files = {p.relative_to(self.target).as_posix() for p in self.target.rglob("*") if p.is_file()}
        self.assertEqual(files, {"SKILL.md", ".roblox-studio-mcp-skills.sha256", *GUI_EXAMPLES})
        entry = (self.target / "SKILL.md").read_text("utf8")
        images = re.findall(r"!\[[^\]]+\]\(([^)]+)\)", entry)
        self.assertEqual(len(images), 9)
        self.assertCountEqual(images, GUI_EXAMPLES.keys())
        for name, digest in GUI_EXAMPLES.items():
            with self.subTest(name=name):
                self.assertEqual(hashlib.sha256((self.target / name).read_bytes()).hexdigest(), digest)
