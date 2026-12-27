--!strict
-- Build into a detached Model, using local coordinates and explicit collision roles.
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local function new(root: Model, origin: CFrame, seed: number, budget: number)
    assert(not root.Parent and budget % 1 == 0 and budget > 0 and budget <= 16000)
    local random = Random.new(seed)
    local used = 0
    local function block(
        parent: Instance,
        name: string,
        frame: CFrame,
        size: Vector3,
        hex: string,
        solid: boolean?,
        finish: Enum.Material?,
        shape: Enum.PartType?
    ): Part
        assert(
            used < budget and math.min(size.X, size.Y, size.Z) > 0 and size.Magnitude < 2048,
            "invalid geometry or exhausted part budget"
        )
        used += 1
        if used % 180 == 0 then
            task.wait()
        end
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored = true
        p.Size = size
        p.CFrame = origin * frame
        p.Color = Color3.fromHex(hex)
        p.Material = finish or Enum.Material.SmoothPlastic
        if shape then
            p.Shape = shape
        end
        p.CanCollide = solid == true
        p.CanTouch = false
        p.CanQuery = p.CanCollide
        p.CastShadow = p.Material ~= Enum.Material.Neon and size.Magnitude > 1.8
        p.Parent = parent
        return p
    end
    local function span(
        parent: Instance,
        a: Vector3,
        b: Vector3,
        width: number,
        height: number,
        c: string,
        solid: boolean?
    ): Part
        local d = (b - a).Magnitude
        assert(d > 0.02)
        return block(parent, "Span", CFrame.lookAt((a + b) * 0.5, b), V(width, height, d + 0.04), c, solid)
    end
    local function bridge(
        parent: Instance,
        a: Vector3,
        b: Vector3,
        width: number,
        rise: number,
        steps: number
    )
        assert(steps >= 4 and steps <= 56 and steps % 1 == 0 and width >= 5 and (b - a).Magnitude > 5)
        local cross = Vector3.yAxis:Cross(b - a)
        assert(cross.Magnitude > 0.01)
        local right = cross.Unit
        local function pos(t: number): Vector3
            return a:Lerp(b, t) + Vector3.yAxis * (4 * t * (1 - t) * rise)
        end
        for i = 1, steps do
            local m, n = pos((i - 1) / steps), pos(i / steps)
            local d = n - m
            assert(math.abs(d.Y) < d.Magnitude * 0.65, "route too steep")
            span(parent, m, n, width, 0.52, if i % 2 == 0 then "A95D34" else "C77A45", true).Material =
                Enum.Material.Wood
            for _, side in { -1, 1 } do
                local edge = right * (width / 2 - 0.3) * side
                for _, h in { 1.35, 2.6 } do
                    local offset = edge + V(0, h, 0)
                    span(
                        parent,
                        m + offset,
                        n + offset,
                        0.32,
                        0.28,
                        if h > 2 then "F1AA56" else "713F33",
                        true
                    )
                end
            end
        end
        for i = 0, 4 do
            for _, side in { -1, 1 } do
                local f = CF(pos(i / 4) + right * (width / 2 - 0.3) * side)
                block(parent, "Post", f * CF(0, 1.1, 0), V(0.74, 4, 0.74), "673B30", true)
                block(
                    parent,
                    "Lantern",
                    f * CF(0, 3.36, 0),
                    V(0.62, 0.8, 0.62),
                    "FFDC78",
                    false,
                    Enum.Material.Neon
                )
                block(parent, "Cap", f * CF(0, 3.84, 0), V(0.9, 0.23, 0.9), "225862")
            end
        end
    end
    -- Vary height, bend, branch azimuth and foliage density independently of other kits.
    local function tree(parent: Instance, foot: Vector3, scale: number, palette: { string })
        assert(scale >= 0.3 and scale <= 3 and #palette >= 3)
        local base = CF(foot) * A(0, random:NextNumber(-pi, pi), 0)
        local function at(x: number, y: number, z: number): Vector3
            return base * V(x * scale, y * scale, z * scale)
        end
        local joint = at(0.6, 5, 0)
        span(parent, at(0, -0.35, 0), joint, 1.65 * scale, 1.65 * scale, "673A35", true)
        for i = 1, 3 do
            local angle = i * 2 * pi / 3
            local x, z = math.cos(angle), math.sin(angle)
            local endPoint = at(x * 2.7, random:NextNumber(7.2, 8.2) + (i - 1) * 1.27, z * 2.7)
            span(parent, joint, endPoint, 1 * scale, 1 * scale, "7D4140")
            for j = 1, 3 do
                local r = ({ 6.6, 7.3, 5.0 })[j] * random:NextNumber(0.93, 1.05)
                local p = block(
                    parent,
                    "Canopy",
                    CF(endPoint + V(x * (j - 2) * 0.4, (j - 1) * 1.55, z * (j - 2) * 0.4) * scale)
                        * A(0, angle + 0.15 * j, 0),
                    V(r, 2.05, r * 0.91) * scale,
                    palette[j],
                    false,
                    Enum.Material.Plastic
                )
                p.TopSurface = Enum.SurfaceType.Studs
            end
        end
    end
    local function arch(
        parent: Instance,
        base: CFrame,
        radius: number,
        height: number,
        depth: number,
        color: string,
        trim: string
    )
        assert(radius >= 3 and height >= 4 and depth > 0)
        for _, sign in { -1, 1 } do
            local post = base * CF(sign * radius, 0, 0)
            block(parent, "Pier", post * CF(0, height / 2, 0), V(2.2, height, depth), color, true)
            for _, y in { 0.6, height - 0.45 } do
                block(parent, "Course", post * CF(0, y, 0), V(3.3, 1.25, depth + 1), trim, true)
            end
        end
        local step = pi / 13
        for i = 1, 13 do
            local key = i == 7
            local f = base * CF(0, height, 0) * A(0, 0, (i - 7) * step) * CF(0, radius, 0)
            block(
                parent,
                "Voussoir",
                f,
                V(
                    2 * (radius + 0.6) * math.tan(step / 2),
                    if key then 3 else 2.1,
                    depth + (if key then 0.85 else 0.1)
                ),
                if key then trim else color,
                true
            )
        end
    end
    return {
        block = block,
        span = span,
        bridge = bridge,
        tree = tree,
        arch = arch,
        count = function()
            return used
        end,
    }
end
return table.freeze({ new = new })
