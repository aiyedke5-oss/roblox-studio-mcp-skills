--!strict
-- Pure server-side UpdateAsync transforms. No services, retries or side effects.
local Profile = {}
type Lease = { owner: string, expires: number }
export type Record = {
    SchemaVersion: number,
    Currency: number,
    Inventory: { [string]: number },
    Experience: number,
    Level: number,
    Settings: { Music: boolean },
    Statistics: { Wins: number },
    Receipts: { [string]: number },
    Revision: number,
    Lease: Lease?,
}

local function integer(value: any, minimum: number): boolean
    return type(value) == "number" and value >= minimum and value <= 9007199254740991 and value % 1 == 0
end

local function identifier(value: any): boolean
    return type(value) == "string" and #value > 0 and #value <= 128 and utf8.len(value) ~= nil
end

local function validMap(map: any): boolean
    if type(map) ~= "table" then
        return false
    end
    for k, v in map do
        if not identifier(k) or not integer(v, 1) then
            return false
        end
    end
    return true
end

local function validLease(value: any): boolean
    return value == nil or (type(value) == "table" and identifier(value.owner) and integer(value.expires, 1))
end

local function valid(p: any): boolean
    return type(p) == "table"
        and p.SchemaVersion == 2
        and integer(p.Currency, 0)
        and integer(p.Experience, 0)
        and integer(p.Level, 1)
        and integer(p.Revision, 0)
        and type(p.Settings) == "table"
        and type(p.Settings.Music) == "boolean"
        and type(p.Statistics) == "table"
        and integer(p.Statistics.Wins, 0)
        and validMap(p.Inventory)
        and validMap(p.Receipts)
        and validLease(p.Lease)
end

local function copy(value: any): any
    if type(value) ~= "table" then
        return value
    end
    local out: { [any]: any } = {}
    for k, v in value do
        out[k] = copy(v)
    end
    return out
end

local function fresh(): Record
    return {
        SchemaVersion = 2,
        Currency = 0,
        Inventory = {},
        Experience = 0,
        Level = 1,
        Settings = { Music = true },
        Statistics = { Wins = 0 },
        Receipts = {},
        Revision = 0,
        Lease = nil,
    }
end

local function migrate(value: any): Record?
    if value == nil then
        return fresh()
    end
    if type(value) ~= "table" then
        return nil
    end
    local p = copy(value)
    -- The only supported v1 shape has all other v2 fields and no Receipts yet.
    if p.SchemaVersion == 1 and p.Receipts == nil then
        p.Receipts = {}
        p.SchemaVersion = 2
    end
    if not valid(p) then
        return nil
    end
    return p
end

local function leaseFor(owner: string, now: number, ttl: number): Lease
    assert(identifier(owner) and integer(now, 0) and integer(ttl, 1) and integer(now + ttl, 1))
    return { owner = owner, expires = now + ttl }
end

function Profile.acquire(value: any, owner: string, now: number, ttl: number): Record?
    local p = migrate(value)
    if not p then
        return nil
    end
    local lease = p.Lease
    if lease then
        if lease.owner == owner then
            -- Reconcile an ambiguous acquire without renewing or invalidating a newer revision.
            return if lease.expires > now then p else nil
        end
        if lease.expires > now then
            return nil
        end
    end
    p.Lease = leaseFor(owner, now, ttl)
    p.Revision += 1
    if not valid(p) then
        return nil
    end
    return p
end

function Profile.update(
    value: any,
    owner: string,
    revision: number,
    now: number,
    ttl: number,
    change: (Record) -> boolean,
    closing: boolean
): Record?
    if not valid(value) then
        return nil
    end
    local p: Record = copy(value)
    local lease = p.Lease
    if not lease or lease.owner ~= owner or lease.expires <= now or p.Revision ~= revision then
        return nil
    end
    local renewed = leaseFor(owner, now, ttl)
    if change(p) ~= true then
        return nil
    end
    p.Revision = revision + 1
    p.Lease = if closing then nil else renewed
    if not valid(p) then
        return nil
    end
    -- Reject a stale snapshot that drops an earlier credit or changes its meaning.
    for id, amount in value.Receipts do
        if p.Receipts[id] ~= amount then
            return nil
        end
    end
    return p
end

-- Trusted operation identity and amount, for a single currency example.
function Profile.credit(p: Record, id: string, amount: number): boolean
    if not identifier(id) or not integer(amount, 1) then
        return false
    end
    local prior = p.Receipts[id]
    if prior ~= nil then
        return prior == amount
    end
    if not integer(p.Currency + amount, 0) then
        return false
    end
    p.Currency += amount
    p.Receipts[id] = amount
    return true
end

return Profile
