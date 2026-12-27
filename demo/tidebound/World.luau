-- The model is staged off-tree. This builder belongs to a fresh local place.
local Coast = require(script.Parent.Coast)
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local neon, stone, wood = Enum.Material.Neon, Enum.Material.Sandstone, Enum.Material.Wood
local pink = { "D14965", "F97173", "FFA088" }
local blue = { "117E83", "23B999", "82E7A8" }
local lime = { "438E55", "7CC856", "C3E865" }
local function create(seed, grey)
    local root = Instance.new("Model")
    root.Name = "Tidebound"
    local k = Coast.new(root, CFrame.identity, seed, 3200)
    local rng = Random.new(seed + 200)
    local block, span = k.block, k.span
    local function group(name)
        local m = Instance.new("Model")
        m.Name = name
        m.Parent = root
        return m
    end
    local land, road, stonework, grove = group("Reef"), group("Trails"), group("SunCourt"), group("Grove")
    local function slab(p, n, x, y, z, w, h, d, c, solid, mat)
        return block(p, n, F(x, y, z), V(w, h, d), c, solid, mat)
    end
    local function disc(p, n, x, y, z, d, h, c, solid, mat)
        return block(p, n, F(x, y, z) * A(0, 0, pi / 2), V(h, d, d), c, solid, mat, Enum.PartType.Cylinder)
    end
    local function island(x, z, w, d)
        for i, t in
            {
                { -8.4, 6, 9, "764C44" },
                { -5.1, 4, 5, "BF7548" },
                { -2.9, 3, 3, "E7AE69" },
                { -1, 2, 0, "8CD75C" },
            }
        do
            slab(
                land,
                "Shore" .. i,
                x,
                t[1],
                z,
                w + t[3],
                t[2],
                d + t[3],
                t[4],
                true,
                if i == 4 then Enum.Material.Grass else stone
            )
        end
    end
    island(0, 0, 86, 88)
    island(0, -65, 58, 42)
    slab(land, "Lagoon", 0, -5, 0, 850, 3, 850, "25C6CB", false, Enum.Material.Glass)
    slab(land, "Deep", 0, -7.5, 0, 850, 1, 850, "087EAB", false)
    slab(road, "Causeway", 0, 0.035, 23, 13, 0.18, 42, "FFD78E", true, stone)
    slab(road, "Fork", 0, 0.04, 11, 84, 0.2, 10, "F9C578", true, stone)
    for _, s in { -1, 1 } do
        island(85 * s, 11, 34, 36)
        k.bridge(road, V(42 * s, 0, 11), V(69 * s, 0, 11), 10, 2.6, 12)
        slab(road, "Apron", 77 * s, 0.02, 11, 17, 0.2, 9, "F9C578", true, stone)
    end
    for i, t in
        {
            { 64, 0.13, "B2805B" },
            { 62, 0.21, "F9DAA3" },
            { 58, 0.27, "346570" },
            { 57, 0.32, "F3C885" },
            { 52, 0.37, "F7D69F" },
            { 27, 0.42, "DBA061" },
            { 26, 0.47, "FDD699" },
        }
    do
        disc(stonework, "Dial" .. i, 0, t[2] - 0.28, -16, t[1], 0.56, t[3], true, stone)
    end
    for i = 0, 8 do
        slab(stonework, "Stair", 0, 0.37 * i, -46 - i * 2, 24, 0.76, 2.06, "E9B677", true, stone)
    end
    slab(stonework, "Terrace", 0, 1.68, -73, 35, 3.4, 20, "FFE0A6", true, stone)
    local shrines = {}
    for _, s in { -1, 1 } do
        local x, name = 85 * s, if s < 0 then "Dawn" else "Dusk"
        local m = group(name)
        local color = if s < 0 then "FF8256" else "BA8AFF"
        for i, t in { { 13, 0.4, "116278" }, { 11, 0.8, "FFD578" }, { 8, 1.2, "20516A" } } do
            disc(m, "Dais" .. i, x, t[2] - 0.2, 11, t[1], 0.4, t[3], true)
        end
        local orb =
            block(m, "Heart", F(x, 9.1, 11) * A(0.59, 0.3, 0.785), V(2.55, 2.55, 2.55), color, false, neon)
        shrines[name] = orb
        if not grey then
            k.arch(m, F(x + s * 5, 0, 11) * A(0, pi / 2, 0), 7, 9, 3, "F2BB76", "255469")
            for i = 1, 4 do
                local cf = F(x, 1.2, 11) * A(0, i * pi / 2 + pi / 4, 0) * F(3, 0, 0)
                block(m, "Tine", cf * A(0, 0, -0.34) * F(0, 1.55, 0), V(0.84, 3.7, 0.84), "F0A736")
                block(m, "Tip", cf * F(1, 3.4, 0) * A(0, 0, 0.78), V(1, 1, 1), color, false, neon)
            end
            for i = 1, 12 do
                block(
                    m,
                    "Nimbus",
                    F(x, 9.1, 11) * A(0, pi / 2, pi * i / 6) * F(0, 3.25, 0),
                    V(1.78, 0.3, 0.3),
                    "F7BC41",
                    false,
                    Enum.Material.Metal
                )
            end
            for _, z in { -2, 24 } do
                k.tree(grove, V(x + s * 8, 0, z), 1.25, if s < 0 then pink else blue)
            end
        end
    end
    if not grey then
        -- Short, staggered terraces break up the straight shoreline without narrowing the paths.
        local shore = group("Tidepools")
        for _, sign in { -1, 1 } do
            for _, center in
                {
                    F(22 * sign, 0, 44),
                    F(43 * sign, 0, -17) * A(0, sign * pi / 2, 0),
                    F(85 * sign, 0, 29),
                    F(85 * sign, 0, -7) * A(0, pi, 0),
                }
            do
                for j = -2, 2 do
                    local offset = math.cos(j * 1.7 + 0.5 * sign)
                    local cf = center * F(6 * j, 0, 1 + offset) * A(0, j * 0.17, 0)
                    block(
                        shore,
                        "Sandbar",
                        cf * F(0, -3.08, 0),
                        V(8.4, 2.18, 6 + offset),
                        "F6C579",
                        true,
                        stone
                    )
                    block(shore, "Shallows", cf * F(0, -3.46, 3.45), V(8.8, 0.26, 4.7 + offset), "54DDD4")
                    if j % 2 == 0 then
                        block(
                            shore,
                            "Skerry",
                            cf * F(0, -1.27, 0) * A(0.32, 1.6 * j, 0.13),
                            V(3.45, 2.07, 4.65),
                            "AF7356",
                            true,
                            stone
                        )
                        block(shore, "Spume", cf * F(0, -3.26, 4.4), V(4, 0.1, 0.39), "C8F4E2")
                    end
                end
            end
            -- Two fishing skiffs lie at anchor. Wedge sails, plank hull and outrigger.
            local dock = group(if sign < 0 then "Pearl" else "Perch")
            local cf = F(51 * sign, -3.25, 32) * A(0, sign * 0.53, 0)
            for _, edge in { -1, 1 } do
                block(
                    dock,
                    "Gunwale",
                    cf * F(2.6 * edge, 0.47, 0) * A(0, 0, -0.27 * edge),
                    V(0.44, 1.85, 12),
                    "A24E28",
                    false,
                    wood
                )
                block(dock, "Trim", cf * F(2.85 * edge, 1.43, 0), V(0.43, 0.26, 12), "F6A63B")
                block(
                    dock,
                    "Transom",
                    cf * F(0, 0.42, 6 * edge) * A(-0.46 * edge, 0, 0),
                    V(5.5, 1.88, 0.43),
                    "A3552B",
                    false,
                    wood
                )
            end
            block(dock, "Keel", cf, V(5.25, 0.7, 11.9), "C47A40", true, wood)
            block(dock, "Mast", cf * F(0, 7, -1.8), V(0.4, 14, 0.4), "8B482E", false, wood)
            block(dock, "Boom", cf * F(0, 2.54, 1.55), V(0.34, 0.4, 8), "8B482E", false, wood)
            block(
                dock,
                "Lateen",
                cf * F(0, 7.52, 1.65) * A(0, pi, 0),
                V(0.24, 9.72, 6.9),
                "FFF0C0",
                false,
                nil,
                Enum.PartType.Wedge
            )
            block(
                dock,
                "Jib",
                cf * F(0, 6.37, -4.03),
                V(0.24, 7.4, 4.4),
                if sign < 0 then "E94944" else "058F98",
                false,
                nil,
                Enum.PartType.Wedge
            )
            block(dock, "Streamer", cf * F(0, 13.1, -0.13), V(0.18, 1.2, 3.4), "FF6749")
        end
        -- Compass ticks and inlaid spokes, flush enough to leave feet and dashes unobstructed.
        for i = 1, 32 do
            local cf = F(0, 0.36, -16) * A(0, pi * i / 16, 0)
            block(
                stonework,
                "Tick",
                cf * F(0, 0, 27.32),
                V(if i % 4 == 0 then 1.1 else 0.32, 0.12, 2.01),
                "B67B44"
            )
            if i % 4 == 0 then
                block(stonework, "Wind", cf * F(0, 0.09, 17) * A(0, 0.785, 0), V(3, 0.14, 3), "C3814C")
                block(stonework, "Point", cf * F(0, 0.08, 21), V(0.58, 0.13, 7), "B17C58")
            end
        end
        for i = 1, 14 do
            for _, s in { -1, 1 } do
                local off = 10 + 2.4 * i
                slab(road, "Paver", s * off, 0.15, 11 + rng:NextNumber(-1, 1), 2.18, 0.07, 3.5, "FFDF9F")
                if i < 10 then
                    slab(road, "Edge", 6.3 * s, 0.16, 16 + 3 * i, 0.6, 0.3, 2.85, "E6A35C")
                end
            end
        end
        for _, s in { -1, 1 } do
            k.arch(road, F(s * 39, 0, 11) * A(0, pi / 2, 0), 6.7, 8.8, 2.6, "FFF0C8", "27747B")
            for _, z in { -37, -19, -4 } do
                k.tree(grove, V(s * 37, 0, z), rng:NextNumber(0.94, 1.45), if z == -19 then blue else pink)
            end
            for _, z in { 23, 33, 40 } do
                k.tree(
                    grove,
                    V(s * (if z == 33 then 36 else 13), 0, z),
                    rng:NextNumber(0.85, 1.32),
                    if z == 23 then pink else lime
                )
            end
            for _, z in { -52, -72 } do
                k.tree(grove, V(s * 22, 0, z), 1.9, pink)
            end
            for i = 1, 5 do
                local x, z = s * (13.9 + i * 0.07), -44 - 4 * i
                slab(stonework, "Banister", x, i * 0.4, z, 2.6, i * 0.72 + 1.86, 4.4, "226675", true)
                slab(stonework, "Fire", x, i * 0.76 + 1.24, z, 1.46, 0.85, 1.46, "FFDA78", false, neon)
            end
        end
        -- Zenith observatory, two nested gimbals set on a three-storey bell tower.
        local temple = group("Observatory")
        k.arch(temple, F(0, 3.4, -67), 10, 13, 5, "FFE2AC", "D68238")
        k.arch(temple, F(0, 3.4, -79), 10, 13, 5, "F6BA74", "B76339")
        for _, s in { -1, 1 } do
            for _, z in { -66, -79 } do
                local p = F(s * 14, 3.4, z)
                for i, t in
                    {
                        { 1, 2, 5, "BE693F" },
                        { 9, 14, 3, "F7C888" },
                        { 14, 5, 3.3, "EC8051" },
                        { 17, 2, 4, "EFA835" },
                        { 20, 5, 2.5, "216077" },
                    }
                do
                    block(temple, "Column" .. i, p * F(0, t[1], 0), V(t[3], t[2], t[3]), t[4], true)
                end
            end
            for i = 1, 3 do
                block(
                    temple,
                    "Pennant",
                    F(s * (11 + i * 1.5), 20, -64) * A(0, 0.07 * i * s, 0),
                    V(1.56, 14 - i * 2, 0.18),
                    if i == 2 then "FFB239" else "D84446"
                )
            end
        end
        for i = 0, 8 do
            slab(
                temple,
                "Pagoda",
                0,
                25 + i * 1.5,
                -72,
                42 - i * 3.7,
                1.64,
                24 - i * 2.3,
                if i == 0 or i == 8 then "F4AB3E" elseif i % 2 == 0 then "176274" else "218B8A",
                true
            )
        end
        for _, theta in { 0, 1.15 } do
            for i = 1, 24 do
                local cf = F(0, 46, -72) * A(0.24, theta, 0.4 + i * pi / 12) * F(0, 8, 0)
                block(temple, "Orbit", cf, V(2.2, 0.7, 0.74), "FFBE42", false, Enum.Material.Metal)
            end
        end
        block(temple, "Sol", F(0, 46, -72), V(9, 9, 9), "FFCF57", false, neon, Enum.PartType.Ball)
        -- Stepped headlands frame a sky gap. Water ribbons spill from the east shelf.
        for i = 0, 29 do
            local angle = i * 2 * pi / 30
            local x, z = math.sin(angle) * 136, math.cos(angle) * 122
            local h = rng:NextNumber(18, 62)
            if math.abs(x) < 31 then
                h = 12
            end
            local cf = F(x, 0, z) * A(0, angle, 0)
            local w = rng:NextNumber(29, 42)
            block(
                land,
                "Pillar",
                cf * F(0, h / 2 - 10, 0),
                V(w, h + 4, 32),
                if i % 2 == 0 then "946563" else "B87562",
                true,
                stone
            )
            block(land, "Shelf", cf * F(0, h - 8, 0), V(w + 0.4, 4.5, 33), "DC9460", true, stone)
            block(land, "Crest", cf * F(0, h - 5, 0), V(w + 1, 2, 34), "72BA59", true, Enum.Material.Grass)
            if math.abs(x) > 32 then
                local buttress = cf * F(-0.21 * w, 0, -17) * A(0, math.sin(i) * 0.41, 0)
                local lift = h * 0.56 - 6
                block(
                    land,
                    "Basalt",
                    buttress * F(0, lift / 2 - 4, 0),
                    V(w * 0.56, lift + 8, 14),
                    "995857",
                    true,
                    stone
                )
                block(
                    land,
                    "Lip",
                    buttress * F(0, lift - 0.15, 0),
                    V(w * 0.56 + 0.7, 1.8, 14.7),
                    "D4855D",
                    true,
                    stone
                )
                block(
                    land,
                    "Grass",
                    buttress * F(0, lift + 0.9, 0),
                    V(w * 0.56 + 1.1, 0.65, 15),
                    "89C84B",
                    true,
                    Enum.Material.Grass
                )
                block(
                    land,
                    "Strata",
                    cf * F(w * 0.28, h * 0.38, -16.1),
                    V(w * 0.44, 2.3, 1.28),
                    "D8936C",
                    false,
                    stone
                )
            end
            if i % 2 == 0 then
                k.tree(grove, V(x, h - 4, z), 1.35, if i % 4 == 0 then pink else lime)
            end
        end
        for _, s in { -1, 1 } do
            for i = 1, 4 do
                local x, z, h = s * (36 + i * 7), -65 + i * 5, 21 + (i % 3) * 7
                slab(land, "Bluff", x, h * 0.5 - 7, z, 16, h + 4, 18, "CE8255", true, stone)
                slab(land, "Moss", x, h - 4, z, 17, 2, 18.5, "89CB56", true, Enum.Material.Grass)
                if i == 2 or i == 4 then
                    k.tree(grove, V(x, h - 3, z), 1.3, blue)
                end
            end
        end
        local falls = group("Falls")
        slab(falls, "Rim", 63, 23.98, -40, 15, 1.1, 10, "69E9E6")
        for _, x in { 54, 72 } do
            slab(falls, "Spillway", x, 10, -37, 5, 28, 7, "B56D49", true, stone)
            slab(falls, "Verge", x, 24, -37, 5.7, 2.1, 7.65, "76C549", true, Enum.Material.Grass)
        end
        for i = 0, 6 do
            local h = 22.18 + math.cos(i) * 0.15
            slab(
                falls,
                "Cascade",
                57 + 2 * i,
                h - 21,
                -35.5 + (i % 2) * 0.2,
                2.12,
                h * 2 + 2,
                2.7,
                if i % 2 == 0 then "53DAEF" else "88ECF0",
                false,
                Enum.Material.Glass
            )
            disc(falls, "Foam", 57 + 2 * i, -3.3 + math.sin(i) * 0.24, -34, 6, 1.18, "DEFFFF", false)
            block(
                falls,
                "Spray",
                F(57 + 2 * i, -2.38, -33.65) * A(0.6, i * 0.32, 0.78),
                V(2.3, 1.7, 1.8),
                "CAFFFF"
            )
            slab(falls, "Rivulet", 57.4 + 2 * i, 11 + i % 3, -33.8, 0.27, 4 + i % 4, 0.23, "D1FAFF")
        end
        for i = 1, 65 do
            local x = rng:NextNumber(-110, 110)
            local z = rng:NextNumber(-80, 84)
            if math.abs(x) > 47 or math.abs(z) > 48 then
                slab(land, "Ripple", x, -3.43, z, rng:NextNumber(2, 9), 0.08, 0.33, "7EEBDF")
            end
        end
        -- Bazaar and lighthouse flank the arrival lane.
        local bazaar = group("Bazaar")
        for j = 0, 1 do
            local base = F(-26, 0, 22 + j * 14) * A(0, pi / 2 - 0.12, 0)
            for _, s in { -1, 1 } do
                for _, d in { -1, 1 } do
                    block(
                        bazaar,
                        "Bamboo",
                        base * F(s * 5, 3.9, d * 3.8),
                        V(0.46, 8, 0.46),
                        "814134",
                        true,
                        wood
                    )
                end
            end
            for i = -3, 3 do
                local c = if i % 2 == 0 then "FFF1C5" elseif j == 0 then "DF4354" else "249494"
                block(bazaar, "Canvas", base * F(i * 1.72, 8, 0) * A(0.23, 0, 0), V(1.74, 0.42, 10), c, true)
                block(bazaar, "Hem", base * F(i * 1.72, 6.5, 4.8), V(1.71, 1.27, 0.3), c)
            end
            block(bazaar, "Counter", base * F(0, 1.5, 3.1), V(10, 3, 2.8), "8A5039", true, wood)
            for i = -2, 2 do
                block(
                    bazaar,
                    "Ware",
                    base * F(i * 1.7, 3.7, 3) * A(0.1, i * 0.4, 0.1),
                    V(1.3, 1.6, 1.5),
                    if i % 2 == 0 then "F6B446" else "EB675D"
                )
            end
        end
        for i = 0, 5 do
            disc(
                stonework,
                "Lightwell",
                27,
                1.75 + i * 3.5,
                29,
                11 - i,
                3.55,
                if i % 2 == 0 then "FAE4AE" else "E25544",
                true
            )
        end
        disc(stonework, "Light", 27, 22, 29, 5, 4, "FFCE44", false, neon)
        disc(stonework, "Roof", 27, 24.4, 29, 8, 1.2, "176576", true)
        for i = 1, 42 do
            local x, z = rng:NextNumber(-40, 40), rng:NextNumber(-42, 43)
            if math.abs(x) > 9 and math.abs(z - 11) > 6 and V(x, 0, z + 16).Magnitude > 32 then
                for j = 1, 4 do
                    block(
                        grove,
                        "Flower",
                        F(x + j * 0.54, 0.32, z + math.sin(j)) * A(j * 0.35, j, 0.5),
                        V(0.75, 0.85, 0.78),
                        ({ "F8A43E", "FFEB9A", "5FAC5A", "F97E62" })[j]
                    )
                end
            end
        end
    else
        for _, p in root:GetDescendants() do
            if p:IsA("BasePart") then
                p.Color = Color3.fromRGB(166, 174, 186)
                p.Material = Enum.Material.SmoothPlastic
            end
        end
    end
    -- Mark foliage explicitly since off-query decorations don't appear in ray casts.
    for _, p in grove:GetChildren() do
        if p.Name == "Canopy" then
            p:AddTag("TideFoliage")
        end
    end
    root:SetAttribute("Blockout", grey == true)
    root:SetAttribute("StructureCount", k.count())
    root:SetAttribute("Seed", seed)
    local light = game:GetService("Lighting")
    light.ClockTime = 13.85
    light.Brightness = 2.55
    light.Ambient = Color3.fromRGB(103, 95, 132)
    light.OutdoorAmbient = Color3.fromRGB(149, 151, 171)
    light.GlobalShadows = true
    local sky = Instance.new("Atmosphere")
    sky.Color = Color3.fromRGB(185, 232, 255)
    sky.Decay = Color3.fromRGB(111, 144, 195)
    sky.Density = 0.36
    sky.Haze = 1.9
    sky.Glare = 0.22
    sky.Parent = light
    local bloom = Instance.new("BloomEffect")
    bloom.Intensity = 0.32
    bloom.Threshold = 1.28
    bloom.Size = 23
    bloom.Parent = light
    root.Parent = workspace
    return root, shrines
end
return create
