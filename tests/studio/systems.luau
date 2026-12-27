--!strict
-- Run on Server in an empty local Play session. Uses only two TestKit modules.
local runService = game:GetService("RunService")
assert(game.PlaceId == 0 and runService:IsStudio() and runService:IsServer() and runService:IsRunning())
local kit = game.ServerStorage.TestKit
local sample = require(kit.Melee)
local route = require(kit.Route)({ AgentRadius = 2, AgentHeight = 5 }, function() end)
local scene = Instance.new("Folder")
scene.Name = "SystemsFixture"
scene.Parent = workspace

local origin = Vector3.new(280, 80, 0)
local function solid(parent: Instance, delta: Vector3, size: Vector3)
    local part = Instance.new("Part")
    part.Anchored = true
    part.Size = size
    part.Position = origin + delta
    part.Parent = parent
    return part
end

local function fighter()
    local rig = Instance.new("Model")
    local h = Instance.new("Humanoid")
    h.RequiresNeck = false
    h.Parent = rig
    rig.Parent = scene
    return rig, h
end

local function check()
    local attacker = fighter()
    local rig, victim = fighter()
    local chest = solid(rig, Vector3.new(0, 0, -6), Vector3.new(2, 3, 1))
    local shield = solid(rig, Vector3.new(0, 0, -3), Vector3.new(4, 4, 1))
    local seen: { [Humanoid]: boolean } = {}
    local function swing()
        return sample(
            attacker,
            CFrame.new(origin),
            Vector3.new(8, 6, 8),
            { [chest] = victim },
            seen,
            function()
                return true
            end
        )
    end
    assert(#swing() == 0 and not seen[victim], "a rig-mounted shield must block contact")
    shield:Destroy()
    assert(swing()[1] == victim and #swing() == 0, "uncovered chest must hit once")
    rig:Destroy()
    attacker:Destroy()

    solid(scene, Vector3.new(0, -1, 0), Vector3.new(80, 2, 40))
    task.wait(1)
    local a, b = origin + Vector3.new(-20, 2, 0), origin + Vector3.new(20, 2, 0)
    local first, outward = route.plan(a, b)
    assert(first == "ok" and outward and #outward >= 2, first)
    local second, home = route.plan(b, a)
    assert(second == "ok" and home and #home >= 2, second)
    assert(not route.advance(2, outward), "old path advanced a replacement")
    assert(not route.advance(#home + 1, home) and not route.advance(1.5, home), "invalid progress")
    assert(route.advance(2, home) and not route.advance(1, home), "progress must be monotonic")
    route.cancel()
    assert(not route.advance(2, home), "cancelled path remained active")
end

local ok, err = pcall(check)
route.destroy()
scene:Destroy()
assert(ok, tostring(err))
return "COMBAT02 rig shield, uncovered hit and replay PASS. NPC02 stale, invalid and cancelled progress PASS"
