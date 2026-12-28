--!strict
local Track = require("../skills/roblox-vfx/assets/templates/CueTrack")
local Budget = require("../skills/roblox-vfx/assets/templates/BurstBudget")

assert(Track.phase(-1, 0, 1) == 0 and Track.phase(1, 0, 2) == 0.5 and Track.phase(5, 0, 2) == 1)
assert(not pcall(Track.phase, 0, 1, 1))
local function empty() end
local function peer(start: number)
    local log: { string } = {}
    local age, released = -1, 0
    local pool = Budget(1, 4)
    local granted, free = pool.reserve(9)
    assert(granted == 4 and free and pool.reserve(1) == 0)
    local track = Track.new(
        start,
        2,
        { { at = 0, key = "start", grace = 0.05 }, { at = 0.5, key = "hit" }, { at = 0.5, key = "audio" } },
        function(key)
            table.insert(log, key)
        end,
        function(t, u)
            assert(u == t / 2 and t > age)
            age = t
        end,
        function()
            released += 1
            if free then
                free()
            end
        end
    )
    return track, function()
        return table.concat(log, ","), age, released, pool.usage()
    end
end
local a, readA = peer(10)
local b, readB = peer(10)
assert(a.step(9) and readA() == "")
assert(a.step(10) and a.step(10.75) and b.step(10.75))
assert(a.step(10.75) and a.step(10.25))
local events, t = readA()
local other, late = readB()
assert(events == "start,hit,audio" and other == "hit,audio" and t == late)
a.cancel()
a.cancel()
assert(not a.step(11) and b.step(11) and not b.step(12))
for _, read in { readA, readB } do
    local _, _, calls, count, units = read()
    assert(calls == 1 and count == 0 and units == 0)
end
local c, status = peer(3)
assert(not c.step(6) and status() == "")
local n = 0
local broken = Track.new(0, 1, {}, empty, function()
    error("paint")
end, function()
    n += 1
end)
assert(not pcall(broken.step, 0.3) and n == 1 and not broken.step(0.9))
assert(
    not pcall(
        Track.new,
        0,
        1,
        { { at = 0.4, key = "x" }, { at = 0.2, key = "y" } } :: { Track.Beat },
        empty,
        empty,
        empty
    )
)
assert(not pcall(Track.new, 0, math.huge, {}, empty, empty, empty))
print("VFX PASS independent viewers, grace, skipped frames, expiry, reduced budget and error cleanup")
