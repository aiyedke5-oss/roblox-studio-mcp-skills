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
    assert(not pcall(summary, { 10, bad }, 2, 20))
    assert(not pcall(summary, { 10, 20 }, 2, bad))
end
assert(not pcall(summary, samples, 19, 20))
assert(not pcall(summary, { [1] = 1, [3] = 3 }, 3, 20))
print("PERF02 PASS nearest rank, frame budget, cap, order, empty and invalid samples")
