import importlib.util
import re
import tempfile
import unittest
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("checks", ROOT / "scripts/validate.py")
checks = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checks)


class ValidationTest(unittest.TestCase):
    def test_model_gallery_and_credits(self):
        readme = (ROOT / "README.md").read_text(encoding="utf8")
        section = readme.split("## 3D Modeling\n", 1)[1].split("## Choose a skill\n", 1)[0]
        gallery, credits = section.split("### Reference & Credits\n", 1)
        images = re.findall(r"\]\(skills/roblox-3d-modeling/(examples/[^)]+)\)", gallery)
        self.assertCountEqual(images, checks.MODEL_EXAMPLES)
        self.assertIn("3D Modeling skill", credits)
        self.assertIn("respective creators", credits)

    def test_readme_gallery(self):
        intro, body = (ROOT / "README.md").read_text(encoding="utf8").split("## Install\n", 1)
        self.assertNotIn("docs/images/tidebound/", intro + body)
        intro, gallery = intro.split("## GUI Showcase\n", 1)
        self.assertIn("[GUI Showcase](#gui-showcase)", intro)
        self.assertIn("### Reference & Credits", gallery)
        self.assertIn("Inspired by visual references", gallery)
        self.assertIn("### Reference & Credits", intro)
        for handle in ("candyousee", "mostnormalofficial", "lokio289", "mos2good"):
            self.assertIn(f"[@{handle}](https://www.tiktok.com/@{handle})", intro)
        names = ("Nova", "Tutulma", "Kor", "Kutup")
        previews = ["showcase/vfx/" + name.lower() + ".webp" for name in names]
        base = "https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/"
        links = re.findall(r"\[!\[[^\]]+\]\(([^)]+)\)\]\(([^)]+)\)", intro)
        self.assertEqual(links, [(p, base + n + "-1440p60.mp4") for p, n in zip(previews, names)])
        for _, url in links:
            self.assertEqual(intro.count("](" + url + ")"), 2)
        images = {"docs/images/gui/" + name for name in checks.GUI_CAPTURES}
        featured = {"docs/images/gui/" + name + ".png" for name in
                    ("winter-pass", "pet-index", "daily-bonus", "rebirth", "patch-notes")}
        captures = re.findall(r"\[!\[[^\]]+\]\(([^)]+)\)\]\(([^)]+)\)", gallery)
        self.assertCountEqual(captures, [(name, name) for name in featured])
        self.assertEqual(set(re.findall(r"\]\((docs/images/gui/[^)]+)\)", body)), images - featured)
        for name in sorted(images.union(previews)):
            with self.subTest(name=name):
                image = ROOT / name
                self.assertTrue(0 < image.stat().st_size <= checks.file_limit(image))
                checks.privacy_check(image)

    def test_png_metadata_and_trailing_data(self):
        data = (ROOT / "docs/images/archive/Valley.png").read_bytes()
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "sample.png"
            path.write_bytes(data)
            checks.privacy_check(path)
            content = b"tEXtComment\0private"
            block = (
                (len(content) - 4).to_bytes(4, "big")
                + content
                + zlib.crc32(content).to_bytes(4, "big")
            )
            for bad in (data[:-12] + block + data[-12:], data + b"note", data[:-1]):
                path.write_bytes(bad)
                with self.assertRaises(ValueError):
                    checks.privacy_check(path)

    def test_private_data(self):
        for sample in (
            b"C:/Users/" + b"name/path",
            b"/home/" + b"user/",
            b"person" + b"@example.org",
        ):
            self.assertIsNotNone(checks.PRIVATE.search(sample))
        self.assertIsNone(checks.PRIVATE.search(b"game:GetService('Players')"))

    def test_manifest_rejections(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp) / "sample"
            folder.mkdir()
            for metadata in (
                "name: mismatch\ndescription: sample",
                "name: sample\ndescription: a\ndescription: b",
                "name: sample\ndescription: ''",
            ):
                with self.subTest(metadata=metadata):
                    (folder / "SKILL.md").write_text(
                        f"---\n{metadata}\n---\n# Instructions\n", encoding="utf8"
                    )
                    with self.assertRaises(ValueError):
                        checks.metadata(folder)

    def test_broken_links_and_placeholders(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            original = checks.ROOT, checks.SKILLS
            try:
                checks.ROOT, checks.SKILLS = root, root / "skills"
                page = root / "case.md"
                for body in (
                    "",
                    "[Missing](absent.md)",
                    "[Escape](../file.md)",
                    "[TODO: write me]",
                ):
                    with self.subTest(body=body):
                        page.write_text(body, encoding="utf8")
                        with self.assertRaises(ValueError):
                            checks.inspect_files([page], root)
            finally:
                checks.ROOT, checks.SKILLS = original
