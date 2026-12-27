--!strict
local newGate = require("../skills/roblox-character-animation/assets/templates/CueGate")
local newBudget = require("../skills/roblox-vfx/assets/templates/BurstBudget")

-- Replay a late marker and delayed completion after switching actions.
local budget = newBudget(2, 12)
local cues: { string } = {}
local stops, releases = 0, 0
local function session()
    return newGate(function(value)
        table.insert(cues, value)
    end, function()
        stops += 1
    end, function()
        releases += 1
    end)
end
local old = session()
old.cancel()
old.cancel()
assert(not old.active() and stops == 1 and releases == 0)
local current = session()
old.marker("obsolete")
old.finish()
old.finish()
current.marker("spark")
current.marker("duplicate")
assert(current.active() and #cues == 1 and cues[1] == "spark" and releases == 1)
current.finish()
current.cancel()
assert(not current.active() and stops == 1 and releases == 2)
local expired = session()
expired.finish()
expired.marker("after-timeout")
assert(#cues == 1 and releases == 3)

-- Stopping may complete synchronously, and a callback may trigger another cue.
local gate: newGate.Gate
gate = newGate(function(value)
    table.insert(cues, value)
    gate.marker("recursive")
    gate.cancel()
end, function()
    gate.finish()
end, function()
    releases += 1
end)
gate.marker("impact")
assert(#cues == 2 and cues[2] == "impact" and releases == 4)

local function expectUsage(wantBursts: number, wantParticles: number)
    local bursts, particles = budget.usage()
    assert(bursts == wantBursts and particles == wantParticles)
end
for _, bad in { -1, 0, 0.5, math.huge, 0 / 0 } do
    assert(not pcall(newBudget, 1, bad))
    local count, free = budget.reserve(bad)
    assert(count == 0 and free == nil)
end
expectUsage(0, 0)
local a, freeA = budget.reserve(8)
local b, freeB = budget.reserve(8)
assert(a == 8 and b == 4 and freeA and freeB)
expectUsage(2, 12)
assert(budget.reserve(1) == 0)
freeA()
local c, freeC = budget.reserve(1)
assert(c == 1 and freeC)
freeA()
expectUsage(2, 5)
assert(budget.reserve(2) == 0, "overlapping burst cap")
freeC()
freeB()
expectUsage(0, 0)
for _ = 1, 1000 do
    local count, free = budget.reserve(15)
    assert(count == 12 and free and budget.reserve(1) == 0, "particle cap")
    free()
end
expectUsage(0, 0)

-- A reload can be interrupted while its muzzle flash is already visible.
-- Model each equip separately so a delayed unequip cannot clear the replacement.
local function reload()
    local clear: (() -> ())? = nil
    local action = newGate(function(value)
        if value == "closed" then
            local count, cleanup = budget.reserve(6)
            assert(count == 6 and cleanup)
            clear = cleanup
        end
    end, function() end, function() end)
    return action,
        function()
            action.cancel()
            local cleanup = clear
            clear = nil
            if cleanup then
                cleanup()
            end
        end
end
local interrupted, unequip = reload()
interrupted.marker("closed")
expectUsage(1, 6)
unequip()
expectUsage(0, 0)
local replacement, unequipAgain = reload()
replacement.marker("closed")
interrupted.finish()
unequip()
expectUsage(1, 6)
replacement.finish()
unequipAgain()
expectUsage(0, 0)
local skipped, interrupt = reload()
interrupt()
skipped.marker("closed")
skipped.finish()
expectUsage(0, 0)
print("Cue interruption, budget recovery and reload cancellation across equips PASS")
