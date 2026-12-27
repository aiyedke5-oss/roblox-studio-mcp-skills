--!strict
-- Inject Profile and a single-key compare-and-transform adapter. Never trust client action identities.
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
    Lease: { owner: string, expires: number }?,
}
type Change = (Record) -> boolean
type Write = ((any) -> Record?) -> Record?
type Store = { update: Write, read: () -> Record? }
type Profiles = {
    acquire: (any, string, number, number) -> Record?,
    update: (any, string, number, number, number, Change, boolean) -> Record?,
    credit: (Record, string, number) -> boolean,
}
type Item = { name: string, tier: string, bonus: number, cost: number, icon: number }
type State = {
    coins: number,
    xp: number,
    level: number,
    wins: number,
    revision: number,
    dawn: boolean,
    dusk: boolean,
    pearls: number,
    day: number,
    temper: number,
    equipped: string,
    bonus: number,
    coral: boolean,
    night: boolean,
    warden: boolean,
}
export type Session = {
    apply: (number, string, string, number) -> string,
    reconcile: (number) -> string,
    snapshot: () -> State,
}
local catalog: { [string]: Item } = {
    Tide = { name = "Riptide", tier = "Common", bonus = 0, cost = 0, icon = 4 },
    Coral = { name = "Sunspine", tier = "Rare", bonus = 7, cost = 45, icon = 5 },
    Night = { name = "Starfall", tier = "Epic", bonus = 15, cost = 2, icon = 6 },
}
for _, item in catalog do
    table.freeze(item)
end
local Expedition = { catalog = table.freeze(catalog) }
function Expedition.memory(initial: Record?): Store
    local saved = initial
    return {
        read = function()
            return saved
        end,
        update = function(transform)
            local nextValue = transform(saved)
            if nextValue then
                saved = nextValue
            end
            return nextValue
        end,
    }
end
-- One writer per lease. Keep the pending revision on ambiguous transport failures.
function Expedition.open(profile: Profiles, store: Store, owner: string, now: number, ttl: number): Session?
    local value = store.update(function(old)
        return profile.acquire(old, owner, now, ttl)
    end)
    if not value then
        return nil
    end
    local current: Record = value
    local pending: Record? = nil
    local busy = false
    local function owned(p: Record, t: number): boolean
        local lease = p.Lease
        return lease ~= nil and lease.owner == owner and lease.expires > t
    end
    local function reconcile(t: number): string
        if busy then
            return "busy"
        end
        if not pending then
            return "clear"
        end
        busy = true
        local ok, p = pcall(store.read)
        busy = false
        if not ok or not p or not owned(p, t) then
            return "uncertain"
        end
        if p.Revision == current.Revision then
            -- Only an authoritative, uncached read may prove this.
            pending = nil
            return "unchanged"
        end
        if p.Revision ~= pending.Revision then
            return "conflict"
        end
        current = p
        pending = nil
        return "committed"
    end
    local function commit(t: number, change: Change): string
        if pending then
            return "uncertain"
        end
        if busy then
            return "busy"
        end
        if not owned(current, t) then
            return "expired"
        end
        busy = true
        local ok, p = pcall(store.update, function(old)
            local result = profile.update(old, owner, current.Revision, t, ttl, change, false)
            if result then
                pending = result
            end
            return result
        end)
        busy = false
        if not ok then
            return "uncertain"
        end
        pending = nil
        if not p then
            return "denied"
        end
        current = p
        return "committed"
    end
    -- These events must be derived by the server, including the calendar day and encounter ordinal.
    local function apply(t: number, op: string, id: string, ordinal: number): string
        if not (ordinal >= 0 and ordinal <= 2147483647 and ordinal % 1 == 0) then
            return "invalid"
        end
        return commit(t, function(p)
            local bag = p.Inventory
            if op == "Beacon" then
                if (id ~= "Dawn" and id ~= "Dusk") or bag[id] then
                    return false
                end
                bag[id] = 1
                p.Currency += 25
                p.Experience += 15
            elseif op == "Win" then
                if not bag.Dawn or not bag.Dusk or ordinal <= (bag.LastWin or 0) then
                    return false
                end
                bag.LastWin = ordinal
                p.Statistics.Wins += 1
                p.Experience += 70
                p.Currency += 55
                bag.Pearl = (bag.Pearl or 0) + 1
                if p.Statistics.Wins == 1 then
                    bag.Warden = 1
                end
            elseif op == "Daily" then
                if ordinal <= (bag.Day or 0) then
                    return false
                end
                bag.Day = ordinal
                p.Currency += 15
            elseif op == "Upgrade" then
                local level = bag.Temper or 0
                local cost = 30 * (level + 1)
                if level >= 3 or p.Currency < cost then
                    return false
                end
                p.Currency -= cost
                bag.Temper = level + 1
            elseif op == "Obtain" then
                if bag[id] then
                    return false
                end
                if id == "Coral" and p.Currency >= catalog.Coral.cost then
                    p.Currency -= catalog.Coral.cost
                elseif id == "Night" and (bag.Pearl or 0) >= catalog.Night.cost then
                    local left = bag.Pearl - catalog.Night.cost
                    bag.Pearl = if left > 0 then left else nil
                else
                    return false
                end
                bag[id] = 1
            elseif op == "Equip" then
                if id ~= "Tide" and not ((id == "Night" or id == "Coral") and bag[id]) then
                    return false
                end
                local slot = if id == "Night" then 3 elseif id == "Coral" then 2 else 1
                if (bag.Slot or 1) == slot then
                    return false
                end
                bag.Slot = slot
            else
                return false
            end
            p.Level = 1 + math.floor(p.Experience / 100)
            return p.Currency <= 1000000
        end)
    end
    local function snapshot()
        local p = current
        local bag = p.Inventory
        local equipped = if bag.Slot == 3 then "Night" elseif bag.Slot == 2 then "Coral" else "Tide"
        local temper = bag.Temper or 0
        return {
            coins = p.Currency,
            xp = p.Experience,
            level = p.Level,
            wins = p.Statistics.Wins,
            revision = p.Revision,
            dawn = bag.Dawn ~= nil,
            dusk = bag.Dusk ~= nil,
            pearls = bag.Pearl or 0,
            day = bag.Day or 0,
            temper = temper,
            equipped = equipped,
            bonus = catalog[equipped].bonus + 3 * temper,
            coral = bag.Coral ~= nil,
            night = bag.Night ~= nil,
            warden = bag.Warden ~= nil,
        }
    end
    return { snapshot = snapshot, apply = apply, reconcile = reconcile }
end
return table.freeze(Expedition)
