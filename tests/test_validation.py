import importlib.util
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("checks", ROOT / "scripts/validate.py")
checks = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checks)


class ValidationTest(unittest.TestCase):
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
                for body in ("", "[Missing](absent.md)", "[Escape](../file.md)", "[TODO: write me]"):
                    with self.subTest(body=body):
                        page.write_text(body, encoding="utf8")
                        with self.assertRaises(ValueError):
                            checks.inspect_files([page], root)
            finally:
                checks.ROOT, checks.SKILLS = original
