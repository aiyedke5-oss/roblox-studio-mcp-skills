import contextlib
import io
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts import install

ROOT = Path(__file__).resolve().parents[1]
NAME = "roblox-3d-modeling"


class InstallTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve() / "test root" / "skills"
        self.dest = self.root / NAME

    def call(self, *args, success=True):
        p = subprocess.run(
            [sys.executable, ROOT / "scripts/install.py", *args, "--root", self.root],
            check=False,
            capture_output=True,
            text=True,
            timeout=40,
            cwd=self.root.parents[1],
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
        self.assertEqual(self.call("list").count("managed"), 3)
        self.assertEqual(self.call("check").count("Verified"), 3)
        self.call("remove", success=False)
        self.call("remove", "--skill", "../outside", success=False)
        self.call("remove", "--skill", NAME)
        self.assertFalse(self.dest.exists())
        self.assertTrue(list(self.root.parent.glob(f".roblox-skills-*/{NAME}/SKILL.md")))

    def test_personal_clients_and_project_preflight(self):
        home = self.root.parent / "home"
        project = self.root.parent / "sample project"
        env = dict(os.environ, HOME=str(home), USERPROFILE=str(home))

        def cli(action, *args, success=True):
            proc = subprocess.run(
                [sys.executable, ROOT / "scripts/install.py", action, "--skill", NAME, *args],
                env=env, text=True, capture_output=True, timeout=40,
            )
            self.assertEqual(proc.returncode == 0, success, proc.stderr)
            return proc.stdout

        cli("install", "--client", "claude")
        self.assertTrue((home / ".claude/skills" / NAME / "SKILL.md").is_file())
        self.assertFalse((home / ".agents").exists())
        cli("install")
        self.assertEqual(cli("check", "--client", "both").count("Verified"), 2)
        flags = ["--client", "both", "--project", project]
        self.assertEqual(cli("update", *flags, "--dry-run").count("Would update"), 2)
        cli("install", *flags, "--root", self.root, success=False)
        cli("install", "--client", "both", "--root", self.root, success=False)
        self.assertFalse(project.exists())
        cli("install", "--client", "claude", "--project", project)
        local = project / ".claude/skills" / NAME / "SKILL.md"
        local.write_bytes(b"local edit")
        cli("update", *flags, success=False)
        self.assertFalse((project / ".agents").exists())
        self.assertEqual(local.read_bytes(), b"local edit")
        cli("install", *flags)
        self.assertTrue((project / ".agents/skills" / NAME / "SKILL.md").is_file())
        self.assertEqual(local.read_bytes(), b"local edit")
        self.assertEqual(cli("check", "--client", "both").count("Verified"), 2)

    def test_previous_codex_and_claude_receipts(self):
        self.call("install", "--skill", NAME)
        marker = self.dest / install.MARKER
        marker.write_bytes(f"{install.digest(self.dest)}\nv0.5.0 {NAME}\n".encode())
        self.assertEqual(install.inspect_skill(self.dest).version, "v0.5.0")
        self.call("update", "--skill", NAME)
        self.assertEqual(install.inspect_skill(self.dest).version, install.VERSION)

    def test_previous_release_receipt_upgrade_and_recovery(self):
        flags = ["--skill", NAME]
        self.call("install", *flags)
        marker = self.dest / install.MARKER
        (self.dest / "SKILL.md").write_bytes(b"prior version")
        previous = f"{install.digest(self.dest)}\nv0.4.0 {NAME}\n".encode()
        marker.write_bytes(previous)
        self.assertIn("v0.4.0 (outdated)", self.call("doctor", *flags))
        self.call("update", *flags, "--dry-run")
        self.assertEqual(marker.read_bytes(), previous)
        self.call("update", *flags)
        self.call("check", *flags)
        (old,) = self.root.parent.glob(f".roblox-skills-*/{NAME}")
        self.assertEqual((old / install.MARKER).read_bytes(), previous)
        self.call("remove", *flags)
        self.call("restore", *flags, "--backup", old)
        self.assertEqual(marker.read_bytes(), previous)
        self.assertEqual((self.dest / "SKILL.md").read_bytes(), b"prior version")

    def test_doctor_reports_renamed_skill_without_modifying_it(self):
        previous = self.root / "roblox-mesh-materials"
        previous.mkdir(parents=True)
        note = previous / "SKILL.md"
        note.write_bytes(b"local edits")
        report = self.call("doctor", "--skill", NAME)
        self.assertIn(previous.name, report)
        self.assertIn("7 files", report)
        self.call("update", "--skill", NAME)
        self.assertEqual(note.read_bytes(), b"local edits")

    def test_exact_catalog_and_isolated_installs(self):
        expected = {"roblox-vfx", "roblox-gui-design", "roblox-3d-modeling"}
        self.assertEqual(set(install.NAMES), expected)
        for name in sorted(expected):
            with self.subTest(name=name):
                self.call("install", "--skill", name)
                self.assertEqual(list(self.root.iterdir()), [self.root / name])
                self.assertEqual(install.digest(self.root / name), install.digest(ROOT / "skills" / name))
                self.call("check", "--skill", name)
                self.call("remove", "--skill", name)
        self.call("install", "--skill", "retired-example", success=False)

    def test_update_preserves_unlisted_folders(self):
        other = self.root / "previous-package"
        other.mkdir(parents=True)
        note = other / "SKILL.md"
        note.write_bytes(b"local edits")
        self.call("update", "--dry-run")
        self.assertEqual(list(self.root.iterdir()), [other])
        self.call("update")
        self.call("check")
        self.assertEqual(note.read_bytes(), b"local edits")
        self.assertEqual(set(x.name for x in self.root.iterdir()), set(install.NAMES) | {other.name})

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

    def test_nested_link_is_rejected_before_descent(self):
        self.call("install", "--skill", NAME)
        link = self.dest / "loop"
        if os.name == "nt":
            subprocess.run(
                ["pwsh", "-NoProfile", "-Command",
                 "New-Item -ItemType Junction -Path $env:LINK -Target $env:OTHER | Out-Null"],
                env=dict(os.environ, LINK=str(link), OTHER=str(self.dest)),
                check=True,
            )
        else:
            link.symlink_to(self.dest, target_is_directory=True)
        self.call("update", "--skill", NAME, success=False)
        self.assertTrue(link.samefile(self.dest))

    def test_preview_and_restore_preserve_both_copies(self):
        flags = ["--skill", NAME]
        self.assertIn("absent", self.call("doctor", *flags))
        self.assertIn("Would install", self.call("install", "--dry-run", *flags))
        self.assertFalse(self.root.exists())
        self.call("install", *flags)
        self.assertIn(install.VERSION + " (current files)", self.call("doctor", *flags))
        original = (self.dest / install.MARKER).read_bytes()
        self.call("remove", *flags)
        (old,) = self.root.parent.glob(f".roblox-skills-*/{NAME}")
        self.call("restore", "--backup", old.parent, *flags, success=False)
        args = ["restore", "--backup", old, *flags]
        self.call(*args, "--dry-run")
        self.assertFalse(self.dest.exists())
        self.call(*args)
        self.call(*args, success=False)
        self.assertEqual((self.dest / install.MARKER).read_bytes(), original)
        self.assertEqual((old / install.MARKER).read_bytes(), original)
        self.call("check", *flags)
        self.call("remove", *flags)
        (old / "notes.txt").write_text("changed", encoding="utf8")
        self.call(*args, success=False)
        self.assertFalse(self.dest.exists())

    def test_receipt_migration_and_rollback_after_failed_rename(self):
        self.call("install", "--skill", NAME)
        marker = self.dest / install.MARKER
        bare = (install.digest(self.dest) + "\r\n").encode()
        marker.write_bytes(bare)
        self.call("check", "--skill", NAME)
        rename = Path.rename

        def interrupt(staged, dst):
            if staged.name == "new":
                raise PermissionError("simulated failure after backup")
            return rename(staged, dst)

        with (
            patch.object(Path, "rename", interrupt),
            contextlib.redirect_stdout(io.StringIO()),
            self.assertRaises(PermissionError),
        ):
            install.perform("update", self.root, [NAME])
        self.assertEqual(marker.read_bytes(), bare)
        self.call("update", "--skill", NAME)
        self.assertIn(install.VERSION.encode(), marker.read_bytes())
        self.assertTrue(any(path.read_bytes() == bare for path in
                            self.root.parent.glob(f".roblox-skills-*/{NAME}/{install.MARKER}")))

    def test_collection_preflight_protects_new_folders_and_bounded_reads(self):
        name = install.NAMES[-1]
        self.call("install", "--skill", name)
        extra = self.root / name / "personal"
        extra.mkdir()
        self.call("update", success=False)
        self.assertTrue(extra.is_dir())
        self.assertFalse(self.dest.exists())
        with (extra / "private.bin").open("wb") as file:
            file.truncate(install.MAX_FILE + 1)
        with self.assertRaisesRegex(ValueError, "Size limit"):
            install.inspect_skill(self.root / name)
        self.assertTrue((extra / "private.bin").is_file())

    def test_dedicated_root_and_skill_enforced_by_api(self):
        for action, root, names in (
            ("install", ROOT, [NAME]),
            ("install", ROOT / "skills", [NAME]),
            ("install", ROOT / "skills" / NAME / "copy", [NAME]),
            ("install", self.root / ".." / "escape", [NAME]),
            ("install", self.root, ["../other"]),
            ("remove", self.root, install.NAMES),
            ("unknown", self.root, [NAME]),
        ):
            with self.subTest(action=action, names=names), self.assertRaises(ValueError):
                install.perform(action, root, names, dry_run=True)
        self.assertFalse(self.root.exists())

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
                path = str(ROOT / script)
                if shell == "bash":
                    path = path.replace("\\", "/")
                version_flag = "-Version" if shell == "pwsh" else "--version"
                version = subprocess.check_output(
                    [binary, path, version_flag], cwd=self.root.parents[1], env=env, text=True
                )
                self.assertEqual(version.strip(), install.VERSION)
                subprocess.run(
                    [binary, path, "install", flag, str(target)],
                    cwd=self.root.parents[1],
                    env=env,
                    check=True,
                    capture_output=True,
                )
                self.assertTrue((target / NAME / "SKILL.md").is_file())
                self.assertEqual(len(list(target.iterdir())), 3)
