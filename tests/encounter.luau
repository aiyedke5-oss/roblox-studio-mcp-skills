--!strict
local E = require("../skills/roblox-combat-hitbox/assets/templates/Encounter")
local a, b = E.new(4), E.new(2)
local c = { id = "one", distance = 14, visible = true, allied = false, shield = false }
local function contact(ticket: E.Ticket, t: number, expected: string, n: number)
    local damage, decision = E.resolve(a, ticket, b, c, t)
    assert(decision == expected and damage == n, decision)
end
assert(not E.start(a, 3, 5, "Slash", 0))
assert(not E.start(a, 4, 0 / 0, "Slash", 0))
local x = assert(E.start(a, 4, 1, "Slash", 1))
assert(not E.start(a, 4, 2, "Wave", 1.01))
contact(x, 1.02, "inactive", 0)
c.distance = 14.1
contact(x, 1.2, "ineligible", 0)
c.distance = 0 / 0
contact(x, 1.2, "ineligible", 0)
c.distance = 14
for _, key in { "visible", "shield", "allied" } do
    local check = c :: any
    check[key] = not check[key]
    contact(x, 1.2, "ineligible", 0)
    check[key] = not check[key]
end
contact(x, 1.2, "hit", 18)
contact(x, 1.2, "duplicate", 0)
contact(x, x.closes, "inactive", 0)
assert(not E.start(a, 4, 2, "Slash", 1.51))
local y = assert(E.start(a, 4, 3, "Slash", 1.51))
contact(x, 1.68, "inactive", 0)
contact(y, 1.68, "hit", 18)
local z = assert(E.start(a, 4, 4, "Slash", 2.04))
contact(z, 2.21, "hit", 30)
local wave = assert(E.start(a, 4, 5, "Wave", 3))
assert(E.start(b, 2, 1, "Guard", 3.35))
contact(wave, 3.35, "parried", 0)
assert(E.phase(a, 4) == "stunned" and not E.start(a, 4, 6, "Wave", 4.7))
local shot = assert(E.start(a, 4, 7, "Wave", 6))
assert(E.start(b, 2, 2, "Guard", 6))
contact(shot, 6.5, "blocked", 0)
contact(shot, 6.9, "duplicate", 0)
local dash = assert(E.start(a, 4, 8, "Dash", 8))
assert(E.start(b, 2, 3, "Dash", 8))
contact(dash, 8.2, "dodged", 0)
local cut = assert(E.start(a, 4, 9, "Slash", 9))
E.cancel(a, "unequip", 9.1)
contact(cut, 9.2, "inactive", 0)
assert(not E.start(a, 4, 10, "Slash", 10))
a = E.new(5)
assert(not E.start(a, 4, 11, "Slash", 12))
local nextCut = assert(E.start(a, 5, 12, "Slash", 12))
E.cancel(b, "death", 12.1)
contact(nextCut, 12.2, "inactive", 0)

-- Compare to the absolute endpoint. Subtracting a large clock can turn an exact block into a parry.
for _, start in { 1, 10, 10000 } do
    for _, offset in { 0.22999, 0.23, 0.23001 } do
        local striker, defender = E.new(1), E.new(1)
        local ticket = assert(E.start(striker, 1, 1, "Slash", start))
        local guard = assert(E.start(defender, 1, 1, "Guard", start))
        local time = guard.opens + offset
        local damage, result = E.resolve(striker, ticket, defender, c, time)
        assert(damage == 0)
        local parry = offset < 0.23
        assert(
            result == (if parry then "parried" else "blocked"),
            `Guard at {start} + {offset} gave {result}`
        )
        assert(E.phase(striker, time) == (if parry then "stunned" else "active"))
    end
end

-- Nova spends a separate contact per target and only inside its half-open active window.
a, b = E.new(6), E.new(7)
local nova = assert(E.start(a, 6, 1, "Nova", 13))
assert(E.phase(a, nova.opens - 0.001) == "wind")
contact(nova, nova.opens - 0.001, "inactive", 0)
contact(nova, nova.opens, "hit", 23)
contact(nova, nova.opens, "duplicate", 0)
b = E.new(8)
c.id = "two"
contact(nova, nova.opens - 0.001, "inactive", 0)
contact(nova, nova.closes - 0.001, "hit", 23)
contact(nova, nova.closes, "inactive", 0)
assert(E.phase(a, nova.closes) == "recovery" and E.phase(a, nova.ends) == "idle")
assert(not E.start(a, 6, 2, "Nova", nova.ends))
assert(E.start(a, 6, 3, "Nova", nova.start + nova.move.cooldown))
print("Encounter windows, defenses, sequence, cancellation and contact checks passed")
