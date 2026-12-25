--!strict
-- Play Client command. Compare identical static content with repeated vs one-time property updates.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsClient())
local sample = require(game.ReplicatedStorage.TestKit.FrameSample)
local run = game:GetService("RunService")
local group = Instance.new("Folder")
group.Name = "PerfFixture"
local items: { Part } = {}
for i = 1, 200 do
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Size = Vector3.one
    part.Position = Vector3.new(i % 20, 1, math.floor(i / 20))
    part.Parent = group
    table.insert(items, part)
end
group.Parent = workspace
local connection: RBXScriptConnection? = nil
local writes = 0
local function sync()
    for i, part in items do
        part:SetAttribute("Slot", i)
        writes += 1
    end
end
local function measure(repeated: boolean)
    if repeated then
        connection = run.Heartbeat:Connect(sync)
    end
    task.wait(0.5)
    writes = 0
    sync()
    local observation = sample(3, 2000)
    if connection then
        connection:Disconnect()
        connection = nil
    end
    assert(observation, "no render interval data")
    for i, part in items do
        assert(part:GetAttribute("Slot") == i)
    end
    return { calls = writes, sample = observation }
end
local ok, result = pcall(function()
    local baseline = measure(true)
    local once = measure(false)
    assert(baseline.calls > once.calls and once.calls == 200)
    return { repeated = baseline, once = once, viewport = tostring(workspace.CurrentCamera.ViewportSize) }
end)
if connection then
    connection:Disconnect()
end
group:Destroy()
assert(ok, tostring(result))
return result
