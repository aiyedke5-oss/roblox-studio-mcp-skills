-- Edit-only scene for the Sunfin Bay UI fixture. Coordinates are local to this blank file.
local function buildScene(map: Folder)
    local rgb = Color3.fromRGB
    local at = CFrame.new
    local rot = CFrame.Angles
    local v = Vector3.new
    local function group(name: string): Model
        local obj = Instance.new("Model")
        obj.Name = name
        obj.Parent = map
        return obj
    end
    local function part(
        parent: Model,
        name: string,
        size: Vector3,
        cf: CFrame,
        color: Color3,
        shape: Enum.PartType?,
        collide: boolean?
    ): Part
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored = true
        p.Material = Enum.Material.SmoothPlastic
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.Color = color
        p.Size = size
        p.CFrame = cf
        if shape == Enum.PartType.Ball then
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.Sphere
            mesh.Parent = p
        else
            p.Shape = shape or Enum.PartType.Block
        end
        p.CanCollide = collide or false
        p.CanQuery = p.CanCollide
        p.CanTouch = false
        p.Parent = parent
        return p
    end
    local ball, barrel = Enum.PartType.Ball, Enum.PartType.Cylinder
    local white = rgb(255, 252, 225)
    local coral = rgb(255, 93, 66)
    local sand = rgb(255, 212, 144)
    local teal = rgb(24, 178, 170)
    local leaf = rgb(119, 209, 57)
    local wood = rgb(179, 98, 49)
    local ocean = group("Lagoon")
    local beach = group("Shore")
    local rng = Random.new(238)
    part(ocean, "Sea", v(1200, 2, 1200), at(0, -2, 0), rgb(43, 179, 217), nil, true).CastShadow = false
    for i, tint in { rgb(20, 184, 206), rgb(29, 201, 207), rgb(61, 213, 206), rgb(100, 222, 209) } do
        part(
            ocean,
            "Shallows" .. i,
            v(0.25, 140 - i * 15, 122 - i * 12),
            at(0, -1 + i * 0.048, -8) * rot(0, 0, math.pi / 2),
            tint,
            barrel
        ).CastShadow =
            false
    end
    for i = 1, 60 do
        local x, z = rng:NextNumber(-63, 63), rng:NextNumber(-55, 40)
        local p = part(
            ocean,
            "Ripple" .. i,
            v(rng:NextNumber(0.7, 4), 0.06, 0.25),
            at(x, -0.64, z),
            rgb(216, 255, 240)
        )
        p.CastShadow = false
        p.Transparency = 0.29
    end
    part(beach, "Sand", v(74, 7, 51), at(0, -1.8, -8), sand, ball)
    local floor =
        part(beach, "Floor", v(2, 60, 60), at(0, 0.50, -8) * rot(0, 0, math.pi / 2), sand, barrel, true)
    floor.Transparency = 1
    local spawn = Instance.new("SpawnLocation")
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Transparency = 1
    spawn.Duration = 0
    spawn.Size = v(6, 1, 6)
    spawn.CFrame = at(1, 2, -7)
    spawn.Name = "Arrival"
    spawn.Parent = beach
    local function palm(id: number, x: number, z: number, h: number, lean: number)
        local m = group("Palm" .. id)
        local base = at(x, 0, z) * rot(0.025, 0, lean)
        for i = 1, 9 do
            local w = (0.124 - i * 0.005) * h
            part(
                m,
                "Bark" .. i,
                v(h * 0.124, w, w),
                base * at(0, (i - 0.5) * h / 9, 0) * rot(0, 0, math.pi / 2),
                if i % 2 == 0 then rgb(199, 118, 61) else wood,
                barrel
            )
        end
        local top = base * at(0, h, 0)
        for i = 1, 9 do
            local cf = top * rot(0, i * math.pi * 2 / 9, if i % 2 == 0 then 0.04 else 0.4)
            local c = if i % 3 == 0 then rgb(44, 162, 85) elseif i % 3 == 1 then rgb(78, 194, 63) else leaf
            part(m, "Frond" .. i, v(0.46 * h, 0.053 * h, 0.182 * h), cf * at(0.2 * h, 0, 0), c, ball)
            part(
                m,
                "Tip" .. i,
                v(0.31 * h, 0.044 * h, 0.129 * h),
                cf * at(0.51 * h, -0.082 * h, 0) * rot(0, 0, -0.72),
                c,
                ball
            )
        end
        for i = 1, 3 do
            part(
                m,
                "Coconut" .. i,
                v(1.05, 1.2, 1.06),
                top * rot(0, i * 2, 0) * at(0, -0.86, 0.65),
                rgb(112, 65, 42),
                ball
            )
        end
    end
    palm(1, -18, -3, 16, 0.18)
    palm(2, -13, -12, 12, -0.17)
    palm(3, 23, -16, 17, -0.18)
    palm(4, 9, -22, 12, -0.24)
    local deck = group("Jetty")
    for i = 1, 22 do
        part(
            deck,
            "Plank" .. i,
            v(5, 0.4, 1.04),
            at(13, 1.35, i * 1.1),
            if i % 2 == 0 then rgb(214, 139, 80) else rgb(232, 162, 96),
            nil,
            true
        )
    end
    for _, x in { 10.3, 15.7 } do
        for i = 1, 4 do
            part(deck, "Post" .. i .. "x" .. x, v(4, 0.68, 0.68), at(x, 0.9, 6 * i), wood, barrel, true).CFrame = at(
                x,
                0.9,
                6 * i
            ) * rot(0, 0, math.pi / 2)
        end
    end
    local hut = group("SurfShack")
    local hutCF = at(14, 2, -7) * rot(0, -0.38, 0)
    part(hut, "Cabin", v(11, 6, 8), hutCF * at(0, 3, 0), teal, nil, true)
    for _, sign in { -1, 1 } do
        part(hut, "Beam", v(0.6, 6.4, 0.5), hutCF * at(sign * 5.35, 3, 4.1), white)
        for i = -5, 5 do
            part(
                hut,
                "Tile",
                v(7.8, 0.6, 1),
                hutCF * at(sign * 3.25, 7.5, i) * rot(0, 0, -sign * 0.45),
                if i % 2 == 0 then coral else rgb(244, 115, 55)
            )
        end
        part(
            hut,
            "Trim",
            v(7.8, 0.45, 0.52),
            hutCF * at(sign * 3.25, 7.5, 5.55) * rot(0, 0, -sign * 0.45),
            white
        )
    end
    part(hut, "Counter", v(7.6, 3.6, 0.35), hutCF * at(0, 3.4, 4), rgb(25, 94, 111))
    part(hut, "Shelf", v(9, 0.45, 1.4), hutCF * at(0, 1.6, 4.5), white)
    for i = -4, 4 do
        part(
            hut,
            "Awning",
            v(1, 0.33, 2.3),
            hutCF * at(i, 5.4, 5.16) * rot(0.28, 0, 0),
            if i % 2 == 0 then rgb(255, 190, 40) else white
        )
    end
    local umbrella = group("BeachClub")
    local u = at(-12, 1.45, 5) * rot(0, 0, -0.16)
    part(umbrella, "Pole", v(0.22, 5.8, 0.22), u * at(0, 2.8, 0), white)
    for i = 1, 12 do
        part(
            umbrella,
            "Canopy" .. i,
            v(3.8, 0.68, 2.05),
            u * rot(0, math.pi * i / 6, 0) * at(1.45, 5.3, 0) * rot(0, 0, -0.29),
            if i % 2 == 0 then white else coral,
            ball
        )
    end
    for i = 1, 4 do
        part(
            umbrella,
            "Towel" .. i,
            v(3, 0.15, 0.8),
            at(-12, 1.56, 5.5 + i * 0.79),
            if i % 2 == 0 then coral else white
        )
    end
    for i = 1, 34 do
        local x = rng:NextNumber(-29, 29)
        local z = if i <= 18 then rng:NextNumber(-22, -15) else rng:NextNumber(-6, 7)
        if math.abs(x) < 18 and z > -12 then
            continue
        end
        local size = rng:NextNumber(1.7, 4)
        part(
            beach,
            "Shrub" .. i,
            v(size * 1.45, size, size),
            at(x, 1, z),
            if i % 2 == 0 then rgb(63, 174, 74) else leaf,
            ball
        )
    end
    local horizon = group("Horizon")
    for i = 1, 14 do
        local x = rng:NextNumber(-155, 155)
        local d = rng:NextNumber(15, 46)
        part(horizon, "Headland" .. i, v(d, d * 0.65, d), at(x, -3, -110), rgb(96, 181, 174), ball)
        part(
            horizon,
            "Oasis" .. i,
            v(d * 0.85, d * 0.48, d * 0.85),
            at(x, d * 0.12, -110),
            rgb(125, 210, 117),
            ball
        )
    end
    for i = 1, 11 do
        local x, y, z = rng:NextNumber(-140, 140), rng:NextNumber(19, 46), rng:NextNumber(-131, -81)
        for j = -1, 1 do
            part(
                horizon,
                "Cloud" .. i,
                v(21, if j == 0 then 13 else 7, 9),
                at(x + 10 * j, y - 3 * math.abs(j), z),
                Color3.new(1, 1, 1),
                ball
            ).CastShadow =
                false
        end
    end
    local light = game:GetService("Lighting")
    light.ClockTime = 14
    light.OutdoorAmbient = rgb(131, 143, 161)
    light.Ambient = rgb(110, 134, 157)
    light.Brightness = 1.62
    local now = workspace.CurrentCamera
    if now then
        now.FieldOfView = 48
        now.CFrame = CFrame.lookAt(v(0, 11, 39), v(0, 5, -5))
    end
end
return buildScene
