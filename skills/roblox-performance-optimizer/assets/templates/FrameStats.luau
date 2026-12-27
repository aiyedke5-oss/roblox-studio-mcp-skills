--!strict
-- Input is a dense array of measured frame intervals in milliseconds.
export type Summary = {
    frames: number,
    seconds: number,
    fps: number,
    p50ms: number,
    p95ms: number,
    p99ms: number,
    maxMs: number,
    budgetMs: number,
    overBudget: number,
    capped: boolean,
    dropped: number,
}

local function validate(cap: number, budgetMs: number)
    assert(budgetMs > 0 and budgetMs < math.huge)
    assert(cap >= 2 and cap <= 10000 and cap % 1 == 0)
end

local function summarize(durations: { number }, cap: number, budgetMs: number): Summary?
    validate(cap, budgetMs)
    local n = #durations
    assert(n <= cap)
    local sum, late, count = 0, 0, 0
    for index, dt in durations do
        assert(index % 1 == 0 and index >= 1 and index <= n and dt > 0 and dt < math.huge)
        sum += dt
        count += 1
        if dt > budgetMs then
            late += 1
        end
    end
    assert(count == n and sum < math.huge)
    if n < 2 then
        return nil
    end
    local sorted = table.clone(durations)
    table.sort(sorted)
    return {
        frames = n,
        seconds = sum / 1000,
        fps = 1000 * n / sum,
        p50ms = sorted[math.ceil(n * 0.5)],
        p95ms = sorted[math.ceil(n * 0.95)],
        p99ms = sorted[math.ceil(n * 0.99)],
        maxMs = sorted[n],
        budgetMs = budgetMs,
        overBudget = late,
        capped = n == cap,
        dropped = 0,
    }
end

-- Constant work per frame. Sort a private copy only when the caller asks for a result.
local function new(cap: number, budgetMs: number)
    validate(cap, budgetMs)
    local samples = table.create(cap) :: { number }
    local cursor, dropped = 1, 0
    return table.freeze({
        push = function(milliseconds: number)
            assert(milliseconds > 0 and milliseconds < math.huge)
            if samples[cursor] then
                dropped += 1
            end
            samples[cursor] = milliseconds
            cursor = cursor % cap + 1
        end,
        report = function(): Summary?
            local result = summarize(samples, cap, budgetMs)
            if result then
                result.dropped = dropped
            end
            return result
        end,
        reset = function()
            table.clear(samples)
            cursor, dropped = 1, 0
        end,
    })
end

-- Retain direct FrameStats(samples, cap, budgetMs) calls used by FrameSample.
return table.freeze(setmetatable({ new = new, summarize = summarize }, {
    __call = function(_, durations: { number }, cap: number, budgetMs: number)
        return summarize(durations, cap, budgetMs)
    end,
}))
