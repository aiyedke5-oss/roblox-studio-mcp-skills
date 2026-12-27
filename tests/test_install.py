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
        self.assertEqual(self.call("list").count("managed"), 12)
        self.assertEqual(self.call("check").count("Verified"), 12)
        self.call("remove", success=False)
        self.call("remove", "--skill", "../outside", success=False)
        self.call("remove", "--skill", NAME)
        self.assertFalse(self.dest.exists())
        self.assertTrue(list(self.root.parent.glob(f".roblox-skills-*/{NAME}/SKILL.md")))

    def test_ui_standalone_and_binary_identity(self):
        name = "roblox-ui-auto-layout"
        self.call("install", "--skill", name)
        folder = self.root / name
        self.assertEqual(list(self.root.iterdir()), [folder])
        self.assertTrue((folder / "scripts/ExplorerAudit.luau").is_file())
        self.assertTrue((folder / "references/explorer-architecture.md").is_file())
        for reference in (
            "arcade.jpg",
            "fables.jpg",
            "direction.md",
            "construction.md",
            "review.md",
        ):
            ref = Path("references/visual-style") / reference
            self.assertEqual(
                (folder / ref).read_bytes(), (ROOT / "skills" / name / ref).read_bytes()
            )
        image = folder / "assets/sunfin/Atlas.png"
        original = (ROOT / "skills" / name / "assets/sunfin/Atlas.png").read_bytes()
        self.assertEqual(image.read_bytes(), original)
        image.write_bytes(original.replace(b"\r\n", b"\n", 1))
        self.assertIn(f"{name}: protected", self.call("list"))
        self.call("update", "--skill", name, success=False)
        self.assertNotEqual(image.read_bytes(), original)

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

    def test_empty_options_do_not_expand_scope(self):
        env = dict(os.environ, PYTHON=sys.executable)
        for option in ("-Skill", "-Root"):
            args = ["-Root", str(self.root)] if option == "-Skill" else []
            result = subprocess.run(
                ["pwsh", "-NoProfile", "-File", ROOT / "install.ps1", "update", *args, option, ""],
                env=dict(env, HOME=str(self.root), USERPROFILE=str(self.root)),
                check=False,
                cwd=self.root.parents[1],
                capture_output=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(self.dest.exists())
        result = subprocess.run(
            [sys.executable, ROOT / "scripts/install.py", "update", "--root", ""],
            check=False,
            cwd=self.root.parents[1],
            capture_output=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root.parents[1] / NAME).exists())

    def test_entry_points(self):
        for shell, script, flag in [
            ("pwsh", "install.ps1", "-Root"),
            ("bash", "install.sh", "--root"),
        ]:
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
                self.assertEqual(len(list(target.iterdir())), 12)
