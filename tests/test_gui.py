import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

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

    def test_technical_payload(self):
        self.call("install")
        for path in self.target.rglob("*"):
            if path.is_file() and path.name != ".roblox-studio-mcp-skills.sha256":
                self.assertIn(path.suffix, {".md", ".luau", ".py", ".yaml"})
                self.assertNotRegex(path.read_text("utf-8"), r"(?i)showcase/|rbxassetid://\d+|assets/(art|examples)")
        for name in ("Motion", "Surface", "Effects", "Selection"):
            path = Path("assets/templates") / (name + ".luau")
            self.assertEqual((self.target / path).read_bytes(), (ROOT / "skills" / NAME / path).read_bytes())

    def test_standalone_production_guides(self):
        self.call("install")
        entry = (self.target / "SKILL.md").read_text("utf8")
        for name in ("production", "field-notes", "quality", "assets"):
            relative = f"references/{name}.md"
            self.assertIn(f"]({relative})", entry)
            self.assertEqual((self.target / relative).read_bytes(), (ROOT / "skills" / NAME / relative).read_bytes())

    def test_client_helpers(self):
        self.call("install")
        entry = self.root / "entry.luau"
        entry.write_text("", encoding="utf8")
        out = self.root / "helpers.luau"
        subprocess.run([sys.executable, str(self.target / "scripts/bundle.py"), str(entry), str(out)],
                       check=True)
        fixture = (ROOT / "tests/gui_helpers.luau").read_text("utf8")
        inspect = (self.target / "scripts/inspect.luau").read_text("utf8")
        body = fixture.replace("-- BUNDLE", out.read_text("utf8")).replace("-- INSPECT", inspect)
        out.write_text(body, encoding="utf8")
        subprocess.run(["luau", str(out)], check=True)

    def test_preview(self):
        self.call("install")
        example = ROOT / "tests/Input.client.luau"
        out = self.root / "try.luau"
        cmd = [sys.executable, str(self.target / "scripts/bundle.py"), str(example), str(out)]
        subprocess.run(cmd, check=True)
        before = out.read_bytes()
        self.assertIn(b"local Selection = (function()", before)
        selected = self.root / "tabs.luau"
        subprocess.run([*cmd[:-1], str(selected), "--module", "Selection"], check=True)
        partial = selected.read_text("utf8")
        self.assertIn("local Selection =", partial)
        self.assertNotIn("local Surface =", partial)
        bad = [*cmd[:-1], str(self.root / "bad.luau"), "--module", "../bad"]
        self.assertNotEqual(subprocess.run(bad, capture_output=True).returncode, 0)
        self.assertFalse((self.root / "bad.luau").exists())
        subprocess.run(["luau-compile", "--null", str(out)], check=True)
        self.assertTrue(before.endswith(example.read_bytes().replace(b"\r\n", b"\n")))
        self.assertNotEqual(subprocess.run(cmd, capture_output=True).returncode, 0)
        self.assertEqual(before, out.read_bytes())
        cmd[-2:] = [str(ROOT / "tests/Play.client.luau"), str(self.root / "play.luau")]
        subprocess.run(cmd, check=True)
        subprocess.run(["luau-compile", "--null", cmd[-1]], check=True)
