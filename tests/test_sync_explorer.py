"""Check source selection, read-only drift reports and repeatable Explorer synchronization."""

import importlib.util
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


def load(name):
    spec = importlib.util.spec_from_file_location(name, Path(__file__).resolve().parents[1] / "scripts" / (name + ".py"))
    output = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(output)
    return output


sync = load("sync_explorer")


def fixture(root):
    for rel in sync.RESOURCES:
        for skill in (sync.SOURCE, *sync.DESTINATIONS):
            path = root / skill / rel
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(f"source {rel} ✓\n".encode())


class SyncTest(unittest.TestCase):
    def test_checkout_and_validator_agree(self):
        self.assertCountEqual(
            (sync.SOURCE, *sync.DESTINATIONS), load("validate").EXPLORER_SKILLS
        )
        self.assertEqual(sync.sync(), [])

    def test_read_only_drift_write_and_second_pass(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            fixture(root)
            source = root / sync.SOURCE / sync.RESOURCES[0]
            own = root / sync.DESTINATIONS[0] / "SKILL.md"
            own.write_bytes(b"untouched")
            source.write_bytes(b"new canonical\n")
            missing = root / sync.DESTINATIONS[0] / sync.RESOURCES[1]
            missing.unlink()
            expected = [name + "/" + sync.RESOURCES[0] for name in sync.DESTINATIONS]
            expected.append(missing.relative_to(root).as_posix())
            self.assertEqual(sync.sync(root), expected)
            self.assertFalse(missing.exists())
            self.assertNotEqual((root / expected[0]).read_bytes(), source.read_bytes())
            self.assertEqual(sync.sync(root, write=True), expected)
            self.assertEqual((root / expected[0]).read_bytes(), source.read_bytes())
            self.assertEqual(sync.sync(root, write=True), [])
            self.assertEqual(own.read_bytes(), b"untouched")

    def test_preflight_blocks_writes_on_link_or_missing_source(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            fixture(root)
            edited = root / sync.DESTINATIONS[0] / sync.RESOURCES[0]
            edited.write_bytes(b"manual edit")
            unsafe = root / sync.DESTINATIONS[-1] / sync.RESOURCES[-1]
            with patch.object(Path, "is_junction", lambda path: path == unsafe.parent):
                with self.assertRaises(ValueError):
                    sync.sync(root, write=True)
            (root / sync.SOURCE / sync.RESOURCES[-1]).unlink()
            with self.assertRaises(ValueError):
                sync.sync(root, write=True)
            self.assertEqual(edited.read_bytes(), b"manual edit")
