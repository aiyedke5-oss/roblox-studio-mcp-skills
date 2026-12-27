"""The CLI is an optional integration check. These local shape checks run in CI."""
from pathlib import Path
import tempfile
import unittest

from scripts.check_discovery import verify


class Discovery(unittest.TestCase):
    def test_enumeration_checks_scope_identity_status_and_errors(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            skill = root / "gui" / "SKILL.md"
            skill.parent.mkdir()
            skill.write_text("fixture", encoding="utf8")
            item = dict(name="gui", path=str(skill), scope="repo", enabled=True)
            entry = {"skills": [item], "errors": []}
            self.assertEqual(verify(entry, root, ["gui"]), 1)
            for changes in (dict(enabled=False), dict(scope="user"), dict(name="other"), dict(path=folder)):
                with self.assertRaises(ValueError):
                    verify(dict(entry, skills=[dict(item, **changes)]), root, ["gui"])
            for bad in (dict(entry, skills=[item, item]), dict(entry, errors=["parse"]), dict(entry, skills=[])):
                with self.assertRaises(ValueError):
                    verify(bad, root, ["gui"])
