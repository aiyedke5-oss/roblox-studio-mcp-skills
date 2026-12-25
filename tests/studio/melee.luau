--!strict
-- Server command in a disposable Play session.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsServer())
local sample = require(game.ServerStorage.TestKit.Melee)
local folder = Instance.new("Folder")
folder.Name = "MeleeTest"
folder.Parent = workspace
local origin = CFrame.new(80, 40, 0)
local function part(parent: Instance, delta: Vector3)
    local p = Instance.new("Part")
    p.Anchored = true
    p.Size = Vector3.new(1, 2, 1)
    p.CFrame = origin + delta
    p.Parent = parent
    return p
end
local function rig(z: number)
    local m = Instance.new("Model")
    local h = Instance.new("Humanoid")
    h.RequiresNeck = false
    h.Parent = m
    m.Parent = folder
    local a = part(m, Vector3.new(0, 0, z))
    local b = part(m, Vector3.new(0.75, 0, z))
    return m, h, a, b
end
local function check()
    local attacker = rig(0)
    local _, victim, left, right = rig(-5)
    local _, ally, a = rig(-4)
    a.Position += Vector3.new(2, 0, 0)
    local _, _, far = rig(-8.3)
    local registered = {
        [left] = victim,
        [right] = victim,
        [a] = ally,
        [far] = far.Parent:FindFirstChildOfClass("Humanoid"),
    }
    local wall = part(folder, Vector3.new(0, 0, -2))
    wall.Size = Vector3.new(10, 10, 1)
    local function swing(seen: { [Humanoid]: boolean })
        return sample(attacker, origin, Vector3.new(7, 5, 8), registered, seen, function(h: Humanoid)
            return h ~= ally
        end)
    end
    local seen = {}
    assert(#swing(seen) == 0, "cover")
    wall:Destroy()
    local hits = swing(seen)
    assert(#hits == 1 and hits[1] == victim, "eligibility")
    victim:TakeDamage(10)
    assert(#swing(seen) == 0 and victim.Health == 90, "replay")
    assert(#swing({}) == 1, "new swing")
    victim.Health = 0
    assert(#swing({}) == 0, "dead or out of reach")
end
local ok, message = pcall(check)
folder:Destroy()
assert(ok, tostring(message))
return "COMBAT01 wall, team, two limbs, range, dead and replay PASS"
