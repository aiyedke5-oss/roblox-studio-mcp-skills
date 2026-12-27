-- Local time-sampled combat drawing. One render connection is owned by the caller.
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local ttl = {
    Slash = 0.62,
    Wave = 1.34,
    Dash = 0.54,
    Guard = 1,
    Nova = 1.56,
    Hit = 0.46,
    Light = 0.9,
    Victory = 1.7,
    Parry = 0.55,
    Recoil = 0.32,
}
local function new(parent, Budget, compact)
    local pool, live = {}, {}
    local maximum = if compact then 58 else 132
    local budget = Budget(9, maximum)
    local total, rejected, peak = 0, 0, 0
    local folder = Instance.new("Folder")
    folder.Name = "Wake"
    folder.Parent = parent
    local function acquire()
        if #pool > 0 then
            return table.remove(pool)
        end
        total += 1
        local p = Instance.new("Part")
        p.Name = "Stroke"
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = false
        p.Material = Enum.Material.Neon
        return p
    end
    local function retire(i)
        local cue = table.remove(live, i)
        for _, p in cue.parts do
            p.Parent = nil
            table.insert(pool, p)
        end
        cue.release()
    end
    local function cancel(id)
        for i = #live, 1, -1 do
            if live[i].owner == id then
                retire(i)
            end
        end
    end
    local function emit(id, kind, cf, start, combo, subject)
        if kind == "Cancel" then
            cancel(id)
            return
        end
        local life = ttl[kind]
        local camera = workspace.CurrentCamera
        if
            not life
            or not camera
            or (cf.Position - camera.CFrame.Position).Magnitude > (if compact then 108 else 170)
        then
            rejected += 1
            return
        end
        local wanted = if kind == "Nova" or kind == "Victory"
            then 48
            elseif kind == "Hit" or kind == "Recoil" then 12
            else 30
        if compact then
            wanted = math.ceil(wanted * 0.64)
        end
        local count, release = budget.reserve(wanted)
        if not release then
            rejected += 1
            return
        end
        local cue = {
            owner = id,
            kind = kind,
            cf = cf,
            subject = subject,
            start = start,
            life = life,
            combo = combo or 0,
            parts = {},
            release = release,
        }
        for _ = 1, count do
            table.insert(cue.parts, acquire())
        end
        table.insert(live, cue)
        peak = math.max(peak, total - #pool)
    end
    local function render(cue, t, reduced)
        local kind, cf = cue.kind, cue.cf
        if cue.subject and (kind == "Guard" or kind == "Slash") then
            cf = CFrame.new(cue.subject.Position) * cf.Rotation
        end
        local elapsed = t / cue.life
        local cyan, ice, gold, hot = "17FAFE", "E5FFFF", "FFCA43", "FF395D"
        local count = #cue.parts
        local used = 0
        local function draw(frame, size, color, alpha)
            if used >= count then
                return
            end
            used += 1
            local p = cue.parts[used]
            p.Size = size
            p.CFrame = frame
            p.Color = Color3.fromHex(color)
            p.Transparency = math.clamp(alpha + (if reduced then 0.26 else 0), 0, 1)
            if not p.Parent then
                p.Parent = folder
            end
        end
        local function line(a, b, width, color, alpha)
            local d = b - a
            if d.Magnitude > 0.01 then
                draw(CFrame.lookAt((a + b) / 2, b), V(width, width, d.Magnitude + width * 0.3), color, alpha)
            end
        end
        local function arc(base, r, w, n, span, color, alpha, taper)
            for i = 0, n - 1 do
                local a, b = span * i / n, span * (i + 1) / n
                line(
                    base * V(r * math.cos(a), 0, r * math.sin(a)),
                    base * V(r * math.cos(b), 0, r * math.sin(b)),
                    w * (if taper then 0.15 + 0.94 * math.sin(pi * (i + 0.5) / n) else 1),
                    color,
                    alpha
                )
            end
        end
        local function rays(center, age, scale, color)
            local n = count - used
            for j = 1, n do
                local angle = 2.4 * j
                local dir = V(math.sin(angle), 0.22 + j % 5 * 0.31, math.cos(angle))
                local p = center + scale * (dir * (1 - (1 - age) ^ 2) - V(0, age ^ 2 * 1.2, 0))
                line(
                    p,
                    p + dir * (1 - age) * 0.34 * scale,
                    0.06 + 0.14 * (1 - age),
                    if j % 3 == 1 then ice else color,
                    age * age
                )
            end
        end
        if kind == "Slash" then
            local h = if cue.combo == 2 then -1 else 1
            local p = math.clamp((t - 0.07) / 0.31, 0, 1)
            local blade = cf * A(0, h * (1 - p) * 1.9, if cue.combo == 3 then 1.22 else h * 0.38)
            local fade = math.clamp((t - 0.25) / 0.37, 0, 1)
            local r = 4 + p * 5
            local n = math.max(3, math.floor(count * 0.48))
            arc(blade * A(0, 2.96, 0), r, 0.76, n, 2.79 * math.max(0.01, p), cyan, fade, true)
            arc(blade * A(0, 2.8, 0), r - 0.48, 0.27, n, 2.52 * math.max(0.01, p), ice, fade, true)
        elseif kind == "Wave" then
            local dist = math.clamp((t - 0.32) * 65, 0, 52)
            local center = cf * F(0, 0, -dist - 1)
            local p = math.min(t / 0.32, 1)
            local fade = math.max(0, (t - 1.09) * 4)
            local n = math.max(4, math.floor(count * 0.47))
            arc(center * A(pi / 2, t * 7, 0), 0.4 + p * 2.2, 0.21, n, pi * 2, cyan, fade, false)
            draw(center * A(t * 7, t * 3, t * 5), V(1, 1, 1) * (1.45 * p + 0.07), ice, fade)
            for i = 1, count - used do
                local a = i * 2.4 + t * 5
                local x, y = math.cos(a) * 1.9, math.sin(a) * 1.9
                line(
                    center * V(x, y, 0),
                    center * V(x * 1.7, y * 1.7, 1 + math.min(dist, (i % 5) + 4)),
                    0.14,
                    if i % 3 == 1 then gold else cyan,
                    fade + 0.16
                )
            end
        elseif kind == "Nova" or kind == "Victory" then
            local fire = kind == "Nova"
            local base = CFrame.new(cf.X, 0.73, cf.Z)
            local n = math.max(6, math.floor(count * 0.49))
            if fire and t < 0.95 then
                arc(base, 17, 0.25, n, pi * 2, hot, 0.12, false)
                arc(base * A(0, t * 4, 0), 17 - 15 * t, 0.25, n, pi * 1.9, gold, 0.16, false)
            else
                local u = if fire then (t - 0.95) / 0.61 else elapsed
                arc(
                    base * F(0, 1.65 * u, 0),
                    2 + 16 * (1 - (1 - u) ^ 3),
                    0.7 - u * 0.5,
                    n,
                    pi * 2,
                    if fire then hot else cyan,
                    u * u,
                    false
                )
                rays(base.Position, u, if fire then 12 else 18, gold)
            end
        elseif kind == "Guard" or kind == "Parry" then
            local base = cf * F(0, 0, -2.6) * A(pi / 2, t * 2, 0)
            local n = math.max(4, math.floor(count * 0.61))
            local c = if t < 0.23 then gold else cyan
            arc(base, 3, 0.22, n, pi * 2, c, elapsed ^ 5, false)
            arc(base, 2, 0.15, math.max(3, count - n), pi * 1.61, ice, elapsed ^ 5, false)
        elseif kind == "Dash" then
            for j = 1, math.min(count, 12) do
                local a = j * 2.4
                local o = V(1.7 * math.cos(a), 1.6 * math.sin(a), 0)
                line(
                    cf * (o + V(0, 0, -elapsed * 8)),
                    cf * (o + V(0, 0, -elapsed * 12 - 3)),
                    0.14,
                    if j % 2 == 0 then cyan else ice,
                    elapsed
                )
            end
        else
            rays(
                cf.Position,
                elapsed,
                if kind == "Light" then 7 else 4,
                if kind == "Recoil" then hot else gold
            )
        end
        for j = used + 1, count do
            cue.parts[j].Parent = nil
        end
    end
    local function step(now, reduced)
        for i = #live, 1, -1 do
            local c = live[i]
            local age = now - c.start
            if age >= c.life or (c.subject and not c.subject.Parent) then
                retire(i)
            elseif age >= 0 then
                render(c, age, reduced)
            end
        end
    end
    local function destroy()
        for i = #live, 1, -1 do
            retire(i)
        end
        for _, p in pool do
            p:Destroy()
        end
        table.clear(pool)
        total = 0
        folder:Destroy()
    end
    local function stats()
        local _, used = budget.usage()
        return {
            active = #live,
            used = used,
            allocated = total,
            pooled = #pool,
            peak = peak,
            refused = rejected,
            cap = maximum,
        }
    end
    return { step = step, emit = emit, cancel = cancel, destroy = destroy, stats = stats }
end
return table.freeze({ new = new })
