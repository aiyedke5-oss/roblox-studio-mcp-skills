import contextlib
import hashlib
import io
import runpy
import tempfile
import unittest
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

from scripts import release, toolchain


class ReleaseTest(unittest.TestCase):
    @staticmethod
    def demo_files():
        root = release.ROOT
        builder = release.DEMO / "build.py"
        demo = runpy.run_path(str(root / builder))
        paths = [builder, release.DEMO / "Icons.png"]
        paths.extend(p.relative_to(root) for p in (root / release.DEMO).glob("*.luau"))
        for catalog in (demo["SHARED"], demo["SERVER"]):
            for skill, names in catalog.items():
                paths.extend(Path("skills", skill, "assets/templates", name + ".luau") for name in names)
        tree = {}
        for path in paths:
            data = (root / path).read_bytes()
            if path.suffix == ".luau":
                # Exercise a package with different line endings from the checkout.
                data = data.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")
            tree[path.as_posix()] = (0o100644, data)
        return tree

    def test_reproducible_bytes_and_exact_inventory(self):
        tree = {"install.sh": (0o100755, b"test\n"), "LICENSE": (0o100644, b"terms\n")}
        with tempfile.TemporaryDirectory() as tmp:
            first, second, output = [Path(tmp) / s for s in ("one.zip", "two.zip", "out")]
            release.write_archive(first, b"commit", tree)
            release.write_archive(second, b"commit", dict(reversed(tree.items())))
            self.assertEqual(first.read_bytes(), second.read_bytes())
            with self.assertRaises(FileExistsError):
                release.write_archive(first, b"commit", tree)
            release.unpack_verified(first, b"commit", tree, output)
            self.assertEqual((output / "LICENSE").read_bytes(), b"terms\n")
            changed = dict(tree, LICENSE=(0o100644, b"other\n"))
            with self.assertRaisesRegex(ValueError, "payload"):
                release.unpack_verified(second, b"commit", changed, Path(tmp) / "different")
            with zipfile.ZipFile(second, "a") as archive:
                archive.writestr("../outside.txt", "unexpected")
            with self.assertRaisesRegex(ValueError, "inventory"):
                release.unpack_verified(second, b"commit", tree, Path(tmp) / "changed")
            self.assertFalse((Path(tmp) / "outside.txt").exists())

    def test_refuse_paths_outside_distribution(self):
        for path in (
            "..", "C:/Users/sample.md", "demo/../outside.md", "demo/extra:stream.txt",
            "scripts/CON.py", "scripts/dir\\file.py", "docs/.private.txt", "docs/.env",
            "tests/__pycache__/extra.py", "skills/unknown/SKILL.md", "demo/unknown.exe",
            "docs/owner.png", "showcase/extra.mp4",
        ):
            with self.subTest(path=path), self.assertRaises(ValueError):
                release.check_name(path)

    def test_release_refuses_uncommitted_or_linked_content(self):
        with patch.object(release, "git", return_value=b" M scripts/install.py\0"):
            with self.assertRaisesRegex(ValueError, "clean checkout"):
                release.snapshot()
        rows = b"120000 blob object  4\tdocs/guide.md\0"
        with patch.object(release, "git", side_effect=[b"", b"commit", rows]):
            with self.assertRaisesRegex(ValueError, "nonregular"):
                release.snapshot()

    def test_release_checks_git_asset_bytes_and_written_copy(self):
        row = b"100644 blob object  4\tdemo/tidebound/Icons.png\0"
        with patch.object(release, "git", side_effect=[row, b"object blob 4\nbad!\n"]):
            with self.assertRaisesRegex(ValueError, "Icons.png"):
                release.read_tree(b"commit")
        tree = self.demo_files()
        tree.update({"install.sh": (0o100755, b"test\n"), "LICENSE": (0o100644, b"terms\n")})
        with (
            tempfile.TemporaryDirectory() as tmp,
            patch.object(release, "snapshot", return_value=(b"commit", tree)),
            patch.object(release, "clean_install"),
            contextlib.redirect_stdout(io.StringIO()),
        ):
            out = Path(tmp).resolve() / "package"
            release.build(out)
            lines = (out / "SHA256SUMS").read_text(encoding="ascii").splitlines()
            self.assertEqual(len(lines), 3)
            self.assertTrue((out / "Tidebound.rbxlx").is_file())
            for line in lines:
                digest, name = line.split("  ")
                self.assertEqual(hashlib.sha256((out / name).read_bytes()).hexdigest(), digest)
            with self.assertRaises(FileExistsError):
                release.build(out)
            again = out.parent / "repeat"
            release.build(again)
            for file in out.iterdir():
                self.assertEqual(file.read_bytes(), (again / file.name).read_bytes())
            damaged = out.parent / "damaged"
            with (
                patch.object(release.shutil, "copyfileobj", return_value=None),
                self.assertRaisesRegex(ValueError, "Written release file differs"),
            ):
                release.build(damaged)
            self.assertFalse((damaged / "SHA256SUMS").exists())

    def test_place_rejects_qa_hooks_injected_source_and_icon_edits(self):
        folder = release.ROOT
        demo = runpy.run_path(str(folder / release.DEMO / "build.py"))
        data = demo["build"]()
        self.assertGreaterEqual(release.verify_place(data, folder, demo), 22)
        qa = runpy.run_path(str(folder / "scripts/qa_tidebound.py"))["build"]()
        with self.assertRaisesRegex(ValueError, "Unexpected Tidebound item"):
            release.verify_place(qa, folder, demo)
        for name, field, reason in (
            ("Signal", "Name", "Unexpected Tidebound item"),
            ("ExpeditionServer", "Source", "script differs"),
            ("Sweep", "Source", "script differs"),
            ("Controls", "Source", "script differs"),
            ("Band7", "Value", "icon data differs"),
            ("Workspace", "StreamingEnabled", "streaming setting"),
            ("Tidebound", "ResetOnSpawn", "respawn setting"),
        ):
            with self.subTest(name=name):
                place = ET.fromstring(data)
                item, = [p for p in place.iter("Properties") if p.findtext("string[@name='Name']") == name]
                item.find(f"*[@name='{field}']").text = "TideProbe"
                with self.assertRaisesRegex(ValueError, reason):
                    release.verify_place(ET.tostring(place), folder, demo)

    def test_scan_includes_new_files_and_excludes_local_scratch(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(release.validate, "ROOT", Path(tmp)):
            root = Path(tmp)
            private = root / ".scratch" / "local.txt"
            private.parent.mkdir()
            private.write_text("private fixture", encoding="utf8")
            candidate = root / "new.md"
            candidate.write_text("public fixture", encoding="utf8")

            def inspect(args, *, cwd, env, **_):
                self.assertIn("--ignore-gitleaks-allow", args)
                self.assertEqual([p.name for p in cwd.iterdir()], ["new.md"])
                self.assertEqual((cwd / "new.md").read_bytes(), candidate.read_bytes())
                self.assertFalse(any(k.startswith("GITLEAKS_") for k in env))

            with patch.object(release.validate.subprocess, "run", inspect):
                release.validate.scan_secrets([candidate])
                with self.assertRaisesRegex(ValueError, "scratch"):
                    release.validate.scan_secrets([candidate, private])

    def test_toolchain_enforces_download_and_extraction_limits(self):
        with self.assertRaisesRegex(ValueError, "size limit"):
            toolchain.read_limited(io.BytesIO(b"abc"), 2)
        self.assertEqual(toolchain.read_limited(io.BytesIO(b"ab"), 2), b"ab")
        package = io.BytesIO()
        with zipfile.ZipFile(package, "w") as bundle:
            bundle.writestr("demo.exe", b"qa")
            bundle.writestr("demo", b"qa")
            bundle.writestr("../../other", b"no")
        contents = package.getvalue()

        def fetch(url, **kwargs):
            response = io.BytesIO(contents)
            response.geturl = lambda: url
            return response

        def install(target, digest):
            asset = ("demo.zip", digest)
            tools = {"sample/test/tag": (("demo",), asset, asset)}
            with patch.object(toolchain, "RELEASES", tools):
                toolchain.install(target)

        with (tempfile.TemporaryDirectory() as tmp,
              patch.object(toolchain.urllib.request, "urlopen", fetch),
              patch.object(toolchain.platform, "machine", return_value="x86_64"),
              patch.object(toolchain, "sys", SimpleNamespace(platform="linux"))):
            root = Path(tmp).resolve()
            with self.assertRaisesRegex(SystemExit, "Checksum mismatch"):
                install(root / "rejected", "0" * 64)
            self.assertEqual(list((root / "rejected").iterdir()), [])
            install(root / "accepted", hashlib.sha256(contents).hexdigest())
            self.assertEqual([p.name for p in (root / "accepted").iterdir()], ["demo"])
