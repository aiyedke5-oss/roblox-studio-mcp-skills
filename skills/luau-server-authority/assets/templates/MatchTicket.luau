--!strict
-- One MemoryStore hash-map key per player. Supply trusted, synchronous seconds in each transform.
local Ticket = {}
local MAX_TTL = 3888000 -- MemoryStoreHashMap expiration ceiling, in seconds.

export type Record = {
    nonce: string,
    origin: string,
    expiresAt: number,
    matchId: string?,
}
type Update = (string, (unknown) -> Record?, number) -> unknown
type Notify = (string, string, string) -> ()

local function id(value: any): boolean
    return type(value) == "string" and #value <= 64 and string.match(value, "^[%w_-]+$") ~= nil
end

local function timestamp(value: any): boolean
    return type(value) == "number" and value >= 0 and value <= 9007199254740991 and value % 1 == 0
end

local function valid(value: any): boolean
    return type(value) == "table"
        and getmetatable(value) == nil
        and id(value.nonce)
        and id(value.origin)
        and timestamp(value.expiresAt)
        and (value.matchId == nil or id(value.matchId))
end

function Ticket.open(old: any, nonce: string, origin: string, expiresAt: number, now: number): Record?
    if not (id(nonce) and id(origin) and timestamp(expiresAt) and timestamp(now)) then
        return nil
    end
    if expiresAt <= now or expiresAt - now > MAX_TTL then
        return nil
    end
    if old ~= nil and (not valid(old) or old.expiresAt > now or old.nonce == nonce) then
        return nil
    end
    return { nonce = nonce, origin = origin, expiresAt = expiresAt, matchId = nil }
end

-- An unconditional RemoveAsync could erase a newer join or a confirmed assignment.
function Ticket.withdraw(value: unknown, nonce: string, now: number): Record?
    if not valid(value) then
        return nil
    end
    local old = value :: Record
    if old.nonce ~= nonce or old.matchId ~= nil or not timestamp(now) or old.expiresAt <= now then
        return nil
    end
    return { nonce = nonce, origin = old.origin, expiresAt = now, matchId = nil }
end

local function assign(value: unknown, nonce: string, matchId: string, now: number, ttl: number): Record?
    if not valid(value) or not timestamp(now) then
        return nil
    end
    local old = value :: Record
    if
        old.nonce ~= nonce
        or old.expiresAt <= now
        or old.expiresAt - now > ttl
        or (old.matchId and old.matchId ~= matchId)
    then
        return nil
    end
    -- Repeating the same assignment preserves its absolute deadline.
    return { nonce = nonce, origin = old.origin, expiresAt = old.expiresAt, matchId = matchId }
end

function Ticket.claim(
    update: Update,
    notify: Notify,
    clock: () -> number,
    key: string,
    nonce: string,
    matchId: string,
    ttl: number
): string
    if not (id(key) and id(nonce) and id(matchId) and timestamp(ttl) and ttl >= 1 and ttl <= MAX_TTL) then
        return "invalid"
    end
    local ok, result = pcall(update, key, function(old: unknown): Record?
        return assign(old, nonce, matchId, clock(), ttl)
    end, ttl)
    if not ok then
        return "uncertain"
    end
    if result == nil then
        return "rejected"
    end
    local committed = result :: Record
    if not valid(committed) or committed.nonce ~= nonce or committed.matchId ~= matchId then
        return "uncertain"
    end
    if not (clock() < committed.expiresAt) then
        return "expired"
    end
    -- Publish only after the update. Delivery still requires the origin to check its ticket.
    local sent = pcall(notify, committed.origin, key, nonce)
    return if sent then "assigned" else "poll"
end

return Ticket
