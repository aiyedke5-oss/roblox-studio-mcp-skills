--!strict
local Profile = require("../skills/roblox-datastore-profiles/assets/templates/Profile")
local retry = require("../skills/roblox-datastore-profiles/assets/templates/Retry")
type Record = Profile.Record
local function clone(obj: any): any
    if type(obj) ~= "table" then
        return obj
    end
    local result: { [any]: any } = {}
    for k, v in obj do
        result[k] = clone(v)
    end
    return result
end

-- One key, no live API. Discard a first callback result to simulate a retry.
local saved: any = nil
local writes = 0
local function update(transform: (any) -> Record?, fault: string?): Record?
    if fault == "before" then
        error("load unavailable")
    end
    transform(clone(saved))
    local proposed = transform(clone(saved))
    if proposed then
        saved = clone(proposed)
        writes += 1
    end
    if fault == "after" then
        error("lost reply")
    end
    return proposed
end

local function openA(old: any)
    return Profile.acquire(old, "A", 100, 20)
end
local function keep(_: Record)
    return true
end
local function grant(p: Record)
    return Profile.credit(p, "evt-1", 40)
end
local function purchase(old: any)
    return Profile.update(old, "A", 1, 105, 20, grant, false)
end
local first = assert(update(openA, nil))
assert(first.Currency == 0 and first.Revision == 1)
assert(not update(function(old)
    return Profile.acquire(old, "B", 101, 20)
end, nil))
assert(not pcall(update, purchase, "after"))
assert(saved.Currency == 40 and saved.Revision == 2 and writes == 2)
local retryOpen = assert(Profile.acquire(saved, "A", 106, 1))
assert(retryOpen.Revision == 2 and retryOpen.Lease and retryOpen.Lease.expires == 125)
assert(retryOpen.Currency == 40 and retryOpen ~= saved)
assert(not Profile.acquire(saved, "B", 120, 20))
local renewed = assert(Profile.acquire(saved, "B", 125, 20))
assert(renewed.Currency == 40 and renewed.Receipts["evt-1"] == 40)
assert(not Profile.update(renewed, "A", 2, 126, 20, keep, true))
assert(not update(purchase, nil))
assert(not pcall(update, openA, "before") and saved.Currency == 40 and writes == 2)
assert(not Profile.update(saved, "A", 2, 108, 20, function(p)
    return Profile.credit(p, "evt-1", 999)
end, false))
local replay = assert(update(function(old)
    return Profile.update(old, "A", 2, 110, 20, grant, false)
end, nil))
assert(replay.Currency == 40 and replay.Revision == 3)
assert(not Profile.acquire(saved, "A", 130, 20))
assert(not Profile.update(saved, "A", 3, 130, 20, keep, false))
local takeover = assert(update(function(old)
    return Profile.acquire(old, "B", 130, 20)
end, nil))
assert(not Profile.update(saved, "A", takeover.Revision, 131, 20, keep, true))
local function close(old: any)
    return Profile.update(old, "B", takeover.Revision, 132, 20, keep, true)
end
assert(update(close, nil) and not update(close, nil))
assert(saved.Lease == nil and saved.Currency == 40)
print("DATA01 PASS load failure, lost reply, receipt replay, lock takeover, stale writer and double close")

local old: any = clone(first)
old.SchemaVersion = 1
old.Receipts = nil
old.Inventory.Key = 2
local migrated = assert(Profile.acquire(old, "B", 140, 30))
assert(old.SchemaVersion == 1 and old.Receipts == nil and migrated.SchemaVersion == 2)
assert(migrated.Inventory.Key == 2 and migrated.Receipts ~= nil)
migrated.Inventory.Key = 4
assert(old.Inventory.Key == 2)
old.SchemaVersion = 3
assert(not Profile.acquire(old, "B", 140, 30))
old.SchemaVersion = 1
old.Currency = -1
assert(not Profile.acquire(old, "B", 140, 30))
local now, tries = 0, 0
local clock = {
    now = function()
        return now
    end,
    sleep = function(dt: number)
        now += dt
    end,
    jitter = function()
        return 0.5
    end,
}
local function allowed()
    return true
end
local function fail()
    tries += 1
    return "retry" :: "retry"
end
assert(retry(clock, 10, allowed, fail) == "exhausted" and tries == 5 and now == 3.75)
assert(retry(clock, 10, function()
    return false
end, fail) == "exhausted" and tries == 5)
assert(retry(clock, now, allowed, fail) == "deadline" and tries == 5)
assert(retry(clock, now + 10, allowed, function()
    error("transport")
end) == "uncertain")
print("DATA02 PASS migration, malformed and future schema, backoff, budget and deadline")

for _, value in { 0, 41 } do
    local proposed = Profile.update(takeover, "B", takeover.Revision, 131, 20, function(p)
        if value == 0 then
            p.Receipts = {}
        else
            p.Receipts["evt-1"] = value
        end
        return true
    end, false)
    assert(not proposed, "stale save replaced committed receipt history")
    assert(takeover.Receipts["evt-1"] == 40)
end
assert(retry(clock, now + 1, function()
    now += 2
    return true
end, fail) == "deadline" and tries == 5, "attempt started after budget check expired")
print("DATA03 PASS preserved receipts and post-budget deadline")
