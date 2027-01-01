import unittest

from scripts import route, validate

NAME = "roblox-3d-modeling"


class Modeling(unittest.TestCase):
    def test_six_references(self):
        folder = validate.SKILLS / NAME
        self.assertEqual(len(validate.MODEL_EXAMPLES), 6)
        validate.metadata(folder)
        for key in validate.MODEL_EXAMPLES:
            path = folder / key
            with self.subTest(image=key):
                self.assertLessEqual(path.stat().st_size, validate.file_limit(path))
                validate.privacy_check(path)

    def test_briefs_and_exclusions(self):
        for brief in ["Roblox realistic vehicle model", "Roblox model a modular house",
                      "Roblox 3D anime character model", "Roblox 3D modeling from a sketch",
                      "Roblox 3D asset from reference", "Roblox görselden modelle",
                      "Roblox sculpt a creature", "Roblox model a chair", "Roblox voxel model",
                      "Roblox anime character", "Roblox bir araba modelle", "Roblox cartoon prop",
                      "Konteyner modeli", "Roblox silah modelle", "Roblox model a lighthouse",
                      "Rüzgâr türbini modelini oluştur", "Roblox container model",
                      "Roblox için 3D konteyner yap", "Roblox 3D bir silah oluştur"]:
            plan = route.recommend(brief)
            self.assertIn(NAME, [s["skill"] for s in plan["steps"]], brief)
            self.assertEqual({s["tool"] for s in plan["tools"]}, {"Blender", "Roblox Studio"})
        for brief in ["Roblox data model", "Roblox veri modeli", "Roblox shop GUI", "Roblox model viewer button",
                      "outside Roblox 3D model", "Roblox character animation", "Roblox 3D GUI",
                      "Roblox 3D VFX", "Roblox language model"]:
            self.assertNotIn(NAME, [s["skill"] for s in route.recommend(brief)["steps"]])
