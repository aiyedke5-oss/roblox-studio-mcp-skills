-- The model is staged off-tree. This builder belongs to a fresh local place.
local Coast = require(script.Parent.Coast)
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local enamel, stone, wood = Enum.Material.SmoothPlastic, Enum.Material.Sandstone, Enum.Material.Wood
local pink = { "2A793D", "68BB2F", "A1DE36" }
local blue = { "176D42", "27AB54", "7ED24B" }
local lime = { "398B33", "86C83B", "BCE94F" }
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
                { -1, 2, 0, "9BE147" },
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
    slab(land, "Lagoon", 0, -5, 0, 850, 3, 850, "25C6CB", false, Enum.Material.SmoothPlastic)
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
            block(m, "Heart", F(x, 9.1, 11) * A(0.59, 0.3, 0.785), V(2.55, 2.55, 2.55), color, false, enamel)
        shrines[name] = orb
        if not grey then
            k.arch(m, F(x + s * 5, 0, 11) * A(0, pi / 2, 0), 7, 9, 3, "F2BB76", "255469")
            for i = 1, 4 do
                local cf = F(x, 1.2, 11) * A(0, i * pi / 2 + pi / 4, 0) * F(3, 0, 0)
                block(m, "Tine", cf * A(0, 0, -0.34) * F(0, 1.55, 0), V(0.84, 3.7, 0.84), "F0A736")
                block(m, "Tip", cf * F(1, 3.4, 0) * A(0, 0, 0.78), V(1, 1, 1), color, false, enamel)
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
        local mosaic = slab(stonework, "Mosaic", 0, 0.49, -16, 64, 0.06, 64, "FFF0D4")
        mosaic.Transparency = 1
        mosaic.CastShadow = false
        for _, s in { -1, 1 } do
            for i = 1, 9 do
                slab(road, "Edge", 6.3 * s, 0.16, 16 + 3 * i, 0.6, 0.3, 2.85, "E6A35C")
            end
            k.arch(road, F(s * 39, 0, 11) * A(0, pi / 2, 0), 6.7, 8.8, 2.6, "FFF0C8", "27747B")
            for _, z in { -37, -19, -4 } do
                k.tree(grove, V(s * 37, 0, z), rng:NextNumber(0.94, 1.45), if z == -19 then blue else pink)
            end
            k.tree(grove, V(s * 16, 0, 42), 0.87, lime)
            if s > 0 then
                k.tree(grove, V(24, 0, 19), 0.87, blue)
                k.tree(grove, V(38, 0, 36), 1.32, lime)
            end
            for _, z in { -52, -72 } do
                k.tree(grove, V(s * 22, 0, z), 1.9, pink)
            end
            for i = 1, 5 do
                local x, z = s * (13.9 + i * 0.07), -44 - 4 * i
                slab(stonework, "Banister", x, i * 0.4, z, 2.6, i * 0.72 + 1.86, 4.4, "226675", true)
                slab(stonework, "Fire", x, i * 0.76 + 1.24, z, 1.46, 0.85, 1.46, "FFDA78", false, enamel)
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
        block(temple, "Sol", F(0, 46, -72), V(9, 9, 9), "FFCF57", false, enamel, Enum.PartType.Ball)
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
                if i % 2 == 0 then "827986" else "A78575",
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
                    "8C7782",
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
            -- Broken rock steps and hanging vines soften the rim.
            if h > 16 then
                local side = cf * F(w * 0.22, 0, -17)
                for j = 1, 3 do
                    local ledge = side * F(-2 * j, 0, -j * 3.14) * A(0, 0.11 * j, 0)
                    local top = (h - 6) * (0.86 - j * 0.21)
                    block(
                        land,
                        "Basalt",
                        ledge * F(0, top / 2 - 3, 0),
                        V(12 - j * 1.1, top + 6, 7.25),
                        if j == 1 then "99898A" else "817487",
                        true,
                        stone
                    )
                    block(land, "Moss", ledge * F(0, top + 0.48, 0), V(12.63 - j * 1.1, 1.14, 7.69), "84C648")
                end
                for j = 1, 3 do
                    local length = math.min(h * 0.44, 4 + ((i * 7 + j * 4) % 10))
                    local vine = cf * F(j * 1.45 - 1, h - 4.17, -17.11)
                    block(
                        grove,
                        "Ivy",
                        vine * F(0, -length / 2, 0),
                        V(1.62, length, 0.76),
                        if j == 2 then "459536" else "63AA35"
                    )
                    block(
                        grove,
                        "Ivy",
                        vine * F(0.27, -length, 0) * A(0, 0.4, 0.5),
                        V(1.57, 2.48, 1.65),
                        "79BC32"
                    )
                end
            end
            if i % 2 == 0 then
                k.tree(grove, V(x, h - 4, z), 1.35, if i % 4 == 0 then pink else lime)
            end
        end
        for _, s in { -1, 1 } do
            for i = 1, 4 do
                local x, z, h = s * (36 + i * 7), -65 + i * 5, 21 + (i % 3) * 7
                slab(land, "Bluff", x, h * 0.5 - 7, z, 16, h + 4, 18, "D69A60", true, stone)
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
                local tray = base * F(i * 1.88, 3.13, 3)
                block(bazaar, "Crate", tray, V(1.82, 0.37, 2.1), "D39046")
                for a = 0, 4 do
                    local x, z = math.cos(a * pi * 0.5) * 0.53, math.sin(a * pi * 0.5) * 0.55
                    if a == 4 then
                        x, z = 0, 0
                    end
                    block(
                        bazaar,
                        "Fruit",
                        tray * F(x, if a == 4 then 0.9 else 0.35, z) * A(0.2, i + 0.1 * a, 0.54),
                        V(0.7, 0.68, 0.71),
                        ({ "FF554B", "F7B634", "86C535", "CB4898", "FF8739" })[i + 3]
                    )
                end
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
        disc(stonework, "Light", 27, 22, 29, 5, 4, "FFCE44", false, enamel)
        disc(stonework, "Roof", 27, 24.4, 29, 8, 1.2, "176576", true)
        -- A pair of timber-fronted guild houses behind the cloth stalls.
        for j = 0, 1 do
            local cf = F(-36.5, 0, 21.8 + j * 14) * A(0, pi / 2, 0)
            local function at(name, x, y, z, w, h, d, c, solid, angle)
                return block(bazaar, name, cf * F(x, y, z) * A(0, 0, angle or 0), V(w, h, d), c, solid)
            end
            at("Cottage", 0, 7.5, 0, 12.9, 15, 9, "FFDE99", true)
            at("Base", 0, 1, 0, 13.3, 2, 9.35, "95634B", true)
            for _, sign in { -1, 1 } do
                for _, z in { -4.5, 4.5 } do
                    at("Beam", sign * 6.2, 7.7, z, 0.74, 15.5, 0.8, "733831")
                end
                for i = 0, 5 do
                    at(
                        "Shingle",
                        sign * (0.67 + i * 1.25),
                        20.5 - i * 1.05,
                        0,
                        2.02,
                        0.61,
                        12,
                        (
                            if j == 1
                                then (if i % 2 == 0 then "21778B" else "239599")
                                else (if i % 2 == 0 then "237256" else "38A069")
                        ),
                        true,
                        -sign * 0.69
                    )
                end
                at("Eaves", 3.79 * sign, 17.96, 6.08, 10.31, 0.69, 0.56, "793931", false, -sign * 0.69)
                at("Ridge", 3.79 * sign, 18.37, 6.14, 10.3, 0.22, 0.61, "DE8949", false, -sign * 0.69)
                at("Shutter", sign * 3.67, 12, 4.66, 3.42, 3.87, 0.35, "753B31")
                at("Pane", sign * 3.67, 12, 4.91, 2.67, 3.13, 0.21, "FFCA4D")
                at("Frame", sign * 3.67, 12, 5.06, 0.23, 3.16, 0.12, "803D2A")
                at("Frame", sign * 3.67, 12, 5.07, 2.75, 0.21, 0.14, "803D2A")
                at("Sill", sign * 3.67, 10, 5, 4.11, 0.46, 1.02, "B6602D")
                for i = -1, 1 do
                    at(
                        "Hedge",
                        sign * 3.67 + i,
                        10.5,
                        5,
                        0.95,
                        0.7,
                        0.92,
                        if i == 0 then "92D53B" else "5C9C45"
                    )
                end
                block(
                    bazaar,
                    "Gable",
                    cf * F(sign * 3.28, 17.75, 0) * A(0, sign * -pi / 2, 0),
                    V(9, 5.55, 6.56),
                    "E9BC77",
                    false,
                    nil,
                    Enum.PartType.Wedge
                )
            end
            at("Beam", 0, 14.88, 4.64, 14.44, 0.67, 0.72, "74392A")
            at("Beam", 0, 9.35, 4.64, 14.44, 0.66, 0.72, "8D4A34")
            at("Beam", 0, 14.32, 4.74, 0.56, 11.6, 0.62, "8D4A34")
            at("Flag", 0, 13, 5.21, 2.94, 7, 0.22, if j == 0 then "78389B" else "1654A1")
            at("Border", 0, 9.58, 5.22, 3, 0.25, 0.33, "FFB332")
            at("Medal", 0, 13, 5.44, 1.63, 1.63, 0.2, "FFBF3A", false, pi / 4)
            at("Star", 0, 13, 5.57, 0.85, 0.85, 0.2, "FFF2AB", false, pi / 4)
            at("Chimney", 3.6, 19.7, -2.2, 2, 5, 2.1, "A64B32")
            at("Capstone", 3.6, 22.25, -2.2, 2.37, 0.63, 2.46, "F5AF6E")
            for _, sign in { -1, 1 } do
                at("Rail", sign * 5.11, 6.36, 13, 0.14, 1.81, 0.14, "743926")
                at("Lantern", sign * 5.11, 5.63, 13, 0.82, 1.14, 0.81, "FFBE36")
                at("LanternCap", sign * 5.11, 6.24, 13, 1.08, 0.24, 1.08, "723828")
            end
            for i = 1, 4 do
                at("Rail", 0, 1.6, 12.69, 10, 0.21, 0.24, "D08C46", false, 0).CFrame *= F(
                    0,
                    (i - 2.5) * 0.69,
                    0
                )
            end
        end
        local park = group("Gardens")
        -- Gallery, corbels, cap and alternating frames on the beacon.
        disc(park, "Gallery", 27, 20.94, 29, 10.4, 0.62, "19526B", true)
        disc(park, "Band", 27, 20.6, 29, 8.8, 0.39, "E89236", true)
        disc(park, "Rim", 27, 24.95, 29, 7, 0.4, "EFA13B", true)
        for i = 0, 11 do
            local f = F(27, 21, 29) * A(0, i * pi / 6, 0)
            block(park, "RailPost", f * F(0, 0.84, 4.78), V(0.22, 1.77, 0.22), "174462")
            block(park, "Rail", f * F(0, 1.71, 4.78), V(2.61, 0.17, 0.25), "FFCE7C")
            if i % 2 == 0 then
                block(park, "Frame", f * F(0, 1.53, 2.57), V(0.33, 3.34, 0.33), "522C32")
                block(park, "Brace", f * F(0, -1.01, 3.85) * A(0.84, 0, 0), V(0.48, 2.69, 0.42), "523633")
                block(park, "Porthole", f * F(0, -9, 4.11), V(1.49, 2.26, 0.26), "803839")
                block(park, "Pane", f * F(0, -9, 4.27), V(1.16, 1.92, 0.18), "FFDA72")
            end
        end
        for i = 0, 4 do
            disc(park, "Roof", 27, 25.33 + i * 0.49, 29, 6.1 - i * 1.23, 0.55, "157277")
        end
        slab(park, "Pole", 27, 28.87, 29, 0.21, 4.45, 0.21, "8E4C30")
        slab(park, "Flag", 28.66, 30.01, 29, 3.23, 1.92, 0.17, "EB3C3D")
        for _, p in
            {
                V(56, 0, -20),
                V(78, 0, -31),
                V(-64, 0, -16),
                V(79, 0, 46),
                V(-66, 0, 47),
                V(31, 0, 62),
                V(-48, 0, 68),
                V(-85, 0, -43),
                V(96, 0, -22),
            }
        do
            local f = F(p) * A(0, p.X * 0.74, 0)
            for j = 0, 3 do
                local cf = f * F(4 * math.cos(j * 1.6), 0, 3 * math.sin(j * 1.6)) * A(0, j * 0.42, 0)
                block(park, "Skerry", cf * F(0, -3.48, 0), V(5.26, 4.2 + j, 4.72), "8E8491", true, stone)
                block(park, "Moss", cf * F(0, -1.16 + j * 0.5, 0), V(5.36, 0.57, 4.83), "84C83F")
                local x, z = p.X + 10 * math.sin(j * 1.75), p.Z + 9 * math.cos(j * 1.75)
                disc(park, "Lily", x, -3.34, z, 2.4 + 0.43 * j, 0.19, "4BBD74")
                if j % 2 == 1 then
                    block(park, "Petal", F(x, -2.83, z) * A(0.51, j, 0.63), V(0.97, 0.97, 0.97), "FF6DA4")
                    block(park, "Heart", F(x, -2.33, z), V(0.53, 0.35, 0.53), "FFE685")
                end
            end
            for j = 1, 5 do
                block(
                    park,
                    "Reed",
                    f * F(2 + j * 0.36, 1, 0) * A(0.11 * j, 0, 0.84 - 0.29 * j),
                    V(0.52, 3 + j * 0.35, 0.61),
                    "90D132"
                )
            end
        end
        local function flowers(cf)
            for i = -1, 1 do
                local pos = cf * F(i * 0.85, 0.52 + math.abs(i) * 0.11, math.sin(i * 3.7) * 0.42)
                block(park, "Leaf", pos * A(0, i, 0.64), V(0.49, 1.24, 0.5), "58A639")
                local c = ({ "FFDB54", "FF80AE", "FFF4CC" })[i + 2]
                block(park, "Petals", pos * F(0, 0.57, 0) * A(0, i, 0.16), V(0.78, 0.35, 0.77), c)
                block(park, "Pollen", pos * F(0, 0.77, 0), V(0.34, 0.26, 0.35), "FF9D32")
            end
        end
        for _, sign in { -1, 1 } do
            for _, z in { 20, 27, 34, 41 } do
                local cf = F(8.48 * sign, 0, z)
                block(
                    park,
                    "Hedge",
                    cf * F(1.8 * sign, 0.64, 0),
                    V(2.24, 1.34, 6.96),
                    if z == 27 or z == 41 then "74B13D" else "89C941"
                )
                block(park, "Post", cf * F(0, 1, 0), V(0.63, 2.4, 0.63), "964D2B", true)
                block(park, "Cap", cf * F(0, 2.27, 0), V(0.81, 0.25, 0.81), "E7984A")
                if z ~= 41 then
                    for _, y in { 0.76, 1.63 } do
                        block(park, "Bar", cf * F(0, y, 3.5), V(0.28, 0.37, 7), "BB6934")
                    end
                end
                flowers(cf * F(1.9 * sign, 1.18, 0) * A(0, pi / 2, 0))
            end
            for _, z in { 17, 31, 43 } do
                local cf = F(8.52 * sign, 0, z)
                block(park, "Post", cf * F(0, 3, 0), V(0.55, 6, 0.55), "733429", true)
                for _, row in
                    {
                        { 0.6, 1.2, 1.2, "834632" },
                        { 5.64, 0.46, 1, "EF9436" },
                        { 6.49, 1.42, 1.15, "FFE573" },
                        { 7.31, 0.34, 1.67, "184256" },
                        { 7.6, 0.34, 1.19, "167578" },
                        { 7.94, 0.46, 0.59, "FFBC39" },
                    }
                do
                    block(park, "Lamp", cf * F(0, row[1], 0), V(row[3], row[2], row[3]), row[4])
                end
                for a = -1, 1, 2 do
                    for b = -1, 1, 2 do
                        block(park, "Stile", cf * F(a * 0.54, 6.51, b * 0.54), V(0.13, 1.57, 0.13), "66332A")
                    end
                end
            end
            for i = 0, 6 do
                local cf = F(0, 0, -16) * A(0, sign * (0.35 + i * 0.302), 0) * F(0, 0, -34.21)
                block(park, "Base", cf * F(0, 0.46, 0), V(8, 0.92, 2.8), "D99253", true)
                block(park, "Hedge", cf * F(0, 1.26, 0), V(7.37, 1.1, 2.56), "8FCD39")
                flowers(cf * F(0, 1.66, 0))
            end
            for i = 1, 10 do
                local x, z = sign * (17 + 2 * (i % 3)), -42 - 3.4 * i
                slab(
                    park,
                    "Base",
                    x,
                    i * 0.54 - 1.22,
                    z,
                    6,
                    2.5 + i * 1.06,
                    5,
                    if i % 2 == 0 then "DE9859" else "F7B862",
                    true
                )
                slab(park, "Hedge", x, i * 1.07 + 0.49, z, 6.28, 1.03, 5.4, "85C540")
                if i % 2 == 1 then
                    flowers(F(x, i * 1.07 + 1, z))
                end
            end
            for _, z in { -37, -8 } do
                local x = 31 * sign
                slab(park, "Base", x, 1, z, 4.45, 2, 4.41, "DB7F43", true)
                slab(park, "Course", x, 7, z, 3.02, 11.41, 2.98, "FFDB91", true)
                for _, y in { 2.2, 11.86, 13 } do
                    slab(park, "Cornice", x, y, z, 4.1, 0.68, 4.06, "B75836")
                end
                slab(park, "Crown", x, 13.76, z, 3.4, 0.94, 3.4, "FFAB30")
                slab(park, "Banner", x, 8, z + 1.57, 2.75, 6.74, 0.17, "AE294F")
                block(park, "Sun", F(x, 8.7, z + 1.74) * A(0, 0, 0.785), V(1.52, 1.52, 0.18), "FFD45B")
                slab(park, "Hem", x, 4.7, z + 1.6, 2.8, 0.35, 0.2, "FFC047")
            end
        end
        for _, item in root:GetDescendants() do
            if item:IsA("BasePart") then
                if item.Material == Enum.Material.Neon then
                    item.Material = enamel
                end
                if item.Name == "Span" and item.Material == wood then
                    item.Name = "Deck"
                end
                if item.Name == "Canopy" or item.Name == "Shore4" then
                    item.BottomSurface = Enum.SurfaceType.Smooth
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
    -- Group purely visual blocks by style. Never move a support, query or touch target off the server.
    local groups, decor = {}, 0
    local style = {
        Canopy = true,
        Ivy = true,
        Reed = true,
        Fruit = true,
        Petals = true,
        Pollen = true,
        Leaf = true,
        Ripple = true,
        Rivulet = true,
        Petal = true,
    }
    for _, p in root:GetDescendants() do
        if
            style[p.Name]
            and p:IsA("Part")
            and p.Shape == Enum.PartType.Block
            and not (p.CanCollide or p.CanTouch or p.CanQuery)
        then
            local id = p.Name .. "_" .. p.Color:ToHex()
            groups[id] = groups[id] or {}
            local v = p.Size
            table.insert(groups[id], string.pack("<fffffffffffffff", v.X, v.Y, v.Z, p.CFrame:GetComponents()))
            decor += 1
            p:Destroy()
        end
    end
    for id, records in groups do
        root:SetAttribute("Flora_" .. id, table.concat(records))
    end
    root:SetAttribute("Blockout", grey == true)
    root:SetAttribute("DetailCount", decor)
    root:SetAttribute("StructureCount", k.count() - decor)
    root:SetAttribute("Seed", seed)
    local light = game:GetService("Lighting")
    light.ClockTime = 14.45
    light.Brightness = 2.18
    light.Ambient = Color3.fromRGB(103, 95, 132)
    light.OutdoorAmbient = Color3.fromRGB(149, 151, 171)
    light.GlobalShadows = true
    local sky = Instance.new("Atmosphere")
    sky.Color = Color3.fromRGB(185, 232, 255)
    sky.Decay = Color3.fromRGB(111, 144, 195)
    sky.Density = 0.29
    sky.Haze = 1.9
    sky.Glare = 0.22
    sky.Parent = light
    -- Keep drawn sprite contours free of additive bloom.
    root.Parent = workspace
    return root, shrines
end
return create
