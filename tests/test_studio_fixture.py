"""Exercise generated Edit commands in Luau without opening Studio or enabling services."""

from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BUILDER = ROOT / "scripts/studio_fixture.py"
MOCK = """
local run = {IsStudio = function() return true end, IsEdit = function() return true end}
local game = {GameId=0, PlaceId=0, GetService=function() return run end}
local function node(kind)
    local children = {}
    return setmetatable({
        ClassName=kind,
        items=children,
        FindFirstChild=function(_, key) return children[key] end,
        GetChildren=function()
            local list={}
            for _,v in children do table.insert(list, v) end
            return list
        end
    },{__newindex=function(self, key, v)
        if key=="Parent" then
            assert(v.items[self.Name]==nil)
            v.items[self.Name]=self
        end
        rawset(self,key,v)
    end})
end
local Instance={new=node}
game.ServerStorage=node("ServerStorage")
game.ReplicatedStorage=node("ReplicatedStorage")
local function apply()
"""
VERIFY = """
end
local private, shared = game.ServerStorage, game.ReplicatedStorage
game.PlaceId=1
assert(not pcall(apply))
game.PlaceId=0
game.GameId=1
assert(not pcall(apply))
assert(#private:GetChildren()==0 and #shared:GetChildren()==0)
game.GameId=0
assert(apply()==PRIVATE+SHARED)
local function check(store,count)
    local kit=store.items.TestKit
    if count==0 then assert(kit==nil) return end
    assert(#kit:GetChildren()==count)
    for name,m in kit.items do
        assert(m.ClassName=="ModuleScript" and m.Source:sub(1,9)=="--!strict")
        if name=="Melee" or name=="Route" then assert(store==private) end
        if name=="Impact" or name=="PlayCue" then assert(store==shared) end
    end
end
check(private,PRIVATE)
check(shared,SHARED)
assert(not pcall(apply))
check(private,PRIVATE)
check(shared,SHARED)
"""


class StudioFixtureTest(unittest.TestCase):
    def test_scoped_kits_and_collision(self):
        counts = {
            "world": (3, 0),
            "kiln": (3, 0),
            "combat": (2, 0),
            "animation": (0, 4),
            "ui": (0, 1),
            "performance": (0, 2),
            "all": (8, 7),
        }
        with tempfile.TemporaryDirectory() as folder:
            for name, (private, shared) in counts.items():
                with self.subTest(name=name):
                    command = subprocess.check_output(
                        [sys.executable, BUILDER, name], cwd=folder, encoding="utf8"
                    )
                    script = Path(folder) / (name + ".luau")
                    verify = VERIFY.replace("PRIVATE", str(private)).replace("SHARED", str(shared))
                    script.write_text(MOCK + command + verify, encoding="utf8")
                    subprocess.run(["luau", script], check=True, timeout=15)

    def test_unknown_pack_produces_no_source(self):
        result = subprocess.run([sys.executable, BUILDER, "../"], capture_output=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(result.stdout, b"")

    def test_urn_obj_indices_and_units(self):
        script = ROOT / "skills/roblox-mesh-materials/scripts/export_urn.luau"
        lines = subprocess.check_output(["luau", script], encoding="utf8").splitlines()
        points = [list(map(float, s.split()[1:])) for s in lines if s.startswith("v ")]
        faces = [s.split()[1:] for s in lines if s.startswith("f ")]
        self.assertEqual((len(points), len(faces)), (66, 128))
        self.assertAlmostEqual(max(p[1] for p in points) - min(p[1] for p in points), 1.12)
        counts = [sum(s.startswith(k) for s in lines) for k in ("v ", "vt ", "vn ")]
        for face in faces:
            self.assertEqual(len(face), 3)
            for vertex in face:
                ids = [int(i) for i in vertex.split("/")]
                self.assertEqual(len(ids), 3)
                self.assertTrue(all(1 <= i <= n for i, n in zip(ids, counts)))
