--!strict
local summary = require("../skills/roblox-performance-optimizer/assets/templates/FrameStats")
local samples: { number } = table.create(20, 10)
samples[1], samples[20] = 100, 20
local report = assert(summary(samples, 20, 20))
assert(report.p50ms == 10 and report.p95ms == 20 and report.p99ms == 100)
assert(report.overBudget == 1 and report.maxMs == 100 and report.capped)
assert(math.abs(report.fps - 20 / 0.3) < 0.001 and samples[1] == 100)
assert(not summary({ 12 }, 2, 20))
assert(not assert(summary({ 20, 20 }, 3, 20)).capped)
for _, bad in { 0, -1, 0 / 0, math.huge } do
    assert(not pcall(summary.summarize, { 10, bad }, 2, 20))
    assert(not pcall(summary.summarize, { 10, 20 }, 2, bad))
end
assert(not pcall(summary.summarize, samples, 19, 20))
assert(not pcall(summary.summarize, { [1] = 1, [3] = 3 }, 3, 20))
print("PERF02 PASS nearest rank, frame budget, cap, order, empty and invalid samples")

local rolling = summary.new(37, 18)
assert(not rolling.report())
local history: { number } = {}
for i = 1, 500 do
    local dt = 1 + (17 * i) % 30
    rolling.push(dt)
    table.insert(history, dt)
    if #history > 37 then
        table.remove(history, 1)
    end
    if i > 1 then
        local got = assert(rolling.report())
        local reference = assert(summary(history, 37, 18))
        assert(got.frames == #history and got.dropped == i - #history)
        assert(got.overBudget == reference.overBudget and got.capped == reference.capped)
        assert(got.p50ms == reference.p50ms and got.p95ms == reference.p95ms)
        assert(got.p99ms == reference.p99ms and got.maxMs == reference.maxMs)
        assert(got.seconds == reference.seconds)
    end
end
local final = assert(rolling.report())
for _, bad in { 0, -1, 0 / 0, math.huge } do
    assert(not pcall(rolling.push, bad))
    assert(not pcall(summary.new, bad, 18))
end
assert(assert(rolling.report()).dropped == final.dropped)
rolling.reset()
assert(not rolling.report() and final.frames == 37)
rolling.push(10)
rolling.push(18)
local fresh = assert(rolling.report())
assert(fresh.frames == 2 and fresh.overBudget == 0 and fresh.dropped == 0)
print("PERF03 PASS rolling evictions, retained percentiles, rejected intervals and reset")
