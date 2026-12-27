-- Studio Client only. Run solo at spawn with the bag closed and all shaping off.
assert(game:GetService("RunService"):IsStudio() and game.GameId == 0 and game.PlaceId == 0)
local net = settings().Network
local signal = game.ReplicatedStorage.Tide.Signal
local function settingsNow()
    local record = {}
    for _, prefix in { "Inbound", "Outbound" } do
        for _, key in { "NetworkMinDelayMs", "NetworkJitterMs", "NetworkLossPercent" } do
            record[prefix .. key] = net[prefix .. key]
        end
    end
    return record
end
local baseline = settingsNow()
for _, v in baseline do
    assert(v == 0, "Requires a zero baseline")
end
local result = { before = baseline }
local function sample()
    local times = {}
    task.wait(1.25)
    for i = 1, 4 do
        local dt = nil
        local t = os.clock()
        local listen = signal.OnClientEvent:Connect(function(tag)
            if tag == "State" and not dt then
                dt = (os.clock() - t) * 1000
            end
        end)
        signal:FireServer("Ready")
        task.wait(1.2)
        listen:Disconnect()
        table.insert(times, dt or -1)
    end
    return times
end
local ok, err = pcall(function()
    result.baselineMs = sample()
    net.InboundNetworkMinDelayMs = 80
    net.OutboundNetworkMinDelayMs = 80
    result.delayed = settingsNow()
    result.shapedMs = sample()
end)
for _, key in { "InboundNetworkMinDelayMs", "OutboundNetworkMinDelayMs" } do
    pcall(function()
        net[key] = baseline[key]
    end)
end
result.after = settingsNow()
for k, v in result.after do
    assert(v == baseline[k], "Restore " .. k .. " in Studio")
end
assert(ok, tostring(err))
return game.HttpService:JSONEncode(result)
