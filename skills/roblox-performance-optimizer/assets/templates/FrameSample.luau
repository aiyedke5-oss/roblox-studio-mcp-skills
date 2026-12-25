--!strict
-- Client diagnostic. Ignore the first interval, which may precede subscription.
local RunService = game:GetService("RunService")
return function(seconds: number, cap: number)
    assert(RunService:IsClient() and seconds > 0 and seconds <= 60)
    assert(cap >= 2 and cap <= 10000 and cap % 1 == 0)
    local durations: { number } = {}
    local elapsed = 0
    local started = false
    local connection = RunService.PreRender:Connect(function(dt)
        if started and dt > 0 and #durations < cap then
            elapsed += dt
            table.insert(durations, dt * 1000)
        end
        started = true
    end)
    local deadline = os.clock() + seconds
    repeat
        task.wait()
    until os.clock() >= deadline or #durations >= cap
    connection:Disconnect()
    local n = #durations
    if n < 2 then
        return nil
    end
    table.sort(durations)
    return {
        frames = n,
        seconds = elapsed,
        fps = n / elapsed,
        p50ms = durations[math.ceil(n * 0.5)],
        p95ms = durations[math.ceil(n * 0.95)],
        capped = n == cap,
    }
end
