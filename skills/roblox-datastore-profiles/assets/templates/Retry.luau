--!strict
-- Outer scheduler for transient failures, never call inside an UpdateAsync transform.
type Status = "ok" | "retry" | "uncertain" | "denied"
type Clock = { now: () -> number, sleep: (number) -> (), jitter: () -> number }

return function(clock: Clock, deadline: number, budget: () -> boolean, attempt: () -> Status): string
    for n = 0, 4 do
        if not (clock.now() < deadline) then
            return "deadline"
        end
        if budget() then
            if not (clock.now() < deadline) then
                return "deadline"
            end
            local success, status = pcall(attempt)
            -- A thrown error might have happened after commit. Reconcile first.
            if not success then
                return "uncertain"
            end
            if status ~= "retry" then
                return status
            end
        end
        if n == 4 then
            break
        end
        local delay = math.min(8, 0.5 * 2 ^ n) * math.clamp(clock.jitter(), 0, 1)
        if clock.now() + delay >= deadline then
            return "deadline"
        end
        clock.sleep(delay)
    end
    return "exhausted"
end
