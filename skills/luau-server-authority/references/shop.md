# One-time unlock with soft currency

This server Script lets each player buy an item once per session. A client can request a quote and then send an item ID. Both paths recompute eligibility. The quote reserves nothing. A shared bucket allows a burst of two requests so a quote can immediately precede a purchase.

Create a `RemoteEvent` named `BuyUnlock` and a `RemoteFunction` named `QuoteUnlock` in `ReplicatedStorage`. Place the Script in `ServerScriptService`. The example uses a private table of plain records, one writer, and a shop available anywhere. The starting balance and request budget are test values. Use disposable sessions only.

```luau
--!strict
local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local buy = storage:WaitForChild("BuyUnlock", 5)
local quote = storage:WaitForChild("QuoteUnlock", 5)
assert(buy and buy:IsA("RemoteEvent"))
assert(quote and quote:IsA("RemoteFunction"))

type Session = {coins: number, owned: {[string]: boolean}, tokens: number, updated: number}
local prices: {[string]: number} = table.freeze({ Lantern = 30, Glider = 120 })
local profiles: {[Player]: Session} = {}
local burst, perSecond = 2, 4

local function join(player: Player)
    if player.Parent == Players and not profiles[player] then
        profiles[player] = {
            coins = 100, owned = {},
            tokens = burst, updated = os.clock(),
        }
    end
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(player)
    profiles[player] = nil
end)
for _, player in Players:GetPlayers() do
    join(player)
end

local function check(player: Player, itemId: unknown, count: number): (Session?, number?)
    local profile = profiles[player]
    if not profile then
        return nil
    end

    local now = os.clock()
    local refill = (now - profile.updated) * perSecond
    profile.updated = now
    profile.tokens = math.min(burst, profile.tokens + refill)
    if profile.tokens < 1 then
        return nil
    end
    profile.tokens -= 1

    if count ~= 1 or type(itemId) ~= "string" or #itemId > 32 then
        return nil
    end
    local price = prices[itemId]
    if not price or profile.owned[itemId] then
        return nil
    end
    local coins = profile.coins
    if type(coins) ~= "number" or not math.isfinite(coins)
        or coins % 1 ~= 0 or coins < price or coins > 1000000 then
        return nil
    end
    return profile, price
end

quote.OnServerInvoke = function(player: Player, ...: unknown)
    local itemId = ...
    local profile, price = check(player, itemId, select("#", ...))
    if not profile or not price then
        return false, 0
    end
    return true, price
end

buy.OnServerEvent:Connect(function(player: Player, ...: unknown)
    local itemId = ...
    local profile, price = check(player, itemId, select("#", ...))
    if not profile or not price or type(itemId) ~= "string" then
        return
    end
    -- No yields or external callbacks between validation and commit.
    profile.coins -= price
    profile.owned[itemId] = true
end)
```

## Checks in a test place

Inspect server state with a debugger or temporary server-only assertions. Run the rows in order. Allow at least half a second between independent checks, including each invalid input, to refill both tokens.

| Request sequence | Expected result |
| --- | --- |
| Buy `Glider`, an unknown ID, or a table | Each leaves 100 coins and an empty inventory. |
| Send three `Lantern` quotes within 250 ms on the server | Two return `true, 30`, then one returns `false, 0`. |
| Quote `Lantern` and immediately buy it, then replay the buy after refill | Balance ends at 70 with one unlock. |
| Another player quotes `Lantern` | The second player sees their own eligibility. |

For a real economy, replace the entire demo profile lifecycle with the project's validated session and persistence layer. Rejoining resets this example. Never grant starter currency as a fallback for failed loads. For repeatable purchases, design a separate replay policy.
