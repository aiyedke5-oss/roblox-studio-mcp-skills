-- This entry point owns the disposable place. Use the pure modules separately in a live game.
local S = script.Parent
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Tide")
local Signal = Shared.Signal
local E = require(S.Encounter)
local Pulse = require(S.Pulse)
local X = require(Shared.Expedition)
local Profile = require(S.Profile)
local limit = require(S.RateLimiter)
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local start = F(0, 4, 34)
Players.CharacterAutoLoads = false
local world, shrines = require(S.World)(712, script:GetAttribute("Blockout") == true)
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances = { world }
ray.RespectCanCollide = true
local function clear(a, b)
    return workspace:Raycast(a, b - a, ray) == nil
end
local peers = {}
local home = V(0, 4.8, -16)
local leash = require(S.Leash).new(
    home,
    { home + V(-8, 0, 1), home + V(0, 0, -6), home + V(8, 0, 1) },
    { radius = 28, aggro = 37, speed = 9, stop = 10, spacing = 8 }
)
local proxy = Instance.new("Part")
proxy.Name = "Regent"
proxy.Anchored = true
proxy.CanCollide = false
proxy.CanTouch = false
proxy.CanQuery = false
proxy.Transparency = 1
proxy.CFrame = CFrame.lookAt(home, start.Position)
proxy.Parent = workspace
local hp, round, boss, revive, lastCast = 180, 1, E.new(1), 0, 0
local function broadcast()
    proxy:SetAttribute("Health", hp)
    proxy:SetAttribute("Round", round)
end
broadcast()
local function state(a, reason)
    Signal:FireClient(a.p, "State", a.life, a.last, a.session.snapshot(), reason)
end
local function fx(id, kind, cf, combo)
    Signal:FireAllClients("Cue", id, kind, cf, workspace:GetServerTimeNow(), combo or 0)
end
local function gear(a)
    if a.blade then
        a.blade:Destroy()
    end
    local hand = a.char:FindFirstChild("RightHand") or a.char:FindFirstChild("Right Arm")
    if not hand then
        return
    end
    local blade = Instance.new("Model")
    blade.Name = "Glaive"
    local color = ({ Tide = "42F5FF", Night = "A55DFF", Coral = "FF6837" })[a.session.snapshot().equipped]
    local base = hand.CFrame * F(0, -0.22, -0.25) * A(math.rad(-66), 0, 0)
    local function piece(name, frame, size, hex, neon, wedge)
        local p = Instance.new(if wedge then "WedgePart" else "Part")
        p.Name = name
        p.Size = size
        p.Color = Color3.fromHex(hex)
        p.Material = if neon then Enum.Material.Neon else Enum.Material.Metal
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.Massless = true
        p.CFrame = base * frame
        p.Parent = blade
        local joint = Instance.new("WeldConstraint")
        joint.Part0 = hand
        joint.Part1 = p
        joint.Parent = p
        return p
    end
    piece("Grip", CFrame.identity, V(0.28, 1.6, 0.28), "15355D")
    piece("Guard", F(0, 0.73, 0), V(1.26, 0.23, 0.4), "FFB231")
    piece("Stone", F(0, 0.8, 0) * A(0, 0, 0.785), V(0.5, 0.5, 0.55), color, true)
    local bar = piece("Steel", F(0, 2.48, 0), V(0.56, 3, 0.19), "13466D")
    piece("Edge", F(0.29, 2.48, 0), V(0.16, 3, 0.21), color, true)
    piece("Point", F(0, 4.41, 0) * A(0, math.pi / 2, 0), V(0.19, 0.95, 0.66), color, true, true)
    local trail = Instance.new("Trail")
    for i, h in { -0.9, 2.3 } do
        local att = Instance.new("Attachment")
        att.Position = V(0, h, 0)
        att.Parent = bar
        trail["Attachment" .. (i - 1)] = att
    end
    trail.Enabled = false
    trail.Lifetime = 0.17
    trail.LightEmission = 0.76
    trail.Transparency = NumberSequence.new(0.24, 1)
    trail.Color = ColorSequence.new(Color3.fromHex(color), Color3.new(1, 1, 1))
    trail.Parent = bar
    blade.Parent = a.char
    a.blade = blade
end
-- Sea courier. Local geometry relative to each body part keeps secondary pieces attached through poses.
local function dress(char)
    local head = char:FindFirstChild("Head")
    local chest = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not head or not chest then
        return
    end
    local function pin(base, name, offset, size, color, cylinder)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.CFrame = base.CFrame * offset
        part.Massless = true
        part.CanTouch = false
        part.CanQuery = false
        part.CanCollide = false
        part.Color = Color3.fromHex(color)
        part.Material = Enum.Material.SmoothPlastic
        if cylinder then
            part.Shape = Enum.PartType.Cylinder
        end
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = base
        weld.Part1 = part
        weld.Parent = part
        part.Parent = char
    end
    local function cap(y, d, h, color)
        pin(head, "Cap", A(0, 0, -0.08) * F(0, y, 0) * A(0, 0, math.pi / 2), V(h, d, d), color, true)
    end
    cap(0.36, 2.42, 0.13, "7C452A")
    cap(0.44, 2.45, 0.13, "F1A941")
    cap(0.55, 1.61, 0.33, "DC4042")
    cap(0.8, 1.49, 0.31, "FFBF55")
    cap(1, 1.14, 0.14, "FFDD80")
    pin(head, "Plume", F(-0.66, 1.06, 0.15) * A(0.24, 0, 0.51), V(0.32, 1.08, 0.24), "37D8D3")
    pin(chest, "Scarf", F(0, 0.66, 0), V(2.17, 0.36, 1.22), "EB4A3C")
    pin(chest, "Sash", F(0.52, 0.02, 0.72) * A(-0.11, 0, 0.34), V(0.42, 1.59, 0.16), "FF623C")
    pin(chest, "Satchel", F(-0.27, 0.03, 0.65), V(1.13, 1.03, 0.48), "593031")
    pin(chest, "Flap", F(-0.27, 0.29, 0.91), V(1.18, 0.56, 0.12), "BC622E")
    pin(chest, "Clasp", F(-0.27, 0.04, 1) * A(0, 0, 0.785), V(0.32, 0.32, 0.11), "FFD148")
    for _, s in { "Left", "Right" } do
        local arm = char:FindFirstChild(s .. "UpperArm")
        if arm then
            pin(arm, "Sleeve", F(0, 0.18, 0), arm.Size * V(1.08, 0.65, 1.07), "156278")
        end
    end
end
local function joined(p)
    if peers[p] then
        return
    end
    local a = {
        p = p,
        life = 0,
        last = 0,
        session = assert(X.open(Profile, X.memory(nil), "local", os.time(), 86400)),
        gate = limit(12, 8, os.clock()),
        ready = limit(2, 1, os.clock()),
    }
    peers[p] = a
    local function spawnHero()
        if peers[p] ~= a then
            return
        end
        local desc = Instance.new("HumanoidDescription")
        desc.HeadColor = Color3.fromHex("FFCA8B")
        desc.LeftArmColor = desc.HeadColor
        desc.RightArmColor = desc.HeadColor
        desc.TorsoColor = Color3.fromHex("058799")
        desc.LeftLegColor = Color3.fromHex("254261")
        desc.RightLegColor = desc.LeftLegColor
        local ok = pcall(function()
            p:LoadCharacterWithHumanoidDescriptionAsync(desc)
        end)
        desc:Destroy()
        if not ok and peers[p] == a then
            task.delay(2, spawnHero)
        end
    end
    p.CharacterAdded:Connect(function(char)
        a.life += 1
        a.last = 0
        a.f = E.new(a.life)
        a.char = char
        a.root = nil
        local root = char:WaitForChild("HumanoidRootPart", 10)
        local hum = char:WaitForChild("Humanoid", 10)
        if not root or not hum or peers[p] ~= a or char ~= a.char then
            return
        end
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.WalkSpeed = 22
        char:PivotTo(start)
        a.safe = root.CFrame
        a.credit = 8
        a.root = root
        a.hum = hum
        hum.Died:Once(function()
            if a.char ~= char then
                return
            end
            E.cancel(a.f, "death", os.clock())
            a.root = nil
            fx(p.UserId, "Cancel", root.CFrame)
            task.delay(2.5, spawnHero)
        end)
        dress(char)
        gear(a)
        state(a, "")
    end)
    local function onPresence()
        if p.Presence == Enum.PlayerPresence.Connected and peers[p] == a and not a.started then
            a.started = true
            if a.presence then
                a.presence:Disconnect()
            end
            task.spawn(spawnHero)
        end
    end
    a.presence = p:GetPropertyChangedSignal("Presence"):Connect(onPresence)
    onPresence()
end
Players.PlayerAdded:Connect(joined)
Players.PlayerRemoving:Connect(function(p)
    local a = peers[p]
    if a and a.f then
        E.cancel(a.f, "death", os.clock())
    end
    if a and a.presence then
        a.presence:Disconnect()
    end
    peers[p] = nil
end)
for _, p in Players:GetPlayers() do
    joined(p)
end
local function valid(a)
    return a.root and a.root.Parent == a.char and a.p.Character == a.char and a.hum.Health > 0 and a.f.alive
end
local function attuned(a)
    local data = a.session.snapshot()
    return data.dawn and data.dusk
end
local function active(a)
    return valid(a) and (a.root.Position - home).Magnitude <= 28 and attuned(a)
end
local function flat(d)
    return V(d.X, 0, d.Z)
end
local function face(p, aim)
    local dir = flat(aim - p)
    return if dir.Magnitude > 0.05 then CFrame.lookAt(p, p + dir) else CFrame.new(p)
end
Signal.OnServerEvent:Connect(function(p, op, life, serial, key, ...)
    local a, t = peers[p], os.clock()
    if not a or not a.gate.take(t) or not valid(a) then
        return
    end
    if op == "Ready" then
        if a.ready.take(t) then
            state(a, "")
        end
        return
    end
    if
        type(op) ~= "string"
        or #op > 12
        or life ~= a.life
        or type(serial) ~= "number"
        or not (serial > a.last and serial <= 2147483647 and serial % 1 == 0)
        or type(key) ~= "string"
        or #key > 12
        or select("#", ...) ~= 0
    then
        return
    end
    a.last = serial
    if (a.root.Position - a.safe.Position).Magnitude > 10 then
        return
    end
    if op == "Act" then
        if key == "Nova" or not E.moves[key] or not a.blade or a.blade.Parent ~= a.char then
            return
        end
        local ticket = E.start(a.f, life, serial, key, t)
        if not ticket then
            return
        end
        local r = a.root
        local aim = if key ~= "Dash"
                and active(a)
                and hp > 0
            then proxy.Position
            else r.Position + r.CFrame.LookVector
        a.launch = face(r.Position, aim)
        a.dashed = false
        a.traveled = 0
        if key ~= "Dash" and active(a) and hp > 0 then
            r.CFrame = a.launch
        end
        fx(p.UserId, key, a.launch, a.f.combo)
        return
    end
    if op ~= "Obtain" and op ~= "Daily" and op ~= "Upgrade" and op ~= "Equip" then
        return
    end
    if
        (#key > 0 and op ~= "Obtain" and op ~= "Equip") or (#key == 0 and (op == "Obtain" or op == "Equip"))
    then
        return
    end
    if E.phase(a.f, t) ~= "idle" then
        state(a, "Finish your move first")
        return
    end
    local result =
        a.session.apply(os.time(), op, key, if op == "Daily" then math.floor(os.time() / 86400) else 0)
    if result == "committed" and op == "Equip" then
        gear(a)
    end
    state(
        a,
        if result == "committed"
            then ({
                Obtain = "Blade unlocked!",
                Daily = "Daily gift  +15 gold",
                Upgrade = "Blades tempered!",
                Equip = "Blade equipped!",
            })[op]
            else "Check your supplies"
    )
end)
local function strike(a, t)
    local f, r = a.f, a.root
    local ticket = f.current
    if not ticket or E.phase(f, t) ~= "active" or ticket.name == "Guard" then
        return
    end
    if not a.blade or not a.blade:IsDescendantOf(a.char) then
        E.cancel(f, "unequip", t)
        return
    end
    local dir = a.launch.LookVector
    if ticket.name == "Dash" and not a.dashed then
        a.dashed = true
        local wall = workspace:Blockcast(r.CFrame, V(2.5, 3.2, 2.5), dir * 11, ray)
        local goal = r.Position + dir * (if wall then math.max(0, wall.Distance - 0.4) else 11)
        local ground = workspace:Raycast(goal, -V(0, 8, 0), ray)
        if ground and ground.Normal.Y > 0.66 and math.abs(goal.Y - ground.Position.Y - 3) < 2.2 then
            r.CFrame = face(goal, goal + dir)
            a.safe = r.CFrame
        end
    end
    local wave = ticket.name == "Wave"
    local from = if wave then a.launch.Position else r.Position
    local delta = proxy.Position - from
    local along = dir:Dot(delta)
    if wave then
        local progress = math.min(52, (t - ticket.opens) * 65)
        local previous = a.traveled
        a.traveled = progress
        if not Pulse.crosses(previous, progress, along, (delta - dir * along).Magnitude) then
            return
        end
    elseif along < -3 and ticket.name ~= "Dash" then
        return
    end
    if hp <= 0 or not active(a) then
        return
    end
    local damage = E.resolve(f, ticket, boss, {
        id = "Regent",
        distance = delta.Magnitude,
        visible = clear(from, proxy.Position),
        allied = false,
        shield = false,
    }, t)
    if damage <= 0 then
        return
    end
    damage += a.session.snapshot().bonus
    hp = math.max(0, hp - damage)
    a.hit = round
    fx(0, "Hit", proxy.CFrame, damage)
    broadcast()
    if hp == 0 then
        E.cancel(boss, "death", t)
        fx(0, "Cancel", proxy.CFrame)
        fx(0, "Victory", proxy.CFrame)
        revive = t + 10
        for _, b in peers do
            if
                b.hit == round
                and active(b)
                and b.session.apply(os.time(), "Win", "", round) == "committed"
            then
                state(b, "Victory!   +55 gold   +1 pearl   +70 XP")
            end
        end
    end
end
local function sample(a, dt, t)
    local r = a.root
    local d = r.Position - a.safe.Position
    a.credit = math.min(10, a.credit + dt * 29)
    if
        not (d.Magnitude < 60 and flat(d).Magnitude <= a.credit and math.abs(r.Position.Y) < 90)
        or r.Position.Y < -3
    then
        if r.Position.Y < -3 then
            a.safe = start
        end
        r.CFrame = a.safe
        r.AssemblyLinearVelocity = V(0, 0, 0)
        E.cancel(a.f, "fall", t)
        return
    end
    a.credit -= flat(d).Magnitude
    a.safe = r.CFrame
    for key, orb in shrines do
        if
            flat(r.Position - orb.Position).Magnitude < 8
            and math.abs(r.Position.Y - 4) < 6
            and clear(r.Position, orb.Position)
            and not a.session.snapshot()[string.lower(key)]
        then
            if a.session.apply(os.time(), "Beacon", key, 0) == "committed" then
                fx(0, "Light", orb.CFrame)
                state(a, key .. " lit!   +25 gold   +15 XP")
            end
        end
    end
    strike(a, t)
end
local accum = 0
game:GetService("RunService").Heartbeat:Connect(function(dt)
    accum += dt
    if accum < 1 / 30 then
        return
    end
    local elapsed, t = accum, os.clock()
    accum = 0
    local targets = {}
    for _, a in peers do
        if valid(a) then
            sample(a, elapsed, t)
            if active(a) then
                table.insert(targets, a.root.Position)
            end
        end
    end
    if hp == 0 and t >= revive then
        round += 1
        boss = E.new(round)
        hp = 180
        broadcast()
    end
    local phase = E.phase(boss, t)
    local pos, mode, index = leash:step(elapsed, targets, phase ~= "idle")
    if index or phase == "idle" then
        local target = if index then targets[index] else start.Position
        proxy.CFrame = face(pos, target)
    end
    if index and mode == "Hold" and t - lastCast > 3.35 then
        local ticket = E.start(boss, round, boss.last + 1, "Nova", t)
        if ticket then
            lastCast = t
            fx(0, "Nova", proxy.CFrame)
        end
    end
    if phase == "active" then
        for p, a in peers do
            if active(a) then
                local d, reason = E.resolve(boss, boss.current, a.f, {
                    id = tostring(p.UserId),
                    distance = (a.root.Position - pos).Magnitude,
                    visible = clear(pos, a.root.Position),
                    allied = false,
                    shield = false,
                }, t)
                if d > 0 then
                    E.cancel(a.f, "stun", t, 0.28)
                    a.hum:TakeDamage(d)
                    fx(p.UserId, "Recoil", a.root.CFrame, d)
                elseif reason == "parried" then
                    fx(0, "Cancel", proxy.CFrame)
                    fx(p.UserId, "Parry", a.root.CFrame)
                    break
                elseif reason == "blocked" then
                    fx(p.UserId, "Light", a.root.CFrame)
                end
            end
        end
    end
    proxy:SetAttribute("State", E.phase(boss, t))
end)
