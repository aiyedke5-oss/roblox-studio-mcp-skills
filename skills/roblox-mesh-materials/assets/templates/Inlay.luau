-- Local Blender triangle stream. EditableMesh lifetime belongs to the session.
local assets = game:GetService("AssetService")
local F, A, V = CFrame.new, CFrame.Angles, Vector3.new
local defaults = { "Blade", "Mantle", "Port0", "Starboard0", "Vertebra", "Trident", "Shrine" }

local function dispose(owned)
    for i = #owned, 1, -1 do
        owned[i]:Destroy()
    end
    table.clear(owned)
end

-- Validate the complete entry before reserving EditableMesh memory. The Blender
-- exporter writes six bytes per position and seven per indexed palette triangle.
local function decode(row, budget)
    assert(type(row) == "table", "missing entry")
    local count, colors, packed = row[1], row[2], row[3]
    assert(
        type(count) == "number" and count % 1 == 0 and count >= 3 and count <= 60000,
        "invalid vertex count"
    )
    assert(type(colors) == "table" and #colors >= 1 and #colors <= 256, "invalid palette")
    local palette = {}
    for j = 1, #colors do
        palette[j] = Color3.fromHex(colors[j])
    end
    local offset = count * 6
    assert(
        type(packed) == "string" and #packed <= 4 * math.ceil((offset + 7 * budget) / 3),
        "oversized entry"
    )
    local buf = game:GetService("EncodingService"):Base64Decode(buffer.fromstring(packed))
    local faces = (buffer.len(buf) - offset) / 7
    assert(faces % 1 == 0 and faces >= 1 and faces <= budget, "invalid triangle stream")
    local function position(index)
        local at = index * 6
        return buffer.readi16(buf, at), buffer.readi16(buf, at + 2), buffer.readi16(buf, at + 4)
    end
    for i = offset, buffer.len(buf) - 1, 7 do
        local a, b, c = buffer.readu16(buf, i), buffer.readu16(buf, i + 2), buffer.readu16(buf, i + 4)
        assert(math.max(a, b, c) < count and a ~= b and a ~= c and b ~= c, "invalid triangle indices")
        assert(buffer.readu8(buf, i + 6) < #palette, "invalid palette index")
        -- Use integer design coordinates before conversion to float vectors.
        local x, y, z = position(a)
        local bx, by, bz = position(b)
        local cx, cy, cz = position(c)
        local u, v, w = bx - x, by - y, bz - z
        local r, s, t = cx - x, cy - y, cz - z
        assert(v * t ~= w * s or w * r ~= u * t or u * s ~= v * r, "degenerate triangle")
    end
    return buf, palette, faces
end

local function build(name, row, owned, budget)
    local buf, palette, faces = decode(row, budget)
    local mesh = assert(assets:CreateEditableMesh(), "mesh memory")
    table.insert(owned, mesh)
    local v, c = {}, {}
    for i, value in palette do
        c[i] = mesh:AddColor(value, 1)
    end
    local i = 0
    for j = 1, row[1] do
        v[j] = mesh:AddVertex(
            V(buffer.readi16(buf, i), buffer.readi16(buf, i + 2), buffer.readi16(buf, i + 4)) / 2048
        )
        i += 6
    end
    local center = mesh:GetCenter()
    for _, id in v do
        mesh:SetPosition(id, mesh:GetPosition(id) - center)
    end
    while i < buffer.len(buf) do
        local t = mesh:AddTriangle(
            v[1 + buffer.readu16(buf, i)],
            v[1 + buffer.readu16(buf, i + 2)],
            v[1 + buffer.readu16(buf, i + 4)]
        )
        local pigment = c[1 + buffer.readu8(buf, i + 6)]
        mesh:SetFaceColors(t, { pigment, pigment, pigment })
        local normal = mesh:AddNormal()
        mesh:SetFaceNormals(t, { normal, normal, normal })
        i += 7
    end
    mesh:RemoveUnused()
    local part = assets:CreateMeshPartAsync(
        Content.fromObject(mesh),
        { CollisionFidelity = Enum.CollisionFidelity.Box }
    )
    table.insert(owned, part)
    part.Name = name
    part.Material = Enum.Material.SmoothPlastic
    part.Color = Color3.new(1, 1, 1)
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Anchored = true
    part.Massless = true
    return { part = part, center = center, triangles = faces, vertices = row[1] }
end

local function start(screen, options)
    local custom = options ~= nil and (options.entries ~= nil or options.names ~= nil)
    options = options or {}
    local stream = options.entries or game:GetService("HttpService"):JSONDecode(require(script.Parent.Enamel))
    local names = table.clone(options.names or defaults)
    local budget = options.maxTriangles or 20000
    assert(budget % 1 == 0 and budget >= 1 and budget <= 20000, "invalid per-mesh budget")
    assert(type(stream) == "table" and #names > 0, "empty selection")
    local seen = {}
    for i, name in names do
        assert(type(i) == "number" and i % 1 == 0 and i >= 1 and i <= #names, "invalid selection index")
        assert(type(name) == "string" and #name > 0 and not seen[name], "invalid or repeated entry")
        seen[name] = true
    end
    for i = 1, #names do
        assert(names[i], "sparse selection")
    end
    local owned, bank, weapons = {}, {}, {}
    local original = {}
    screen:SetAttribute("MeshError", nil)
    screen:SetAttribute("Inlay", nil)
    local folder = Instance.new("Folder")
    folder.Name = "Enamel"
    folder.Parent = workspace
    local closed, ready = false, false
    local failure
    task.spawn(function()
        -- Keep pending allocations private until every selected bake has returned.
        local pending, entries = {}, {}
        for _, name in names do
            local ok, r = pcall(build, name, stream[name], pending, budget)
            if closed or not ok then
                dispose(pending)
                if not closed then
                    failure = name .. ": " .. tostring(r)
                    warn("Inlay", name, r)
                    screen:SetAttribute("MeshError", name)
                end
                return
            end
            entries[name] = r
        end
        owned, bank = pending, entries
        ready = true
        screen:SetAttribute("Inlay", true)
    end)
    local function prop(name, parent, scale)
        local src = bank[name]
        local m = src.part:Clone()
        local center = src.center * (scale or 1)
        m.Size *= scale or 1
        m.Parent = parent
        return function(cf)
            m.CFrame = cf * F(center)
        end, m
    end
    -- Generic placement uses the authored origin and keeps ownership in this session.
    local function place(name, frame, scale)
        assert(ready and not closed and bank[name], "asset unavailable")
        assert(typeof(frame) == "CFrame", "expected a local origin CFrame")
        scale = scale or 1
        assert(type(scale) == "number" and scale > 0 and scale < math.huge, "invalid scale")
        local draw, part = prop(name, folder, scale)
        draw(frame)
        return part, draw
    end
    local function restore(blade)
        for child, previous in original[blade] or {} do
            if child.Parent and child.LocalTransparencyModifier == 1 then
                child.LocalTransparencyModifier = previous
            end
        end
        original[blade] = nil
    end
    local function wardrobe(players)
        if custom or closed or not bank.Blade then
            return
        end
        for blade, item in weapons do
            if not blade:IsDescendantOf(workspace) then
                restore(blade)
                item:Destroy()
                weapons[blade] = nil
            end
        end
        for _, player in players do
            local rig = player.Character
            local blade = rig and rig:FindFirstChild("Glaive")
            local grip = blade and blade:FindFirstChild("Grip")
            if grip and not weapons[blade] then
                local _, p = prop("Blade", folder)
                p.CFrame = grip.CFrame * F(bank.Blade.center)
                p.Anchored = false
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = grip
                weld.Part1 = p
                weld.Parent = p
                weapons[blade] = p
                original[blade] = {}
                local edge = blade:FindFirstChild("Edge")
                if edge and edge.Color.R > 0.48 then
                    p.Color = edge.Color:Lerp(Color3.new(1, 1, 1), 0.47)
                end
            end
            if grip and weapons[blade] then
                for _, child in blade:GetChildren() do
                    if child:IsA("BasePart") then
                        if original[blade][child] == nil then
                            original[blade][child] = child.LocalTransparencyModifier
                        end
                        child.LocalTransparencyModifier = 1
                    end
                end
            end
        end
        if bank.Shrine and not folder:FindFirstChild("Shrine") then
            for _, x in { -39, 39 } do
                for _, sign in { -1, 1 } do
                    local place, m = prop("Trident", folder, 1.16)
                    m.Name = "TideHorn"
                    place(F(x, 14.12, 11 + 5.5 * sign) * A(-math.pi / 2, 0, 0))
                end
            end
            screen:SetAttribute("Horns", true)
            for _, x in { -85, 85 } do
                local place = prop("Shrine", folder, 1.27)
                place(F(x, 6.33, 11))
            end
        end
    end
    local function boss(proxy)
        assert(ready and not closed and not custom, "boss requires the default kit")
        local model = Instance.new("Model")
        model.Name = "Sunken Regent"
        model.Parent = folder
        local mantle = prop("Mantle", model)
        local fins, tail = {}, {}
        for i, name in { "Port", "Starboard" } do
            fins[2 * i - 3] = prop(name .. "0", model)
        end
        for i = 1, 7 do
            tail[i] = prop("Vertebra", model, V(1.1 - 0.097 * i, 1.1 - 0.097 * i, 1))
        end
        local lance = prop("Trident", model)
        local function update(t)
            local state = proxy:GetAttribute("State")
            local charge = state == "wind"
            local pose = proxy.CFrame
                * F(0, if state == "dead" then -35 else 0.31 * math.sin(t * 2.4), 0)
                * A(
                    if charge then 0.31 elseif state == "stunned" then -0.38 else -0.04,
                    0,
                    0.073 * math.sin(t * 1.5)
                )
            mantle(pose)
            for sign, pair in fins do
                local base = pose
                    * F(sign * 2.25, 0, 0)
                    * A(0, 0, sign * (if charge then 0.72 else 0.24 * math.sin(t * 3.8) + 0.14))
                pair(base * A(0.105 * math.sin(t * 3.8 - 1.31), 0, sign * 0.12 * math.sin(t * 3.8 - 1.31)))
            end
            local prev = pose * F(0, 0, 2.45)
            for i, draw in tail do
                local cf = prev * A(-0.08, 0.23 * math.sin(t * 3 - i * 0.6), 0)
                draw(cf)
                prev = cf * F(0, 0, 1.76)
            end
            lance(prev)
        end
        return update, function()
            model:Destroy()
        end
    end
    return {
        ready = function()
            return ready and not closed
        end,
        errorMessage = function()
            return failure
        end,
        info = function(name)
            local row = bank[name]
            if not row or closed then
                return nil
            end
            return { vertices = row.vertices, triangles = row.triangles, center = row.center }
        end,
        place = place,
        boss = boss,
        wardrobe = wardrobe,
        destroy = function()
            if closed then
                return
            end
            closed = true
            for blade in weapons do
                restore(blade)
            end
            folder:Destroy()
            dispose(owned)
            table.clear(bank)
            table.clear(weapons)
            if ready then
                screen:SetAttribute("Inlay", nil)
            end
        end,
    }
end
return start
