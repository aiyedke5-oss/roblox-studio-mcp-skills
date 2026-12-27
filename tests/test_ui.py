"""Offline checks of the shipped images, UI assembly and actual Luau modules."""

import hashlib
import re
import struct
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "skills/roblox-ui-auto-layout/assets"
TEMPLATES = ASSETS / "templates"
DEMO = ROOT / "demo"


def source(path):
    return path.read_text(encoding="utf8")


def run_code(body):
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "exercise.luau"
        path.write_text(body, encoding="utf8")
        subprocess.run(["luau", path], check=True, timeout=20)


class UIValidation(unittest.TestCase):
    def test_asset_identity_and_alpha(self):
        images = {
            "Atlas.png": (672, "aac6871bff4c163624a1a70a71ad076d8da48715d33a0d6048d08b5ead0d2ae1"),
            "Stud.png": (96, "f7d01656ddb7061b8cf47018045cc9850ae1c5102dca3be0c5b67de420222b55"),
        }
        self.assertEqual({p.name for p in (ASSETS / "sunfin").iterdir()}, set(images))
        for name, (side, fingerprint) in images.items():
            data = (ASSETS / "sunfin" / name).read_bytes()
            self.assertTrue(data.startswith(b"\x89PNG\r\n\x1a\n"))
            self.assertEqual(struct.unpack(">IIBB", data[16:26]), (side, side, 8, 6))
            self.assertEqual(hashlib.sha256(data).hexdigest(), fingerprint)

    def test_icon_contract(self):
        run_code(
            """
local Vector2 = {new=function(x,y) return {X=x,Y=y} end, zero={}}
local UDim2 = {fromOffset=Vector2.new}
local Enum = {ScaleType={Tile="tile", Fit="fit"}}
local registry = (function()
"""
            + source(TEMPLATES / "IconRegistry.luau")
            + """
end)()
local rects, n = {},0
local view={}
for key,item in registry.items do
    n+=1
    assert(#item.purpose>0 and #item.license>0 and #item.status>0)
    assert(registry.apply(view,key) and view.Image==item.id)
    if key=="Stud" then
        assert(item.source=="Stud.png" and item.id=="rbxassetid://72939595953404")
        assert(view.ScaleType=="tile" and view.TileSize.X==32 and view.ImageRectSize==Vector2.zero)
    else
        assert(item.source=="Atlas.png" and item.id=="rbxassetid://80591341535183")
        local p,side=view.ImageRectOffset,view.ImageRectSize.X
        assert(view.ScaleType=="fit" and side==view.ImageRectSize.Y and side>0)
        assert(p.X>=0 and p.Y>=0 and p.X+side<=672 and p.Y+side<=672)
        for _,q in rects do
            assert(math.abs(p.X-q.X)>=side or math.abs(p.Y-q.Y)>=side)
        end
        table.insert(rects,p)
    end
end
assert(n==10 and #rects==9 and not registry.apply(view,"Absent") and view.Image=="")
assert(not pcall(registry.apply,view,"Stud",0))
"""
        )

    def test_replacement_images_are_data(self):
        tool = [sys.executable, DEMO / "assemble.py", "--images"]
        ids = ("80591341535183", "72939595953404")
        body = subprocess.check_output([*tool, *ids]).decode("utf8")
        self.assertIn("User-supplied IDs", body)
        self.assertNotIn("Loaded in local Edit", body)
        for pair in ((ids[0], ids[0]), (ids[0], '"]===]'), ("0", ids[1]), (ids[0],)):
            p = subprocess.run([*tool, *pair], capture_output=True, check=False)
            self.assertNotEqual(p.returncode, 0)
            self.assertFalse(p.stdout)

    def test_assembly(self):
        script = subprocess.check_output([sys.executable, DEMO / "assemble.py"]).decode("utf8")
        self.assertNotIn("-- INSERT SOURCES", script)
        self.assertEqual(script.count('put("LocalScript"'), 1)
        self.assertEqual(script.count('put("Script"'), 1)
        self.assertEqual(script.count('Instance.new("ScreenGui")'), 1)
        self.assertEqual(script.count('Instance.new("RemoteEvent")'), 1)
        installed = re.findall(r'put\("ModuleScript", ui, "(\w+)"', script)
        self.assertEqual(len(installed), len(set(installed)))
        self.assertEqual(
            set(installed), {p.stem for p in TEMPLATES.glob("*.luau")} - {"FitGrid", "WindowGrid"}
        )
        for name in re.findall(r'module\("(\w+)"\)', source(DEMO / "Controls.client.luau")):
            self.assertIn(name, installed)
        for guard in ("game.PlaceId == 0", "game.GameId == 0", ":IsEdit()", "#root:GetChildren() == 0"):
            self.assertIn(guard, script)
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "Sunfin.luau"
            path.write_text(script, encoding="utf8")
            subprocess.run(["luau-compile", "--null", path], check=True, timeout=20)

    def test_button_rebind_and_teardown(self):
        # Restrict the fake surface to actual connection and motion contracts.
        run_code(
            """
local function signal()
    local slots={}
    return {
        Connect=function(_,fn)
            slots[fn]=true
            return {Disconnect=function() slots[fn]=nil end}
        end,
        fire=function(...)
            for fn in slots do fn(...) end
        end,
        count=function()
            local n=0
            for _ in slots do n+=1 end
            return n
        end,
    }
end
local reduction,modality,disable=signal(),signal(),signal()
local gs={GetPropertyChangedSignal=function() return reduction end}
local input={InputEnded=signal(),WindowFocusReleased=signal(),PreferredInput=1,
    GetPropertyChangedSignal=function() return modality end}
local live=0
local tween={Create=function(_,target,_,goal)
    live+=1
    return {Play=function() target.Scale=goal.Scale end,Cancel=function() end,
            Destroy=function() live-=1 end}
end}
local game={GetService=function(_,name)
    return ({TweenService=tween,GuiService=gs,UserInputService=input})[name]
end}
local Enum={PreferredInput={KeyboardAndMouse=1},UserInputType={MouseButton1=1,Touch=2},
    KeyCode={ButtonA=3},EasingStyle={Quad=1},EasingDirection={Out=2}}
local TweenInfo={new=function() return {} end}
local script={Parent={ConnectionCleanup="cleanup",Theme="theme"}}
local cleanup=(function()
"""
            + source(TEMPLATES / "ConnectionCleanup.luau")
            + """
end)()
local require=function(name)
    return if name=="cleanup" then cleanup else {AnimationDuration={Press=.09,Hover=.12}}
end
local bind=(function()
"""
            + source(TEMPLATES / "ButtonAnimator.luau")
            + """
end)()
local b={Active=true,Interactable=true,Destroying=signal(),MouseEnter=signal(),MouseLeave=signal(),
    InputBegan=signal(),SelectionGained=signal(),SelectionLost=signal(),
    GetPropertyChangedSignal=function() return disable end,
    SetAttribute=function(self,key,val) self[key]=val end}
local s={Scale=1,Parent={},IsDescendantOf=function() return true end}
local old=bind(b,s)
local stop=bind(b,s)
old()
assert(b.MouseEnter.count()==1 and input.InputEnded.count()==1 and live==1)
b.MouseEnter.fire()
assert(s.Scale>1)
for _=1,10 do
    local key={UserInputType=1}
    b.InputBegan.fire(key)
    assert(s.Scale<1 and b.MotionState=="Pressed")
    input.InputEnded.fire(key)
    assert(s.Scale>1 and b.MotionState=="Hover" and live==1)
end
b.MouseLeave.fire()
b.SelectionGained.fire()
assert(b.MotionState=="Selected" and s.Scale>1)
gs.ReducedMotionEnabled=true
reduction.fire()
assert(s.Scale==1 and live==0)
b.Active=false
disable.fire()
assert(b.MotionState=="Disabled")
b.Destroying.fire()
stop()
assert(b.MotionState==nil and b.MouseEnter.count()==0 and input.InputEnded.count()==0)
assert(reduction.count()==0 and modality.count()==0 and live==0)
"""
        )

    def test_preload_deadline_and_disposal(self):
        run_code(
            """
local later, worker, mode, calls
local task={
    delay=function(_,fn,arg) later=function() fn(arg) end end,
    defer=function(fn) worker=fn end,
}
local game={GetService=function()
    return {PreloadAsync=function(_,items,fn)
        assert(#items==1)
        if mode=="throw" then error("offline") end
        if mode=="late" then later() end
        fn(items[1].Image,{Name="Success"})
    end}
end}
local loadImages=(function()
"""
            + source(TEMPLATES / "AssetPreloader.luau")
            + """
end)()
for kind,expected in {normal="Success", late="Timeout", throw="Failed", cancel=false} do
    calls,mode=0,kind
    local result=nil
    local cancel=loadImages({{Image="a"},{Image="a"},{Image=""}},1,function(report)
        result=report.a
        calls+=1
    end)
    if kind=="cancel" then cancel() end
    worker()
    later()
    assert(calls==(if expected then 1 else 0) and (result or false)==expected)
end
"""
        )

    def test_private_shop(self):
        limiter = ROOT / "skills/luau-server-authority/assets/templates/RateLimiter.luau"
        run_code(
            """
local function signal()
    return {Connect=function(self,fn) self.fire=fn end}
end
local channel={OnServerEvent=signal(),IsA=function(_,cls) return cls=="RemoteEvent" end}
local reply
function channel:FireClient(p,serial,code,coins,bag,pin)
    reply={p,serial,code,coins,table.clone(bag),pin}
end
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
local remotes={WaitForChild=function() return channel end}
local shared={WaitForChild=function() return remotes end}
local game={GetService=function(_,name) return if name=="Players" then players else shared end}
local script={Parent={}}
local require=function()
"""
            + source(limiter)
            + """
end
local now=0
local os={clock=function() return now end}
"""
            + source(DEMO / "Shop.server.luau")
            + """
local user,other={Parent=players},{Parent=players}
players.PlayerAdded.fire(user)
players.PlayerAdded.fire(other)
local function send(p,id,...)
    reply=nil
    channel.OnServerEvent.fire(p,id,...)
    return reply
end
assert(send(user,1,"buy","Board",-20)[3]=="invalid")
assert(send(user,2,"pin","Duck")[3]=="invalid")
assert(send(user,3,"buy","Board")[3]=="bought")
assert(send(user,3,"buy","Board")[3]=="owned" and reply[4]==100)
assert(send(user,4,"buy","Duck")[3]=="funds" and not reply[5].Duck)
assert(not send(user,5,"read",""))
assert(send(other,1,"read","")[4]==350 and next(reply[5])==nil)
now=2
assert(not send(user,0/0,"read",""))
assert(send(user,6,"pin","Board")[6]=="Board" and reply[4]==100)
players.PlayerRemoving.fire(user)
assert(not send(user,7,"read",""))
"""
        )
