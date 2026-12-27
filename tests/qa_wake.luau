-- Tidebound Play client. Exercises real Parts detached from the rendered world.
local T = game.ReplicatedStorage.Tide
local Wake = require(T.Wake)
local Budget = require(T.BurstBudget)
local host = Instance.new("Folder")
local results = {}
local modes = { "Slash", "Guard", "Dash", "Wave", "Nova", "Recoil", "Victory", "Light", "Parry", "Hit" }
for _, compact in { false, true } do
    local w = Wake.new(host, Budget, compact)
    local cf = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -8)
    for i = 1, 100 do
        for j = 1, 12 do
            w.emit(j, modes[(j + i) % #modes + 1], cf, 0, 1)
        end
        w.step(0.19, i % 2 == 0)
        local peak = w.stats()
        assert(peak.allocated <= peak.cap and peak.used <= peak.cap and peak.active <= 9)
        w.cancel(1)
        w.step(2, false)
        local stats = w.stats()
        assert(stats.active == 0 and stats.used == 0 and stats.allocated == stats.pooled)
        if i % 20 == 0 then
            task.wait()
        end
    end
    local subject = Instance.new("Part")
    subject.Parent = host
    w.emit(1, "Guard", cf, 0, 0, subject)
    subject:Destroy()
    w.step(0.1, false)
    assert(w.stats().active == 0 and w.stats().used == 0)
    local before = w.stats()
    w.destroy()
    assert(#host:GetChildren() == 0 and w.stats().allocated == 0)
    table.insert(results, { compact = compact, cycles = 100, before = before, after = w.stats() })
end
host:Destroy()
return game.HttpService:JSONEncode(results)
