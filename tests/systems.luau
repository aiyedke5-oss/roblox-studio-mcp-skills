--!strict
local Ticket = require("../skills/luau-server-authority/assets/templates/MatchTicket")
local controls = require("../skills/luau-server-authority/assets/templates/VehicleInput")
type Record = Ticket.Record
local now = 100
local function clock()
    return now
end

local first = assert(Ticket.open(nil, "join1", "lobbyA", 130, now))
local stored: Record? = first
local published, updates = 0, 0
local fault = ""
local function update(key: string, transform: (unknown) -> Record?, ttl: number): unknown
    assert(key == "p42" and ttl == 60)
    updates += 1
    local before = published
    local speculative = transform(stored)
    assert(published == before, "notified before commit")
    if fault == "rival" then
        assert(speculative and stored and not stored.matchId)
        stored = { nonce = "join1", origin = "lobbyA", expiresAt = 130, matchId = "other" }
    end
    local result = transform(stored)
    if result then
        stored = result
    end
    if fault == "lost" then
        error("write committed, reply lost")
    elseif fault == "delay" then
        now += 30
    end
    return result
end
local function notify(origin: string, key: string, nonce: string)
    assert(
        stored and stored.matchId == "race" and key == "p42" and origin == "lobbyA" and nonce == stored.nonce
    )
    if fault == "offline" then
        error("topic unavailable")
    end
    published += 1
end
local function claim(nonce: string, matchId: string, failure: string)
    fault = failure
    return Ticket.claim(update, notify, clock, "p42", nonce, matchId, 60)
end

assert(claim("", "race", "") == "invalid" and updates == 0)
assert(not Ticket.open(nil, "bad", "lobbyA", now + 3888001, now))
assert(not Ticket.open(nil, "bad", "lobbyA", now, now))
assert(Ticket.claim(update, notify, clock, "p42", "join1", "race", math.huge) == "invalid" and updates == 0)
assert(claim("join1", "race", "rival") == "rejected" and published == 0)
assert(stored and stored.matchId == "other" and not first.matchId)
assert(not Ticket.open(stored, "join2", "lobbyA", 160, now))
assert(not Ticket.withdraw(stored, "join1", now))
now = 130
stored = assert(Ticket.open(stored, "join2", "lobbyA", 160, now))
assert(not Ticket.withdraw(stored, "join1", now))
stored = assert(Ticket.withdraw(stored, "join2", now))
assert(not Ticket.open(stored, "join2", "lobbyA", 160, now))
assert(claim("join2", "race", "") == "rejected")
stored = assert(Ticket.open(stored, "join3", "lobbyA", 160, now))
assert(claim("join2", "race", "") == "rejected")
assert(claim("join3", "race", "lost") == "uncertain" and published == 0)
assert(stored and stored.matchId == "race")
assert(claim("join3", "other", "") == "rejected")
assert(claim("join3", "race", "offline") == "poll" and published == 0)
now += 1
assert(claim("join3", "race", "") == "assigned" and published == 1)
assert(stored and stored.expiresAt == 160)
assert(claim("join3", "race", "delay") == "expired" and published == 1)
assert(claim("join3", "race", "") == "rejected" and published == 1)
assert(not Ticket.open({}, "join4", "lobbyA", 190, now))
print("MATCH01 PASS contention, cancellation, late queue deliveries, lost replies, polling and expiry")

local car = controls(2, 60, 32, 0.5)
local function expect(t: number, omega: number, angle: number)
    local motor, servo = car.sample(t)
    assert(motor == omega and servo == angle)
end
expect(1, 0, 0)
assert(car.submit(1, 1, 1, -0.5))
expect(1.1, 30, -16)
for _, malformed in { 0 / 0, math.huge, -math.huge, -1.1, 1.1, "0", false, {} } :: { any } do
    assert(not car.submit(1.3, 2, malformed, 0))
    assert(not car.submit(1.3, 2, 0, malformed))
end
assert(not car.submit(1.4, 1, 0, 0))
assert(not car.submit(0.9, 2, 0, 0))
expect(1.49, 30, -16)
expect(1.5, 0, 0)
assert(car.submit(2, 3, -1, 1))
expect(2, -30, 32)
car.close()
expect(2, 0, 0)
assert(not car.submit(2.1, 4, 1, 0))
assert(not pcall(controls, 0, 60, 32, 0.5))
print("CAR01 PASS wheel units, malformed and reordered input, timeout, dismount and bad radius")
