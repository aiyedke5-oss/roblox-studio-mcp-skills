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
}
return function(durations: { number }, cap: number, budgetMs: number): Summary?
    assert(budgetMs > 0 and budgetMs < math.huge)
    local n = #durations
    assert(cap >= 2 and cap <= 10000 and cap % 1 == 0 and n <= cap)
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
    }
end
