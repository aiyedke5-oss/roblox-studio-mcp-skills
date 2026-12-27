"""Run the actual button binding with reduced motion and controllable signals."""

from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "skills/roblox-gui-design/assets/templates/Motion.luau"

SETUP = """
local function signal()
    local callbacks = {}
    return {
        Connect = function(_, fn)
            callbacks[fn] = true
            return {Disconnect=function() callbacks[fn] = nil end}
        end,
        fire = function(...)
            for fn in table.clone(callbacks) do
                if callbacks[fn] then fn(...) end
            end
        end,
        empty = function() return next(callbacks)==nil end
    }
end
local Enum = {
    EasingStyle={Back=1,Quad=2}, EasingDirection={In=1,Out=2},
    UserInputType={MouseButton1=1,Touch=2}, UserInputState={End=1,Cancel=2},
    PreferredInput={Touch=2},KeyCode={ButtonA=3}
}
local game = {GetService=function() return {ReducedMotionEnabled=true} end}
local Motion = (function()
"""

CHECK = """
end)()
local changed,release = signal(),signal()
local button = {
    Interactable=true, Parent=true, MouseEnter=signal(),MouseLeave=signal(),
    SelectionGained=signal(),SelectionLost=signal(), InputBegan=signal(),
    Activated=signal(),Destroying=signal(), GetPropertyChangedSignal=function() return changed end
}
local scale = {IsA=function(_,cls) return cls=="UIScale" end, Parent=button, Scale=1}
button.FindFirstChild=function(_,name) if name=="Press" then return scale end end
local key = {UserInputType=1,GetPropertyChangedSignal=function() return release end}
local n = 0
local function click() n += 1 end
local first = Motion.bind(button, click)
button.InputBegan.fire(key)
assert(scale.Scale == 0.913 and not release.empty())
first()
assert(scale.Scale == 1 and release.empty())
local second = Motion.bind(button, click, {rest=function() return 1.2 end})
button.InputBegan.fire(key)
first()
assert(scale.Scale < 1.2 and not release.empty(), "stale disposal changed a new binding")
button.Interactable = false
changed.fire()
button.Activated.fire()
assert(scale.Scale == 1.2 and n==0 and release.empty())
button.Interactable = true
changed.fire()
button.Activated.fire()
assert(n==1)
button.Destroying.fire()
second()
button.Activated.fire()
assert(n==1 and changed.empty() and button.InputBegan.empty() and button.Activated.empty())
"""


class MotionTest(unittest.TestCase):
    def test_held_disable_and_rebind(self):
        with tempfile.TemporaryDirectory() as tmp:
            probe = Path(tmp) / "press.luau"
            probe.write_text(SETUP + SOURCE.read_text(encoding="utf8") + CHECK, encoding="utf8")
            subprocess.run(["luau", probe], check=True, timeout=10)
