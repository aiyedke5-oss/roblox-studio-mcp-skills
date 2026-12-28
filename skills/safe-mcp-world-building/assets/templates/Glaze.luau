-- Shared, seamless relief maps. Coordinates are tile-local, never camera-relative.
local assets = game:GetService("AssetService")
local N = Enum.NormalId
local sides = { N.Front, N.Back, N.Right, N.Left }
local function paint(n, pixel)
    local buf = buffer.create(n * n * 4)
    local start = os.clock()
    for y = 0, n - 1 do
        for x = 0, n - 1 do
            local r, g, b, a = pixel((x + 0.5) / n, (y + 0.5) / n)
            local i = 4 * (x + y * n)
            buffer.writeu8(buf, i, math.clamp(r, 0, 255))
            buffer.writeu8(buf, i + 1, math.clamp(g or r, 0, 255))
            buffer.writeu8(buf, i + 2, math.clamp(b or r, 0, 255))
            buffer.writeu8(buf, i + 3, a or 255)
        end
        if os.clock() - start > 0.004 then
            task.wait()
            start = os.clock()
        end
    end
    local img = assert(assets:CreateEditableImage({ Size = Vector2.new(n, n) }), "image budget")
    img:WritePixelsBuffer(Vector2.zero, img.Size, buf)
    return img
end
local sin, cos, abs, floor = math.sin, math.cos, math.abs, math.floor
local tau = math.pi * 2
local function hash(x, y)
    return sin(x * 31.95 + y * 78.28 + 3) * 2419.13 % 1
end
local function relief(u, v)
    local a, b = u % 1 - 0.5, v % 1 - 0.5
    local d = math.max(abs(a), abs(b)) + 0.12 * math.min(abs(a), abs(b))
    if d < 0.249 then
        return 8
    end
    if d < 0.31 then
        return if a + b < 0 then 30 else -39
    end
    return 0
end
local function tiles(u, v)
    local y = v * 6
    local x = u * 4 + 0.5 * (floor(y) % 2)
    local dx, dy = x % 1, y % 1
    local a, b = math.min(dx, 1 - dx) * 1.5, math.min(dy, 1 - dy)
    local bevel = math.min(a, b, (a + b) * 0.77 - 0.042)
    local q = 222 + 29 * hash(floor(x) % 4, floor(y)) + math.noise(u * 23, v * 23) * 12
    if bevel < 0.022 then
        return 165
    end
    if bevel < 0.065 then
        q += if (a < b and dx < 0.5) or (b <= a and dy < 0.5) then 35 else -29
    end
    return q + relief(u * 12, v * 12) * 0.49
end
local function lawn(u, v)
    local x, y = floor(u * 24), floor(v * 24)
    local a = hash(x, y)
    local q = 219
        + math.noise(x / 4, y / 4) * 26
        + hash(floor(x / 6), floor(y / 6)) * 17
        + relief(u * 12, v * 12) * 0.85
    if a < 0.052 then
        q -= 17
    elseif a > 0.95 then
        q += 15
    end
    return q, q, q * 0.88
end
local function sea(u, v)
    local x, y = 6 * u + 0.16 * cos(3 * tau * v) + 0.12 * sin(2 * tau * u), 6 * v + 0.16 * sin(3 * tau * u)
    local near, nextD = 9, 9
    for i = floor(x) - 1, floor(x) + 1 do
        for j = floor(y) - 1, floor(y) + 1 do
            local d = (i + 0.12 + 0.76 * hash(i % 6, j % 6) - x) ^ 2
                + (j + 0.12 + 0.76 * hash(j % 6, i % 6) - y) ^ 2
            if d < near then
                nextD, near = near, d
            elseif d < nextD then
                nextD = d
            end
        end
    end
    local t = sin(tau * (u * 2 + v)) * 9 + cos(tau * (v * 3 - u)) * 7
    local e = math.max(0, 1 - (nextD - near) * 10) ^ 2
    return 16 + e * 88 + t, 165 + e * 57 + t, 190 + e * 46 + t
end
local function grain(u, v)
    local x = u * 5
    local a = sin(v * tau) * 0.13 + sin(v * 3 * tau) * 0.037
    local q = 224 + hash(floor(x), 1) * 26 - 20 * abs(sin((x + a) * tau * 2)) ^ 6
    return if x % 1 < 0.036 then 137 elseif x % 1 < 0.08 then 254 else q
end
local function rose(u, v)
    local x, y = u - 0.5, v - 0.5
    local r = (x * x + y * y) ^ 0.5 * 2
    if r > 1 then
        return 0, 0, 0, 0
    end
    local a = math.atan2(y, x) / tau + 1
    local p = abs((a * 16 + 0.5) % 1 - 0.5) * 2
    local t = abs((a * 8 + 0.5) % 1 - 0.5) * 2
    local h = (a * 16 + 0.5) % 1 < 0.5
    local l = tiles(u * 4, v * 4) / 242
    local function pigment(red, g, b)
        return red * l, g * l, b * l
    end
    if r > 0.982 or (r > 0.847 and r < 0.86) or (r > 0.804 and r < 0.819) then
        return pigment(42, 80, 91)
    end
    if r > 0.853 then
        if r > 0.963 or r < 0.87 then
            return pigment(247, 175, 71)
        end
        if abs(r - 0.916) * 22 + p * 1.4 < 0.84 then
            return pigment(255, 219, 123)
        end
        return pigment(35, 111, 125)
    end
    if r < 0.163 then
        if r < 0.11 then
            return pigment(249, 186, 61)
        elseif r < 0.131 then
            return pigment(255, 235, 164)
        end
        return pigment(145, 65, 44)
    end
    if r < 0.294 then
        return pigment(243, 173, 62)
    end
    if r < 0.367 then
        if r < 0.31 or r > 0.35 then
            return pigment(153, 68, 48)
        end
        return pigment(255, 218, 139)
    end
    if r + p * 0.28 < 0.61 then
        return pigment(213, 112, 61)
    end
    if r + t * 0.72 < 0.789 then
        if r + t * 0.72 > 0.741 then
            return pigment(144, 65, 45)
        end
        if h then
            return pigment(241, 159, 57)
        end
        return pigment(186, 76, 45)
    end
    if abs(r - 0.715) * 22 + abs(t - 0.98) * 6 < 0.88 then
        return pigment(33, 135, 134)
    end
    return pigment(252, 215, 157)
end
local groups = {
    paving = "Causeway Fork Apron Stair Terrace Course Cottage Base CourseTop",
    stone = "Pillar Shelf Basalt Lip Bluff Sandbar Shore2 Shore3 Spillway",
    turf = "Shore4 Verge Moss Grass Crest Hedge",
    leaf = "Canopy",
    timber = "Counter Pier Deck Post Shutter Crate",
    water = "Lagoon",
    seal = "Mosaic",
    roof = "Shingle",
}
local types = {}
for group, names in groups do
    for name in string.gmatch(names, "%S+") do
        types[name] = group
    end
end
return function(screen)
    local maps, marked = {}, {}
    local dead, connection, leaving, changed = false, nil, nil, nil
    local localArt = Instance.new("Folder")
    localArt.Name = "Flora"
    local batches = {}
    local function grow(world, id)
        local name, hex = id:match("^Flora_(%a+)_(%x%x%x%x%x%x)$")
        if not name then
            return
        end
        if batches[id] then
            batches[id]:Destroy()
            batches[id] = nil
        end
        local data = world:GetAttribute(id)
        if type(data) ~= "string" or #data % 60 ~= 0 then
            return
        end
        local plants = Instance.new("Folder")
        plants.Name = id
        batches[id] = plants
        for offset = 1, #data, 60 do
            local row = { string.unpack("<fffffffffffffff", data, offset) }
            local p = Instance.new("Part")
            p.Name = name
            p.Color = Color3.fromHex(hex)
            p.Anchored = true
            p.CanCollide = false
            p.CanQuery = false
            p.CanTouch = false
            p.Size = Vector3.new(row[1], row[2], row[3])
            p.CastShadow = p.Size.Magnitude > 1.8
            p.CFrame = CFrame.new(table.unpack(row, 4, 15))
            p.Material = Enum.Material.SmoothPlastic
            if name == "Canopy" then
                p:AddTag("TideFoliage")
                p.Material = Enum.Material.Plastic
                p.TopSurface = Enum.SurfaceType.Studs
            end
            p.Parent = plants
        end
        plants.Parent = localArt
    end
    local function apply(p)
        local key = types[p.Name]
        if not key or not p:IsA("BasePart") or marked[p] then
            return
        end
        local map = maps[key]
        if not map then
            return
        end
        local function project(face, size, color, opacity)
            local layer = Instance.new("Texture")
            layer.Name = "Glaze"
            layer.Face = face
            layer.StudsPerTileU = size
            layer.StudsPerTileV = size
            layer.ColorMapContent = Content.fromObject(map)
            layer.Transparency = opacity or 0
            layer.Color3 = color or p.Color
            layer.Parent = p
            table.insert(marked[p], layer)
        end
        marked[p] = {}
        if key == "seal" then
            project(N.Top, 64, Color3.new(1, 1, 1))
        elseif key == "water" then
            project(N.Top, 30, Color3.new(1, 1, 1))
        elseif key == "turf" then
            project(N.Top, 14)
        elseif key == "leaf" then
            project(N.Top, 10, nil, 0.31)
            if p.Size.Y > 1.25 and p.Size.X > 3 then
                for _, face in sides do
                    project(face, 10, nil, 0.37)
                end
            end
        elseif key == "stone" then
            for _, face in sides do
                project(face, 18, nil, 0.26)
            end
            project(N.Top, 16, nil, 0.25)
        elseif key == "timber" then
            for _, face in sides do
                project(face, 6, nil, 0.14)
            end
            project(N.Top, 6)
        elseif key == "roof" then
            project(N.Top, 7)
        else
            project(N.Top, 10)
            if p.Size.Y > 1 then
                for _, face in sides do
                    project(face, 9)
                end
            end
        end
    end
    task.spawn(function()
        local world = workspace:WaitForChild("Tidebound", 30)
        if not world or dead then
            return
        end
        localArt.Parent = world
        changed = world.AttributeChanged:Connect(function(id)
            grow(world, id)
        end)
        for id in world:GetAttributes() do
            grow(world, id)
        end
        screen:SetAttribute("LocalBlocks", #localArt:GetDescendants() - #localArt:GetChildren())
        if world:GetAttribute("Blockout") then
            return
        end
        connection = world.DescendantAdded:Connect(apply)
        leaving = world.DescendantRemoving:Connect(function(part)
            if marked[part] then
                local layers = marked[part]
                marked[part] = nil
                task.defer(function()
                    for _, layer in layers do
                        layer:Destroy()
                    end
                end)
            end
        end)
        local function batch(key, n, fn, alias)
            if dead then
                return
            end
            local ok, img = pcall(paint, n, fn)
            if not ok then
                screen:SetAttribute("MissingMap", key)
                return
            end
            if dead then
                img:Destroy()
                return
            end
            maps[key] = img
            for _, a in alias or {} do
                maps[a] = img
            end
            for _, p in world:GetDescendants() do
                if maps[types[p.Name]] == img then
                    apply(p)
                end
            end
            screen:SetAttribute("Paint_" .. key, true)
        end
        batch("paving", 192, tiles, { "stone", "roof" })
        batch("turf", 192, lawn, { "leaf" })
        batch("timber", 128, grain)
        batch("water", 192, sea)
        batch("seal", 512, rose)
    end)
    return function()
        dead = true
        if changed then
            changed:Disconnect()
        end
        localArt:Destroy()
        if connection then
            connection:Disconnect()
            leaving:Disconnect()
        end
        for _, layers in marked do
            for _, v in layers do
                v:Destroy()
            end
        end
        for _, img in maps do
            img:Destroy()
        end
        table.clear(marked)
    end
end
