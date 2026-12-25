--!strict
-- Private single-writer session economy. All progress is deliberately ephemeral.
local players = game:GetService("Players")
local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Sunfin", 10)
assert(remotes)
local channel = remotes:WaitForChild("Request", 5)
assert(channel and channel:IsA("RemoteEvent"))
local limit = require(script.Parent.RateLimiter)
local prices = table.freeze({ Board = 250, Duck = 175, Mask = 125 })
type Profile =
    { coins: number, bag: { [string]: boolean }, pin: string, budget: { take: (number) -> boolean } }
local profiles: { [Player]: Profile } = {}
local function join(p: Player)
    if p.Parent == players and not profiles[p] then
        profiles[p] = { coins = 350, bag = {}, pin = "", budget = limit(5, 3, os.clock()) }
    end
end
players.PlayerAdded:Connect(join)
players.PlayerRemoving:Connect(function(p)
    profiles[p] = nil
end)
for _, p in players:GetPlayers() do
    join(p)
end
channel.OnServerEvent:Connect(function(p: Player, ...: unknown)
    local profile = profiles[p]
    if not profile or not profile.budget.take(os.clock()) then
        return
    end
    local serial, op, key = ...
    if type(serial) ~= "number" or not (serial >= 1 and serial < 2147483648 and serial % 1 == 0) then
        return
    end
    local function reply(code: string)
        channel:FireClient(p, serial, code, profile.coins, profile.bag, profile.pin, prices)
    end
    if select("#", ...) ~= 3 or type(key) ~= "string" or #key > 16 then
        reply("invalid")
        return
    end
    if op == "read" and key == "" then
        reply("ready")
        return
    end
    local price = prices[key]
    if not price then
        reply("invalid")
        return
    end
    if op == "buy" then
        if profile.bag[key] then
            reply("owned")
            return
        end
        if profile.coins < price then
            reply("funds")
            return
        end
        profile.coins -= price
        profile.bag[key] = true
        reply("bought")
    elseif op == "pin" and profile.bag[key] then
        profile.pin = key
        reply("pinned")
    else
        reply("invalid")
    end
end)
