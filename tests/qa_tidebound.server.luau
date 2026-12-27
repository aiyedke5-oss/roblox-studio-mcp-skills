-- Local Studio test only. The only gameplay intervention is killing A's current character once.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsServer() and game.PlaceId == 0 and game.GameId == 0)
local studio = game:GetService("StudioTestService")
local ok, token = pcall(function()
    return studio:GetTestArgs()
end)
if not ok or token ~= "tidebound-integration-v1" then
    return
end
local clients, users, ids, incoming = {}, {}, {}, {}
local server = { inputs = incoming }
local trial = { connected = 0, phase = "boot", server = server, clients = clients }
local function finish(status)
    if trial.status then
        return
    end
    trial.status = status
    local payload = game:GetService("HttpService"):JSONEncode({
        schema = 1,
        id = "tidebound-coop",
        multiplayer = trial,
        environment = { side = "Server", mode = "multiplayer", studio = version() },
    })
    print("TideProbe", payload)
    studio:EndTest(payload)
end
task.delay(100, finish, "NOT RUN")
local function await(check, seconds)
    local limit = os.clock() + seconds
    repeat
        assert(not trial.status)
        if check() then
            return
        end
        task.wait(0.1)
    until os.clock() >= limit
    finish("NOT RUN")
    error("deadline exceeded")
end

local function test()
    local players = game:GetService("Players")
    local storage = game:GetService("ReplicatedStorage")
    local wire = storage.TideProbe
    players.PlayerRemoving:Connect(function()
        finish("NOT RUN")
    end)
    storage.Tide.Signal.OnServerEvent:Connect(function(p, op, life, serial)
        if trial.status or not ids[p] then
            return
        end
        local counts = incoming[ids[p]]
        if op == "Ready" then
            counts.ready += 1
        elseif op == "Win" then
            counts.win += 1
        elseif op == "Daily" then
            if serial < 1 or serial > 2147483647 or serial % 1 ~= 0 then
                counts.invalid += 1
            else
                counts.daily += 1
            end
        elseif op == "Act" and life == 1 and trial.phase == "final" then
            counts.stale += 1
        end
    end)
    local function accept(p, stage, data)
        if trial.status then
            return
        end
        if stage == "hello" then
            if not ids[p] then
                assert(#users < 2 and trial.phase == "connect")
                local id = if #users == 0 then "A" else "B"
                ids[p] = id
                table.insert(users, p)
                clients[id] = {}
                incoming[id] = { ready = 0, win = 0, invalid = 0, daily = 0, stale = 0 }
            end
            wire:FireClient(p, "hello", ids[p])
            return
        end
        if stage == "missing" then
            finish("NOT RUN")
            return
        end
        local id = ids[p]
        assert(id and stage == trial.phase and not clients[id][stage])
        local row = {}
        for _, field in
            {
                "life",
                "last",
                "revision",
                "coins",
                "wins",
                "gold",
                "receipts",
                "grants",
                "foreign",
                "health",
                "round",
            }
        do
            local value = data[field]
            assert(type(value) == "number" and value >= 0 and value <= 2147483647 and value % 1 == 0)
            row[field] = value
        end
        for _, field in { "reset", "sameScreen", "moved" } do
            assert(type(data[field]) == "boolean")
            row[field] = data[field]
        end
        clients[id][stage] = row
    end
    trial.phase = "connect"
    wire.OnServerEvent:Connect(function(...)
        if not pcall(accept, ...) then
            finish("FAIL")
        end
    end)
    await(function()
        return #users == 2 and #players:GetPlayers() == 2
    end, 42)
    local a, b = users[1], users[2]
    trial.connected = #players:GetPlayers()
    local function sample(stage, timeout)
        trial.phase = stage
        wire:FireAllClients(stage, a)
        await(function()
            return clients.A[stage] and clients.B[stage]
        end, timeout)
        for _, id in { "A", "B" } do
            local row = clients[id][stage]
            local first = stage == "initial"
            local reset = stage == "final"
            local expected = if first then 0 else 15
            local life = if reset and id == "A" then 2 else 1
            local last = if first or life == 2 then 0 elseif id == "A" then 102 else 202
            assert(row.life == life and row.last == last and row.revision == (if first then 1 else 2))
            assert(row.coins == expected and row.gold == expected and row.wins == 0)
            assert(row.grants == (if first then 0 else 1) and row.receipts == (if first then 0 else 2))
            assert(row.foreign == 0 and row.reset == reset and row.sameScreen)
            assert(row.health == 180 and row.round == 1 and row.moved)
        end
    end
    sample("initial", 50)
    local old, other, proxy = a.Character, b.Character, workspace.Regent
    local position = proxy.Position
    local day = math.floor(os.time() / 86400)
    sample("daily", 17)
    if day ~= math.floor(os.time() / 86400) then
        finish("NOT RUN")
        return
    end
    trial.phase = "death"
    old:FindFirstChildOfClass("Humanoid").Health = 0
    await(function()
        return a.Character and a.Character ~= old and a.Character:FindFirstChild("Glaive")
    end, 24)
    sample("final", 30)
    server.resetA = old ~= a.Character and old.Parent == nil
    server.sameB = b.Character == other
    server.health = proxy:GetAttribute("Health")
    server.round = proxy:GetAttribute("Round")
    server.moved = (proxy.Position - position).Magnitude > 0.5
    assert(server.resetA and server.sameB and server.health == 180 and server.round == 1 and server.moved)
    for id, r in incoming do
        assert(
            r.ready >= 2
                and r.win == 1
                and r.invalid == 3
                and r.daily == 3
                and r.stale == (if id == "A" then 1 else 0)
        )
    end
    trial.phase = "complete"
    finish("PASS")
end
if not pcall(test) then
    finish("FAIL")
end
