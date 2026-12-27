--!strict
-- Server only. All times come from ONE monotonic server clock. No client-supplied targets.
export type Move = {
    read wind: number,
    read active: number,
    read recovery: number,
    read reach: number,
    read damage: number,
    read cooldown: number,
}
export type Ticket = {
    name: string,
    serial: number,
    start: number,
    opens: number,
    closes: number,
    ends: number,
    move: Move,
    seen: { [string]: boolean },
}
export type Fighter = {
    life: number,
    last: number,
    clock: number,
    ready: { [string]: number },
    alive: boolean,
    armed: boolean,
    current: Ticket?,
    stunned: number,
    combo: number,
    chainUntil: number,
}
export type Contact = { id: string, distance: number, visible: boolean, allied: boolean, shield: boolean }
local moves: { [string]: Move } = {}
local function define(
    name: string,
    wind: number,
    active: number,
    recovery: number,
    reach: number,
    damage: number,
    cooldown: number
)
    moves[name] = table.freeze({
        wind = wind,
        active = active,
        recovery = recovery,
        reach = reach,
        damage = damage,
        cooldown = cooldown,
    })
end
define("Slash", 0.14, 0.18, 0.15, 14, 18, 0.44)
define("Wave", 0.32, 0.84, 0.14, 52, 31, 2.8)
define("Dash", 0.07, 0.24, 0.19, 17, 15, 2.1)
define("Guard", 0, 0.87, 0.12, 0, 0, 1.55)
define("Nova", 0.95, 0.26, 0.75, 17, 23, 3.3)
local Encounter = { moves = table.freeze(moves) }

function Encounter.new(life: number): Fighter
    return {
        life = life,
        last = 0,
        clock = 0,
        ready = {},
        alive = true,
        armed = true,
        stunned = 0,
        combo = 0,
        chainUntil = 0,
    }
end
local function advance(f: Fighter, t: number): boolean
    if not (t >= f.clock and t < math.huge) then
        return false
    end
    f.clock = t
    return true
end
function Encounter.cancel(f: Fighter, reason: string, t: number, duration: number?)
    if not advance(f, t) then
        return
    end
    f.current = nil
    f.combo = 0
    if reason == "death" then
        f.alive = false
    elseif reason == "unequip" then
        f.armed = false
    elseif reason == "stun" then
        f.stunned = math.max(f.stunned, t + math.clamp(duration or 0.75, 0, 5))
    end
end
function Encounter.start(f: Fighter, life: number, serial: number, name: string, t: number): (Ticket?, string)
    local move = moves[name]
    if
        life ~= f.life
        or not move
        or not advance(f, t)
        or not (serial > f.last and serial <= 2147483647 and serial % 1 == 0)
    then
        return nil, "invalid"
    end
    f.last = serial -- a busy input must not become an accepted delayed replay
    local old = f.current
    if not f.armed or not f.alive or t < f.stunned or (old and t < old.ends) or t < (f.ready[name] or 0) then
        return nil, "busy"
    end
    local opens = t + move.wind
    local ticket: Ticket = {
        serial = serial,
        name = name,
        start = t,
        opens = opens,
        closes = opens + move.active,
        ends = opens + move.active + move.recovery,
        move = move,
        seen = {},
    }
    f.ready[name] = t + move.cooldown
    f.combo = if name == "Slash" then (if t < f.chainUntil then f.combo % 3 + 1 else 1) else 0
    f.chainUntil = t + 1.1
    f.current = ticket
    return ticket, "accepted"
end
function Encounter.phase(f: Fighter, t: number): string
    if not f.alive then
        return "dead"
    end
    if t < f.stunned then
        return "stunned"
    end
    local a = f.current
    if not a or t >= a.ends then
        return "idle"
    end
    if t < a.opens then
        return "wind"
    end
    return if t < a.closes then "active" else "recovery"
end
-- Non-yielding. Caller samples the registered hurt volume and cover again at resolution.
function Encounter.resolve(f: Fighter, a: Ticket, target: Fighter, c: Contact, t: number): (number, string)
    if
        f == target
        or f.current ~= a
        or not advance(f, t)
        or not advance(target, t)
        or Encounter.phase(f, t) ~= "active"
        or not f.armed
        or not target.alive
        or a.move.damage == 0
    then
        return 0, "inactive"
    end
    if
        c.allied
        or c.shield
        or not c.visible
        or c.id == ""
        or not (c.distance >= 0 and c.distance <= a.move.reach)
    then
        return 0, "ineligible"
    end
    if a.seen[c.id] then
        return 0, "duplicate"
    end
    a.seen[c.id] = true
    local defense = target.current
    if defense and Encounter.phase(target, t) == "active" then
        if defense.name == "Dash" then
            return 0, "dodged"
        end
        if defense.name == "Guard" then
            if t < defense.opens + 0.23 then
                Encounter.cancel(f, "stun", t, 1.25)
                return 0, "parried"
            end
            return 0, "blocked"
        end
    end
    return a.move.damage + (if f.combo == 3 then 12 else 0), "hit"
end
return table.freeze(Encounter)
