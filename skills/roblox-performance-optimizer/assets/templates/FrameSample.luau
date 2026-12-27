--!strict
-- Client diagnostic. Ignore the first interval, which may precede subscription.
local RunService = game:GetService("RunService")
local summarize = require(script.Parent.FrameStats)
return function(seconds: number, cap: number, budgetMs: number?)
    assert(RunService:IsClient() and seconds > 0 and seconds <= 60)
    assert(cap >= 2 and cap <= 10000 and cap % 1 == 0)
    local durations: { number } = {}
    local started = false
    local connection = RunService.PreRender:Connect(function(dt)
        if started and dt > 0 and #durations < cap then
            table.insert(durations, dt * 1000)
        end
        started = true
    end)
    local deadline = os.clock() + seconds
    repeat
        task.wait()
    until os.clock() >= deadline or #durations >= cap
    connection:Disconnect()
    return summarize(durations, cap, budgetMs or 1000 / 60)
end
