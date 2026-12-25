--!strict
-- Server command in Play. Empty local place, no Studio publishing or data stores.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsServer())
local Route = require(game.ServerStorage.TestKit.Route)
local settings =
    { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 5 }
local origin = Vector3.new(180, 32, 0)
local start = origin + Vector3.new(-24, 2, 0)
local finish = origin + Vector3.new(24, 2, 0)
local group = Instance.new("Folder")
group.Name = "PathFixture"
group.Parent = workspace
local function solid(pos: Vector3, size: Vector3)
    local p = Instance.new("Part")
    p.Size = size
    p.Anchored = true
    p.Position = pos
    p.Parent = group
    return p
end
local blocked = 0
local driver = Route(settings, function()
    blocked += 1
end)
local function run()
    solid(origin - Vector3.yAxis, Vector3.new(80, 2, 72))
    task.wait(0.8)
    local rig = Instance.new("Model")
    rig.Name = "Guard"
    local body = solid(start + Vector3.yAxis, Vector3.new(2, 2, 1))
    body.Name = "HumanoidRootPart"
    body.Parent = rig
    local h = Instance.new("Humanoid")
    h.RequiresNeck = false
    h.HipHeight = 2
    h.Parent = rig
    rig.PrimaryPart = body
    rig.Parent = group
    body.Anchored = false
    task.wait(0.4)
    local first, initial = driver.plan(start, finish)
    assert(first == "ok" and initial and #initial > 1, first)
    driver.advance(2)
    local gate = solid(origin + Vector3.new(0, 6, 0), Vector3.new(4, 12, 18))
    local untilBlocked = os.clock() + 3
    repeat
        task.wait(0.1)
    until blocked > 0 or os.clock() > untilBlocked
    -- A bounded fallback checks the actual obstruction even if the event never fires.
    local scan = RaycastParams.new()
    scan.IncludeInstances = { gate }
    assert(blocked > 0 or workspace:Raycast(start, finish - start, scan), "no reason to replan")
    local second, points = driver.plan(start, finish)
    assert(second == "ok" and points, second)
    local detour = 0
    local onlyGate = RaycastParams.new()
    onlyGate.IncludeInstances = { gate }
    for index, point in points do
        detour = math.max(detour, math.abs(point.Position.Z))
        if index > 1 then
            local previous = points[index - 1].Position
            assert(
                not workspace:Raycast(previous + Vector3.yAxis, point.Position - previous, onlyGate),
                "crossed gate"
            )
        end
    end
    assert(detour >= 9, "no detour")
    local function flatDistance(goal: Vector3)
        return ((goal - body.Position) * Vector3.new(1, 0, 1)).Magnitude
    end
    local walkUntil = os.clock() + 9
    for i, point in points do
        driver.advance(i)
        h:MoveTo(point.Position)
        while flatDistance(point.Position) > 1.5 and os.clock() < walkUntil do
            task.wait(0.05)
            assert(h.Health > 0 and body.Position.Y > origin.Y, "fell")
            local offset = body.Position - origin
            assert(math.abs(offset.X) >= 2 or math.abs(offset.Z) >= 9, "inside gate")
        end
        assert(flatDistance(point.Position) <= 1.5, "walk timeout at " .. i .. " " .. tostring(body.Position))
    end
    local distance = flatDistance(finish)
    assert(distance < 2, "arrival")
    rig:Destroy()
    driver.cancel()

    -- Invalidate while ComputeAsync yields, as on target loss.
    local stale = nil
    task.spawn(function()
        stale = driver.plan(start, finish)
    end)
    driver.cancel()
    local endTime = os.clock() + 3
    repeat
        task.wait()
    until stale ~= nil or os.clock() > endTime
    assert(stale == "stale", tostring(stale))

    local controllers = {}
    local completed = 0
    for i = 1, 32 do
        local c = Route(settings, function() end)
        table.insert(controllers, c)
        local delta = Vector3.new(0, 0, (i % 9) - 4)
        if c.plan(start + delta, finish + delta) == "ok" then
            completed += 1
        end
        if i % 4 == 0 then
            task.wait(0.05)
        end
    end
    for _, c in controllers do
        c.destroy()
    end
    assert(completed == 32, tostring(completed))
    gate.Size = Vector3.new(4, 12, 90)
    task.wait(1)
    local final = driver.plan(start, finish)
    assert(final == "unreachable", final)
    return {
        arrivalError = distance,
        initial = #initial,
        detour = detour,
        waypoints = #points,
        blockedEvents = blocked,
        canceled = stale,
        controllers = completed,
        sealed = final,
    }
end
local ok, result = pcall(run)
driver.destroy()
group:Destroy()
assert(ok, tostring(result))
assert(driver.plan(start, finish) == "closed")
return result
