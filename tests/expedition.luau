--!strict
local E = require("../skills/roblox-datastore-profiles/assets/templates/Expedition")
local P = require("../skills/roblox-datastore-profiles/assets/templates/Profile")
local store = E.memory(nil)
local broken = false
local session = assert(E.open(P, {
    read = store.read,
    update = function(f)
        local v = store.update(f)
        if broken then
            error("lost reply")
        end
        return v
    end,
}, "A", 10, 100))
assert(not E.open(P, store, "B", 11, 100))
local function act(op: string, id: string, n: number?, expect: string?)
    assert(session.apply(15, op, id, n or 0) == (expect or "committed"))
end
act("Win", "", 1, "denied")
act("Daily", "", 50)
act("Daily", "", 49, "denied")
act("Equip", "Coral", 0, "denied")
act("Obtain", "Coral", 0, "denied")
act("Beacon", "Dawn")
act("Beacon", "Dawn", 0, "denied")
act("Beacon", "Dusk")
act("Obtain", "Coral")
act("Equip", "Coral")
act("Obtain", "Coral", 0, "denied")
assert(session.snapshot().coins == 20 and session.snapshot().bonus == 7)
broken = true
act("Win", "", 1, "uncertain")
act("Daily", "", 51, "uncertain")
broken = false
assert(session.reconcile(16) == "committed" and session.snapshot().wins == 1)
act("Win", "", 1, "denied")
act("Obtain", "Night", 0, "denied")
act("Win", "", 2)
act("Obtain", "Night")
act("Equip", "Night")
act("Upgrade", "")
act("Win", "", math.huge, "invalid")
local s = session.snapshot()
assert(s.coins == 100 and s.pearls == 0 and s.level == 2 and s.xp == 170 and s.bonus == 18 and s.warden)
local joined = assert(E.open(P, store, "B", 120, 100))
assert(session.apply(121, "Win", "", 3) == "expired")
assert(joined.snapshot().wins == 2 and joined.apply(121, "Daily", "", 50) == "denied")
assert(joined.apply(121, "Win", "", 2) == "denied")
assert(assert(E.open(P, E.memory(nil), "C", 12, 20)).snapshot().coins == 0)

-- Compare rejection, lost transport before commit and a committed reply lost in transit.
local isolated = E.memory(nil)
local mode = "normal"
local writer = assert(E.open(P, {
    read = function()
        if mode == "offline" then
            error("read unavailable")
        end
        return isolated.read()
    end,
    update = function(transform)
        if mode == "before" then
            error("transform never ran")
        end
        if mode == "uncommitted" then
            assert(transform(isolated.read()))
            error("proposal discarded")
        end
        if mode == "repeat" then
            assert(transform(isolated.read()))
        end
        return isolated.update(transform)
    end,
}, "owner", 1, 60))
mode = "before"
assert(writer.apply(2, "Daily", "", 10) == "uncertain")
assert(writer.reconcile(3) == "clear" and writer.snapshot().coins == 0)
mode = "uncommitted"
assert(writer.apply(4, "Daily", "", 10) == "uncertain")
mode = "offline"
assert(writer.reconcile(5) == "uncertain")
assert(writer.apply(5, "Beacon", "Dusk", 0) == "uncertain")
mode = "repeat"
assert(writer.reconcile(6) == "unchanged" and writer.snapshot().coins == 0)
assert(writer.apply(7, "Daily", "", 10) == "committed")
assert(writer.snapshot().coins == 15 and writer.snapshot().revision == 2)
local view = writer.snapshot()
view.coins = 900
assert(writer.snapshot().coins == 15)
mode = "normal"
assert(writer.apply(8, "Daily", "", 10) == "denied")
assert(writer.apply(8, "Daily", "", 10.1) == "invalid")
mode = "uncommitted"
assert(writer.apply(9, "Beacon", "Dawn", 0) == "uncertain")
-- Simulate an out-of-contract revision jump, then loss of the lease. Neither proves a grant.
for rev = 2, 3 do
    assert(isolated.update(function(old)
        return P.update(old, "owner", rev, 10, 60, function()
            return true
        end, false)
    end))
end
assert(writer.reconcile(11) == "conflict")
assert(writer.apply(12, "Beacon", "Dusk", 0) == "uncertain")
assert(writer.snapshot().revision == 2 and not writer.snapshot().dawn)
assert(E.open(P, isolated, "successor", 70, 60))
assert(writer.reconcile(70) == "uncertain")
assert(writer.snapshot().coins == 15)
print("Expedition progression, lease, reconciliation and isolation checks passed")
