import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAME = "luau-server-authority"


class InstallTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name) / "test root" / "skills"
        self.dest = self.root / NAME

    def call(self, *args, success=True):
        p = subprocess.run(
            [sys.executable, ROOT / "scripts/install.py", *args, "--root", self.root],
            check=False,
            capture_output=True,
            text=True,
        )
        self.assertEqual(p.returncode == 0, success, p.stderr)
        return p.stdout

    def test_lifecycle(self):
        self.assertIn("absent", self.call("list"))
        self.assertFalse(self.root.exists())
        self.call("install", "--skill", NAME)
        self.assertEqual(list(self.root.iterdir()), [self.dest])
        self.assertIn("Skipped", self.call("install", "--skill", NAME))
        self.call("update")
        self.assertEqual(self.call("list").count("managed"), 8)
        self.call("remove", success=False)
        self.call("remove", "--skill", "../outside", success=False)
        self.call("remove", "--skill", NAME)
        self.assertFalse(self.dest.exists())
        self.assertTrue(list(self.root.parent.glob(f".roblox-skills-*/{NAME}/SKILL.md")))

    def test_protect_changes(self):
        self.call("install")
        note = self.dest / "private.txt"
        note.write_text("personal", encoding="utf8")
        for action in ("update", "remove"):
            self.call(action, "--skill", NAME, success=False)
        self.assertEqual(note.read_text(), "personal")
        untouched = self.root / "another-skill"
        untouched.mkdir()
        self.call("install")
        self.assertTrue(untouched.is_dir())

    def test_link_or_junction(self):
        self.root.mkdir(parents=True)
        other = self.root.parent / "other"
        other.mkdir()
        if os.name == "nt":
            subprocess.run(
                [
                    "pwsh",
                    "-NoProfile",
                    "-Command",
                    "New-Item -ItemType Junction -Path $env:LINK -Target $env:OTHER | Out-Null",
                ],
                env=dict(os.environ, LINK=str(self.dest), OTHER=str(other)),
                check=True,
            )
        else:
            self.dest.symlink_to(other, target_is_directory=True)
        self.call("update", "--skill", NAME, success=False)
        self.assertTrue(self.dest.samefile(other))

    def test_entry_points(self):
        for shell, script, flag in [("pwsh", "install.ps1", "-Root"), ("bash", "install.sh", "--root")]:
            with self.subTest(shell=shell):
                binary = shutil.which(shell)
                if shell == "bash" and os.name == "nt":
                    binary = str(Path(os.environ["ProgramFiles"]) / "Git/bin/bash.exe")
                self.assertTrue(binary, shell)
                target = self.root / shell
                env = dict(os.environ, PYTHON=sys.executable.replace("\\", "/"))
                subprocess.run(
                    [binary, script, "install", flag, str(target)],
                    cwd=ROOT,
                    env=env,
                    check=True,
                    capture_output=True,
                )
                self.assertTrue((target / NAME / "SKILL.md").is_file())
                self.assertEqual(len(list(target.iterdir())), 8)
