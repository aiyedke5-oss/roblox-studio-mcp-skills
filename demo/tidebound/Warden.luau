-- One replicated proxy drives the local ray's independent spars and articulated tail.
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local function make(proxy)
    local body = Instance.new("Model")
    body.Name = "Sunken Regent"
    local fins, tail = {}, {}
    local midnight, sea, gold, light, red = "102345", "007985", "FFA82F", "42FFFC", "FF4955"
    local function part(parent, cf, x, y, z, c, wedge, glow)
        local p = Instance.new(if wedge then "WedgePart" else "Part")
        p.CFrame = cf
        p.Size = V(x, y, z)
        p.Color = Color3.fromHex(c)
        p.Anchored = true
        p.CanTouch = false
        p.CanCollide = false
        p.CanQuery = false
        p.Material = if glow
            then Enum.Material.Neon
            elseif c == gold then Enum.Material.Metal
            else Enum.Material.SmoothPlastic
        p.Name = if glow then "Lens" else "Scale"
        p.Parent = parent
        return p
    end
    local function joint()
        local m = Instance.new("Model")
        m.Name = "Spar"
        m.WorldPivot = CFrame.identity
        m.Parent = body
        return m
    end
    local core = joint()
    part(core, CFrame.identity, 5, 2.5, 6, midnight)
    part(core, F(0, 1, 0), 4, 1.6, 5, sea)
    part(core, F(0, -1.2, 0), 4.2, 0.8, 4.8, "F9C386")
    part(core, F(0, 0, -3.4), 2.6, 1.54, 1.9, midnight, true)
    part(core, F(0, 1.27, -1.7) * A(0, 0, 0.785), 1.8, 1.8, 3.3, gold)
    local jewel = part(core, F(0, 1.3, -3.48) * A(0, 0, 0.785), 1.18, 1.18, 0.49, light, false, true)
    local jaw = joint()
    part(jaw, F(0, 0, -0.65), 3.8, 0.48, 2.15, "FFE0A0", true)
    part(jaw, F(0, 0.25, -0.65), 2.65, 0.13, 1.85, midnight)
    part(core, F(0, -0.67, -3.16), 2.91, 0.72, 0.45, "041431")
    for i = -2, 2 do
        part(core, F(i * 0.5, -0.67, -3.43), 0.18, 0.39 - 0.04 * math.abs(i), 0.11, sea, false, true)
    end
    local eyes = {}
    for _, s in { -1, 1 } do
        part(core, F(1.74 * s, 0.62, -2.32) * A(0, 0, s * 0.42), 2.15, 0.45, 2.55, gold)
        eyes[s] = part(core, F(1.74 * s, 0.13, -3.14) * A(0, 0, s * 0.42), 1.48, 0.46, 0.27, red, false, true)
        part(core, F(2.14 * s, -0.84, -3.6), 0.86, 0.91, 2.55, sea, true)
        part(core, F(2.14 * s, -0.58, -4.46) * A(-0.78, 0, 0), 0.64, 0.7, 1.63, gold, true)
        part(core, F(1.73 * s, 1.44, 1.04) * A(-0.38, 0, -s * 0.44), 0.72, 3.22, 1.33, gold, true)
        for i = 1, 3 do
            part(
                core,
                F(s * 1.16, 1.83, i * 0.83 - 0.47) * A(-0.24, s * 0.33, 0),
                1.52,
                0.46,
                0.82,
                midnight,
                true
            )
            part(
                core,
                F(s * 1.16, 1.97, i * 0.83 - 0.26) * A(-0.24, s * 0.33, 0),
                0.71,
                0.16,
                0.22,
                light,
                false,
                true
            )
        end
        local a, b = joint(), joint()
        fins[s] = { a, b }
        for i = 1, 4 do
            local x = (i - 0.5) * 1.04 * s
            local z = 1.85 - i * 0.53
            part(
                a,
                F(x, 0, z) * A(0, math.pi, 0),
                1.12,
                1.24,
                7.4 - i * 0.65,
                if i % 2 == 1 then midnight else sea,
                true
            )
            part(a, F(x, 0.26, -2.67 - i * 0.19), 1.1, 0.95, 1.27, gold)
            part(a, F(x, 0.81, -1 + i * 0.06) * A(0, 0.52 * s, 0), 0.68, 0.1, 0.66, light, false, true)
            part(
                b,
                F(x, 0, 0.53 - i * 0.48) * A(0, math.pi, 0),
                1.12,
                0.77,
                5.9 - i * 0.92,
                if i % 2 == 0 then sea else midnight,
                true
            )
            part(b, F(x, 0.06, -2.49 - i * 0.055), 1.09, 0.61, 0.85, if i == 4 then gold else "36CCD0")
        end
    end
    for i = 1, 7 do
        local m = joint()
        tail[i] = m
        local w = 2.3 - 0.25 * i
        part(m, F(0, 0, 0.9), w, w * 0.7, 2, midnight)
        part(
            m,
            F(0, 0, 1.59),
            w + 0.09,
            w * 0.74,
            0.28,
            if i % 2 == 1 then gold else light,
            false,
            i % 2 == 0
        )
        if i == 7 then
            part(m, F(0, 0, 2) * A(0, 0.785, 0), 2, 0.52, 2, light, false, true)
        end
    end
    local function update(t)
        local state = proxy:GetAttribute("State")
        local charge = state == "wind"
        local dead = state == "dead"
        local target = proxy.CFrame * F(0, if dead then -24 else math.sin(2.35 * t) * 0.36, 0)
        local pose = target
            * A(
                if charge then 0.29 elseif state == "stunned" then -0.38 else -0.04,
                0,
                math.sin(1.35 * t) * 0.064
            )
        core:PivotTo(pose)
        jaw:PivotTo(pose * F(0, -1.16, -2.38) * A(if charge then -0.47 else math.sin(t * 4) * 0.048, 0, 0))
        jewel.Color = Color3.fromHex(if charge then red else light)
        for s, pair in fins do
            eyes[s].Color = jewel.Color
            local root = pose
                * F(s * 2.25, 0, 0.1)
                * A(0, -s * 0.16, s * (if charge then 0.91 else 0.26 * math.sin(t * 3.8) + 0.17))
            pair[1]:PivotTo(root)
            pair[2]:PivotTo(
                root * F(4.1 * s, 0, -0.7) * A(0, -s * 0.24, s * (0.41 * math.sin(t * 3.8 - 1.45) - 0.14))
            )
        end
        local prev = pose * F(0, 0, 2.35)
        for i, m in tail do
            local cf = prev * A(-0.09, 0.23 * math.sin(t * 3 - i * 0.6), 0)
            m:PivotTo(cf)
            prev = cf * F(0, 0, 1.76)
        end
    end
    update(0)
    body.Parent = workspace
    return update, function()
        body:Destroy()
    end
end
return make
