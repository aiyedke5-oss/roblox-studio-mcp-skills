-- Local Blender triangle stream. EditableMesh lifetime belongs to the session.
local assets = game:GetService("AssetService")
local stream = game:GetService("HttpService"):JSONDecode(require(script.Parent.Enamel))
local F, A, V = CFrame.new, CFrame.Angles, Vector3.new
local function build(name, owned)
    local row = stream[name]
    local mesh = assert(assets:CreateEditableMesh(), "mesh memory")
    table.insert(owned, mesh)
    local v, c = {}, {}
    for i, value in row[2] do
        c[i] = mesh:AddColor(Color3.fromHex(value), 1)
    end
    local buf = game:GetService("EncodingService"):Base64Decode(buffer.fromstring(row[3]))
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
    return { part = part, center = center }
end
local function start(screen)
    local owned, bank, weapons = {}, {}, {}
    local folder = Instance.new("Folder")
    folder.Name = "Enamel"
    folder.Parent = workspace
    local closed = false
    task.spawn(function()
        for _, name in { "Blade", "Mantle", "Port0", "Starboard0", "Vertebra", "Trident", "Shrine" } do
            local ok, r = pcall(build, name, owned)
            if closed then
                for _, obj in owned do
                    obj:Destroy()
                end
                return
            end
            if ok then
                bank[name] = r
            else
                warn("Inlay", name, r)
                screen:SetAttribute("MeshError", name)
                return
            end
        end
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
    local function wardrobe(players)
        if not bank.Blade then
            return
        end
        for blade, item in weapons do
            if not blade:IsDescendantOf(workspace) then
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
                local edge = blade:FindFirstChild("Edge")
                if edge and edge.Color.R > 0.48 then
                    p.Color = edge.Color:Lerp(Color3.new(1, 1, 1), 0.47)
                end
            end
            if grip and weapons[blade] then
                for _, child in blade:GetChildren() do
                    if child:IsA("BasePart") then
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
            return bank.Trident ~= nil
        end,
        boss = boss,
        wardrobe = wardrobe,
        destroy = function()
            closed = true
            for blade in weapons do
                for _, child in blade:GetChildren() do
                    if child:IsA("BasePart") then
                        child.LocalTransparencyModifier = 0
                    end
                end
            end
            folder:Destroy()
            for i = #owned, 1, -1 do
                owned[i]:Destroy()
            end
        end,
    }
end
return start
