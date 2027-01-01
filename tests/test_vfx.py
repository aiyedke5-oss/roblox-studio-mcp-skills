import unittest

from scripts import route, validate


class VisualReferences(unittest.TestCase):
    def test_bilingual(self):
        for brief in ("bana kılıç vfx yap", "KILIÇ EFEKTİ YAP", "make me a sword VFX",
                      "create a sword slash", "Roblox UI olmadan ateş efekti yap"):
            with self.subTest(brief=brief):
                plan = route.recommend(brief)
                self.assertEqual([s["skill"] for s in plan["steps"]], [route.FX])
                self.assertEqual({t["tool"] for t in plan["tools"]},
                                 {"Blender", "Roblox Studio", "VFX Studio"})
        for brief in ("Unity sword VFX", "Roblox efekt olmadan", "Roblox no VFX"):
            self.assertEqual(route.recommend(brief)["steps"], [])

    def test_sequences(self):
        root = validate.FRAME_ROOT
        index = (root / "index.md").read_text(encoding="utf8")
        expected = []
        for clip, count in validate.CLIPS.items():
            for n in range(1, count + 1, 16):
                expected.append(f"[{n:04}–{min(n+15,count):04}]({clip}/sheet-{n:06}.webp)")
        self.assertEqual([line[2:] for line in index.splitlines() if line.startswith("- ")], expected)
        self.assertEqual(len(expected), 169)
        self.assertEqual(set(root.rglob("*.webp")), validate.FRAMES)
        self.assertEqual(len(validate.FRAMES), 2700 + 169)
