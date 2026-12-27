-- Real Studio clients. Local fixture only, with timeouts independent of player scripts.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsServer() and game.PlaceId == 0 and game.GameId == 0)
local players = game:GetService("Players")
local studio = game:GetService("StudioTestService")
local ok, args = pcall(function()
    return studio:GetTestArgs()
end)
local owned = ok and args == "combat-v1"
local trace = { server = { hits = 0, repeats = 0 }, clients = {}, phase = "boot" }
local server = trace.server
local function finish(status)
    if trace.status then
        return
    end
    trace.status = status
    local reply = game:GetService("HttpService"):JSONEncode({
        schema = 1,
        id = "combat-rejoin",
        environment = { side = "Server", mode = "multiplayer", studio = version() },
        multiplayer = trace,
    })
    print("FightTrial", reply)
    if owned then
        studio:EndTest(reply)
    end
end
task.delay(80, finish, "NOT RUN")
local function await(stage, check, timeout)
    trace.phase = stage
    local untilTime = os.clock() + (timeout or 16)
    repeat
        assert(not trace.status)
        if check() then
            return
        end
        task.wait(0.05)
    until os.clock() > untilTime
    finish("NOT RUN")
    error("timed out")
end

local function test()
    local sample = require(script.Melee)
    local gate = require(script.CueGate)
    local budget = require(script.RateLimiter)
    local floor = Instance.new("SpawnLocation")
    floor.Anchored = true
    floor.Size = Vector3.new(64, 1, 64)
    floor.Position = Vector3.new(0, -0.5, 0)
    floor.Parent = workspace
    local rig = Instance.new("Model")
    rig.Name = "TrialTarget"
    local actor = Instance.new("Humanoid")
    actor.RequiresNeck = false
    actor.HipHeight = 1.5
    actor.Parent = rig
    local body = Instance.new("Part")
    body.Name = "HumanoidRootPart"
    body.Size = Vector3.new(2, 3, 2)
    body.Position = Vector3.new(0, 3, 0)
    body.Parent = rig
    rig.PrimaryPart = body
    rig.Parent = workspace
    body:SetNetworkOwner(nil)
    server.serverOwned = body:GetNetworkOwner() == nil
    assert(server.serverOwned)

    local wire = Instance.new("RemoteEvent")
    wire.Name = "FightTrial"
    local joined, sessions = {}, {}
    local function resolve(player, character)
        if not character or player.Character ~= character then
            return "stale"
        end
        local entry = sessions[player]
        local frame = character.HumanoidRootPart.CFrame
        local hits = sample(
            character,
            frame,
            Vector3.new(6, 7, 10),
            { [body] = actor },
            entry.seen,
            function(h)
                return h == actor
            end
        )
        if #hits == 1 then
            hits[1]:TakeDamage(if entry.alias == "A" then 11 else 17)
            server.hits += 1
        end
        return #hits
    end
    local function receive(player, kind, a, b, c)
        local entry = sessions[player]
        if kind == "ready" then
            assert(not entry and #joined < 3)
            table.insert(joined, player)
            local alias = ({ "A", "B", "C" })[#joined]
            sessions[player] = { alias = alias, limit = budget(8, 1, os.clock()), seen = {}, swings = 0 }
            trace.clients[alias] = {}
            return
        end
        assert(entry.limit.take(os.clock()))
        local view = trace.clients[entry.alias]
        if kind == "unsupported" or kind == "missing" then
            finish("NOT RUN")
        elseif kind == "intent" and a == 1 then
            assert(trace.phase == "arm" and player == joined[1])
            entry.pending = player.Character
        elseif kind == "intent" and a == 2 then
            assert(trace.phase == "strike" and entry.swings < 2)
            local hits = resolve(player, player.Character)
            entry.swings += 1
            if entry.swings == 1 then
                assert(hits == 1)
            else
                assert(hits == 0)
                server.repeats += 1
            end
        else
            assert((kind == "initial" or kind == "final" or kind == "joined") and trace.phase == kind)
            assert(a == actor.Health and type(b) == "number" and math.abs(b - body.Position.Z) < 1.5)
            assert(c == (entry.alias == "A" and kind == "final"))
            view[kind] = { health = a, z = b, respawned = c }
        end
    end
    wire.OnServerEvent:Connect(function(...)
        if not trace.status and not pcall(receive, ...) then
            finish("FAIL")
        end
    end)
    players.PlayerRemoving:Connect(function(player)
        sessions[player] = nil
        if trace.phase ~= "leave" or player ~= joined[2] then
            finish("NOT RUN")
        end
    end)
    wire.Parent = game.ReplicatedStorage
    local function stand(player, x)
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsDescendantOf(workspace) then
            return false
        end
        root.Anchored = true
        root.CFrame = CFrame.lookAt(Vector3.new(x, 3, 1), Vector3.new(0, 3, -5))
        return true
    end
    await("ready", function()
        return #joined == 2 and stand(joined[1], -3) and stand(joined[2], 3)
    end, 35)
    local a, b = joined[1], joined[2]
    local clients = trace.clients
    trace.connected = #players:GetPlayers()
    assert(trace.connected == 2)
    wire:FireAllClients("initial")
    await("initial", function()
        return clients.A.initial and clients.B.initial
    end)

    -- Separate visual cue cancellation from the server's character-generation check.
    local cue = gate(function()
        server.lateCue = true
    end, function()
        server.cancelled = true
    end, function()
        server.released = true
    end)
    local link = a.CharacterRemoving:Connect(function()
        cue.cancel()
    end)
    wire:FireClient(a, "arm")
    await("arm", function()
        return sessions[a].pending ~= nil
    end)
    trace.phase = "respawn"
    a:LoadCharacterAsync()
    await("respawn", function()
        return server.cancelled and a.Character ~= sessions[a].pending and stand(a, -3)
    end)
    link:Disconnect()
    cue.marker("late")
    cue.finish()
    server.staleRejected = resolve(a, sessions[a].pending) == "stale"
    assert(server.staleRejected and server.released and not server.lateCue and actor.Health == 100)
    sessions[a].pending = nil
    actor:MoveTo(Vector3.new(0, 3, -5))
    await("move", function()
        return body.Position.Z < -4
    end, 8)
    wire:FireAllClients("strike")
    await("strike", function()
        return server.repeats == 2
    end)
    server.health, server.z = actor.Health, body.Position.Z
    assert(actor.Health == 72 and server.hits == 2 and body:GetNetworkOwner() == nil)
    wire:FireAllClients("final")
    await("final", function()
        return clients.A.final and clients.B.final
    end)
    wire:FireClient(b, "leave")
    await("leave", function()
        return not sessions[b] and #players:GetPlayers() == 1
    end)
    server.afterLeave = #players:GetPlayers()
    trace.phase = "replacement"
    if not pcall(function()
        studio:AddPlayers(1)
    end) then
        finish("NOT RUN")
        return
    end
    await("replacement", function()
        return #joined == 3
    end, 28)
    local replacement = joined[3]
    server.sameUser = b.UserId == replacement.UserId
    server.afterAdd = #players:GetPlayers()
    assert(
        replacement ~= b and not sessions[b] and sessions[replacement].swings == 0 and server.afterAdd == 2
    )
    wire:FireClient(replacement, "joined")
    await("joined", function()
        return clients.C.joined
    end)
    trace.phase = "complete"
    finish("PASS")
end
if not pcall(test) then
    finish("FAIL")
end
