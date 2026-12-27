-- Disposable Studio fixture. Only a launch with this fixture's test argument owns EndTest.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsServer() and game.PlaceId == 0 and game.GameId == 0)
local players = game:GetService("Players")
local studio = game:GetService("StudioTestService")
local ok, args = pcall(function()
    return studio:GetTestArgs()
end)
local owned = ok and args == "stock-race-v1"
local status = { connected = 0, server = {}, clients = {}, phase = "boot" }
local done = false
local function finish(result)
    if done then
        return
    end
    done = true
    status.status = result
    local payload = game:GetService("HttpService"):JSONEncode({
        schema = 1,
        id = "stock-race",
        environment = { side = "Server", mode = "multiplayer", studio = version() },
        multiplayer = status,
    })
    print("StockTrial", payload)
    if owned then
        studio:EndTest(payload)
    end
end
task.delay(55, finish, "NOT RUN")

local function start()
    assert(not game.ReplicatedStorage:FindFirstChild("StockTrial"))
    local budget = require(script.RateLimiter)
    local catalog = { Lens = 30 }
    local shop = require(script.InventoryService)(
        require(script.RemoteValidator),
        require(script.PurchaseValidator),
        catalog
    )
    local wire = Instance.new("RemoteEvent")
    wire.Name = "StockTrial"
    local floor = Instance.new("SpawnLocation")
    floor.Anchored = true
    floor.Size = Vector3.new(50, 1, 50)
    floor.Parent = workspace
    local accounts, buyers, grants = {}, 0, 0
    status.phase = "ready"
    local function serve(player, kind, data)
        if done then
            return
        end
        local account = accounts[player]
        if kind == "ready" then
            assert(not account and status.phase == "ready")
            status.connected += 1
            local alias = if status.connected == 1 then "A" else "B"
            local startCoins = 100 * status.connected
            status.server[alias] = { start = startCoins, decisions = {} }
            accounts[player] = {
                alias = alias,
                budget = budget(3, 1, os.clock()),
                session = { active = true, coins = startCoins, owned = {}, lastSequence = 0, lastRound = 0 },
            }
            if status.connected == 2 then
                assert(#players:GetPlayers() == 2)
                status.phase = "buy"
                for target, buyer in accounts do
                    wire:FireClient(target, "open", buyer.alias)
                end
            end
        elseif kind == "buy" then
            assert(status.phase == "buy")
            local record = status.server[account.alias]
            local session = account.session
            local _, decision = shop.buy(session, account.budget, os.clock(), data)
            if decision == "granted" then
                -- Sell the only copy with no yield between validation and removing stock.
                grants += 1
                catalog.Lens = nil
            end
            local log = record.decisions
            table.insert(log, decision)
            if #log == 1 then
                assert(decision == "shape" and session.coins == record.start and not session.owned.Lens)
            elseif #log == 3 then
                buyers += 1
                record.coins = session.coins
                record.owned = session.owned.Lens == true
                assert(record.coins == record.start - (if record.owned then 30 else 0))
                assert(log[2] == (if record.owned then "granted" else "denied"))
                assert(log[3] == (if record.owned then "replay" else "denied"))
                if buyers == 2 then
                    assert(grants == 1)
                    status.phase = "compare"
                    for target, buyer in accounts do
                        local value = status.server[buyer.alias]
                        wire:FireClient(target, "balance", buyer.alias, 2, value.coins, value.owned)
                    end
                    -- A stale job finishes after the new result. This is application order.
                    task.delay(0.2, function()
                        if done then
                            return
                        end
                        for target, buyer in accounts do
                            wire:FireClient(target, "balance", buyer.alias, 1, 0, false)
                            wire:FireClient(target, "report", buyer.alias)
                        end
                    end)
                end
            else
                assert(#log == 2)
            end
        elseif kind == "observed" then
            local id = account.alias
            assert(status.phase == "compare" and not status.clients[id])
            local record = status.server[id]
            local observation = {}
            for _, key in { "coins", "owned", "revision", "receipts", "foreign", "late" } do
                local v = data[key]
                if key == "owned" then
                    assert(type(v) == "boolean")
                else
                    assert(type(v) == "number" and v >= 0 and v <= 200 and v % 1 == 0)
                end
                observation[key] = v
            end
            status.clients[id] = observation
            assert(observation.coins == record.coins and observation.owned == record.owned)
            assert(observation.revision == 2 and observation.receipts == 2)
            assert(observation.foreign == 0 and observation.late == 1)
            if status.clients.A and status.clients.B then
                assert(#players:GetPlayers() == 2)
                status.phase = "complete"
                finish("PASS")
            end
        else
            error("unexpected fixture operation")
        end
    end
    wire.OnServerEvent:Connect(function(...)
        if not pcall(serve, ...) then
            finish("FAIL")
        end
    end)
    players.PlayerRemoving:Connect(function()
        finish("NOT RUN")
    end)
    wire.Parent = game.ReplicatedStorage
end
if not pcall(start) then
    finish("FAIL")
end
