import importlib.util
import re
import subprocess
import tempfile
import unittest
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("checks", ROOT / "scripts/validate.py")
checks = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checks)


class ValidationTest(unittest.TestCase):
    def test_readme_gallery(self):
        intro, body = (ROOT / "README.md").read_text(encoding="utf8").split("## Install\n", 1)
        self.assertNotIn("docs/images/tidebound/", intro + body)
        intro, gallery = intro.split("## GUI Showcase\n", 1)
        self.assertIn("[GUI Showcase](#gui-showcase)", intro)
        self.assertIn("### Reference & Credits", gallery)
        self.assertIn("These GUI showcases are AI-assisted technical studies", gallery)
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

    def test_documented_shop(self):
        source = (ROOT / "skills/luau-server-authority/references/shop.md").read_text(
            encoding="utf8"
        )
        (shop,) = re.findall(r"```luau\n(.*?)\n```", source, re.DOTALL)
        setup = """
local function signal()
    return {Connect = function(self, fn) self.fire = fn end}
end
local function remote(name)
    return {IsA = function(_, cls) return cls == name end, OnServerEvent = signal()}
end
local purchase, request = remote("RemoteEvent"), remote("RemoteFunction")
local users = {PlayerAdded = signal(), PlayerRemoving = signal(), GetPlayers = function() return {} end}
local storageMock = {WaitForChild = function(_, name)
    return if name == "BuyUnlock" then purchase else request
end}
local game = {GetService = function(_, name) return if name == "Players" then users else storageMock end}
local os = {clock = function() return 0 end}
"""
        checks = """
local player = {Parent = users}
users.PlayerAdded.fire(player)
purchase.OnServerEvent.fire(player, "Lantern", -1)
assert(not request.OnServerInvoke(player, "Lantern", nil))
assert(profiles[player].tokens == 0 and profiles[player].coins == 100)
profiles[player].tokens = 2
local allowed, cost = request.OnServerInvoke(player, "Lantern")
assert(allowed and cost == 30)
purchase.OnServerEvent.fire(player, "Lantern")
profiles[player].tokens = 2
purchase.OnServerEvent.fire(player, "Lantern")
assert(profiles[player].coins == 70 and profiles[player].owned.Lantern)
users.PlayerRemoving.fire(player)
assert(not request.OnServerInvoke(player, "Lantern") and not profiles[player])
"""
        with tempfile.TemporaryDirectory() as tmp:
            demo = Path(tmp) / "shop.luau"
            demo.write_text(setup + shop + checks, encoding="utf8")
            subprocess.run(["luau", demo], check=True)

    def test_png_metadata_and_trailing_data(self):
        data = (ROOT / "benchmarks/fixtures/mothpost/Valley.png").read_bytes()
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
