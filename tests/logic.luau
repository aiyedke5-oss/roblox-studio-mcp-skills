--!strict
local decode = require("../skills/luau-server-authority/assets/templates/RemoteValidator")
local price = require("../skills/luau-server-authority/assets/templates/PurchaseValidator")
local build = require("../skills/luau-server-authority/assets/templates/InventoryService")
local limiter = require("../skills/luau-server-authority/assets/templates/RateLimiter")
local report = require("../skills/luau-server-authority/assets/templates/Rejections")
local pickup = require("../skills/mcp-playtest-debugger/assets/templates/PickupCheck")

pickup(4, 7, 7, 3)
assert(not pcall(pickup, 4, 7, 10, 3))
assert(not pcall(pickup, 4, 4, 4, 3))
print("QA01 PASS pickup, missed and duplicate credit")

local shop = build(decode, price, { Lantern = 30, Glider = 120, Invalid = -1 })
local function fresh()
    return {
        active = true,
        coins = 100,
        owned = {} :: { [string]: boolean },
        lastSequence = 0,
        lastItem = nil :: string?,
        lastRound = 0,
    }
end
local state = fresh()
local request = { itemId = "Lantern", sequence = 1 }
local invalid: { any } = {
    false,
    0,
    "Lantern",
    {},
    { itemId = "Glider", sequence = 1 },
    { itemId = "Unknown", sequence = 1 },
    { itemId = "Lantern", sequence = 1, price = -1 },
    { itemId = "Lantern", sequence = 1, userId = 2 },
    { itemId = "Lantern", sequence = 1, receipt = "fake" },
    { itemId = "Invalid", sequence = 1 },
    { itemId = string.rep("a", 33), sequence = 1 },
    { itemId = {}, sequence = 1 },
}
for _, n in { -1, 0, 2, 1.5, 0 / 0, math.huge, -math.huge } do
    table.insert(invalid, { itemId = "Lantern", sequence = n })
end
for _, raw in invalid do
    assert(not shop.buy(state, limiter(1, 1, 0), 0, raw))
    assert(state.coins == 100 and next(state.owned) == nil and state.lastSequence == 0)
end
local budget = limiter(2, 4, 0)
local other = fresh()
for i = 1, 100 do
    local ok, reason = shop.buy(state, budget, 0, false)
    assert(not ok and reason == (if i <= 2 then "shape" else "rate"))
end
assert(not shop.buy(state, budget, 0, request))
assert(shop.buy(other, limiter(1, 1, 0), 0, request))
assert(other.coins == 70 and state.coins == 100)
assert(shop.buy(state, budget, 0.25, request))
local ok, reason = shop.buy(state, budget, 0.50, request)
assert(ok and reason == "replay" and state.coins == 70 and state.owned.Lantern)
assert(not shop.buy(state, budget, 1, { itemId = "Glider", sequence = 1 }))
assert(not shop.buy(state, budget, 1, { itemId = "Lantern", sequence = 2 }))
assert(not shop.settleRound(state, 1, false, 15))
assert(shop.settleRound(state, 1, true, 15))
assert(not shop.settleRound(state, 1, true, 15) and state.coins == 85)
state.active = false
assert(not shop.buy(state, budget, 2, request))
assert(budget.commitCooldown(2, 1) and not budget.commitCooldown(2.5, 1) and budget.commitCooldown(3, 1))
local log = report("rate", 5)
assert(log(0) == "rate" and log(1) == nil)
local code, count = log(5)
assert(code == "rate" and count == 2)
print(
    "AUTH01 PASS",
    #invalid,
    "invalid purchases, 100 burst attempts, separate budgets, cooldown, replay, award and logs"
)

local conflict = fresh()
conflict.lastSequence, conflict.lastItem = 1, "Lantern"
local accepted, status = shop.buy(conflict, limiter(1, 1, 0), 0, request)
assert(not accepted and status == "conflict", "orphaned sequence acknowledged a missing grant")
assert(conflict.coins == 100 and not conflict.owned.Lantern)
assert(not shop.settleRound(conflict, 2 ^ 53, true, 10))
assert(conflict.coins == 100 and conflict.lastRound == 0)
print("AUTH02 PASS missing unlock on replay and inexact round identifier")
