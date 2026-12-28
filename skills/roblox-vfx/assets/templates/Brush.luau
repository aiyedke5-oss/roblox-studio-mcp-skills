-- Sprite-only VFX. VFX Studio / Textures / Flipbook / Replace into a scratch emitter.
-- IDs reference Studio assets. No texture data or plugin source is distributed.
local art = {
    sweep = { 13494555104, 2 },
    cut = { 13494325768, 4 },
    scythe = { 128480930120243, 4, 512 },
    spray = { 86803327592449, 4 },
    breaker = { 131917326401050, 2 },
    dust = { 11632052078, 8 },
    burst = { 79892343422574, 8 },
    curl = { 13494950328, 4 },
    seal = { 14995139783, 4 },
    foam = { 13504388478, 4 },
}
local V, F, C = Vector3.new, CFrame.new, Color3.fromHex
local milk, aqua, ink, sun, coral, sky = "FFF6CB", "35E5E7", "102050", "FFBB3E", "FF5268", "3275E4"
local function recipe(kind, combo, lead)
    local layers = {}
    local function draw(at, key, size, life, angle, color, finish, x, y, z, speed)
        table.insert(layers, {
            at = at,
            key = key,
            size = size,
            life = life,
            angle = angle,
            color = color,
            finish = finish,
            offset = V(x or 0, y or 0, z or 0),

            speed = speed or 0,
        })
    end
    if kind == "Slash" then
        local a = ({ -26, 132, -79 })[combo] or -26
        local flip = if combo == 2 then -1 else 1
        local t = lead
        draw(t - 0.052, "scythe", 6, 0.145, a - 22, ink, sky, flip * 1.4, 0.6, -1)
        draw(t - 0.026, "sweep", 10, 0.23, a, ink, ink, 0.2, 0.45, -2.1)
        draw(t, "sweep", 9.2, 0.212, a + 5, if combo == 3 then sun else aqua, sky, 0, 0.55, -2.2)
        draw(t + 0.021, "sweep", 7.9, 0.166, a + 10, milk, aqua, -0.14, 0.67, -2.25)
        draw(t + 0.045, "cut", 6, 0.19, a - 46, milk, sky, -flip * 0.75, 0.2, -2.5)
        draw(t + 0.103, "spray", 4.4, 0.27, a, aqua, sky, -flip * 2.2, 0.5, -2.4, 5)
    elseif kind == "Dash" then
        draw(0, "sweep", 6, 0.24, -23, milk, sky, 0, -1.7, 0)
        for i = 0, 3 do
            draw(
                lead + i * 0.029,
                "cut",
                5,
                0.22,
                46 + i * 5,
                if i % 2 == 0 then ink else aqua,
                sky,
                0,
                0,
                -i * 3.2
            )
            draw(lead + 0.014 + i * 0.029, "dust", 2.4, 0.32, 16, milk, "96C6FF", 0, -2.16, -i * 3.2)
        end
    elseif kind == "Wave" then
        draw(0.014, "seal", 4, 0.31, 4, sky, ink, 1, 0.6, -1)
        draw(0.09, "curl", 6, 0.26, 82, aqua, milk, 1, 0.6, -1)
        for i = 0, 4 do
            local t = lead + i * 0.141
            draw(t, "sweep", 9.5, 0.26, i * 19, sky, aqua)
            draw(t + 0.014, "sweep", 8.5, 0.23, i * 19 + 6, milk, aqua)
            draw(t + 0.06, "spray", 4.3, 0.25, 17, milk, sky, 0, -1.4, 0, 6)
        end
    elseif kind == "Guard" then
        draw(0, "sweep", 7.2, 0.39, 70, ink, sun, 0, 0.1, -0.9)
        draw(0.015, "sweep", 6.6, 0.37, 76, sun, milk, 0, 0.1, -0.9)
        draw(0.034, "sweep", 6.9, 0.36, 250, milk, sun, 0, 0.1, -0.9)
        draw(0, "seal", 8, 0.86, 5, ink, coral, 0, 0.1, -1.4)
        draw(0.023, "seal", 7.5, 0.82, 7, sun, milk, 0, 0.1, -1.32)
        draw(0.12, "curl", 6, 0.63, 10, sun, coral, 0, 0.1, -1.22)
        draw(0.028, "curl", 6, 0.42, 46, milk, sun, 0, 0.1, -1.5)
        draw(0.64, "scythe", 5, 0.29, 171, sun, coral, 0, 0.1, -1.6)
    elseif kind == "Nova" or kind == "Victory" then
        local fire = kind == "Nova"
        local a = if fire then coral else aqua
        local t = if fire then 0.95 else 0.14
        draw(0, "seal", 10, t, 10, ink, a)
        draw(t - 0.12, "curl", 12, 0.29, -30, sun, milk)
        draw(t, "burst", 17, 0.36, 0, milk, a)
        for i = 1, 8 do
            local k = i * math.pi / 4
            draw(t + 0.024 * i, "foam", 7, 0.33, -45 * i, a, sun, math.cos(k) * 8, 0, math.sin(k) * 8)
            draw(t + 0.018 * i, "dust", 4, 0.42, -27, milk, a, math.cos(k) * 13, -2.3, math.sin(k) * 13)
        end
    else
        local c = if kind == "Recoil" then coral elseif kind == "Light" then aqua else sun
        local size = if kind == "Hit" then 8 else 5
        draw(0, "cut", size, 0.16, 22, ink, coral)
        draw(0.018, "burst", size * 1.19, 0.25, -12, milk, c)
        draw(0.039, "cut", size * 0.91, 0.16, 99, c, milk)
        draw(0.071, "breaker", size * 0.49, 0.32, 41, c, sky, 0, 0, 0, 7)
        draw(0.094, "spray", size * 0.48, 0.32, -41, milk, c, 0, 0, 0, 9)
    end
    return layers
end
local function new(parent, budget, compact, clips)
    local folder = Instance.new("Folder")
    folder.Name = "Brush"
    folder.Parent = parent
    local pool, live = {}, {}
    local cap = if compact then 30 else 66
    local reserve = budget(10, cap).reserve
    local total, peak, used, rejected = 0, 0, 0, 0
    local function borrow()
        local item = table.remove(pool)
        if item then
            return item
        end
        local a = Instance.new("Attachment")
        a.Name = "Ink"
        local bill = Instance.new("BillboardGui")
        bill.Name = "Sheet"
        bill.LightInfluence = 0
        bill.Enabled = false
        bill.ClipsDescendants = false
        bill.Parent = a
        local e = Instance.new("ImageLabel")
        e.BackgroundTransparency = 1
        e.AnchorPoint = Vector2.new(0.5, 0.5)
        e.Position = UDim2.fromScale(0.5, 0.5)
        e.Size = UDim2.fromScale(0.85, 0.85)
        e.Parent = bill
        total += 1
        return { a = a, e = e, bill = bill }
    end
    local pages = {}
    for _, spec in art do
        table.insert(pages, "rbxassetid://" .. spec[1])
    end
    task.spawn(function()
        pcall(function()
            game:GetService("ContentProvider"):PreloadAsync(pages)
        end)
    end)
    -- Flat hazard footprint. Radius is server-defined and never culled for a local combatant.
    local plate = Instance.new("Part")
    plate.Name = "Telegraph"
    plate.Transparency = 1
    plate.Anchored = true
    plate.Size = V(34, 0.02, 34)
    plate.CanCollide = false
    plate.CanTouch = false
    plate.CanQuery = false
    plate.CastShadow = false
    plate.Parent = folder
    local face = Instance.new("SurfaceGui")
    face.Face = Enum.NormalId.Top
    face.CanvasSize = Vector2.new(512, 512)
    face.LightInfluence = 0
    face.Enabled = false
    face.Parent = plate
    local ring = Instance.new("Frame")
    ring.Size = UDim2.fromScale(0.98, 0.98)
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.Position = UDim2.fromScale(0.5, 0.5)
    ring.BackgroundColor3 = C(coral)
    ring.BackgroundTransparency = 0.76
    ring.Parent = face
    Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
    local rim = Instance.new("UIStroke")
    rim.Color = C(coral)
    rim.Thickness = 6
    rim.Parent = ring
    local timer = ring:Clone()
    timer.BackgroundTransparency = 1
    timer.UIStroke.Color = C(sun)
    timer.Parent = face
    local warning
    local function retire(i)
        local cue = table.remove(live, i)
        for _, item in cue.items do
            item.bill.Enabled = false
            item.a.Parent = nil
            table.insert(pool, item)
            used -= 1
        end
        cue.release()
    end
    local function emit(id, kind, cf, stamp, combo, subject)
        if kind == "Cancel" then
            if id == 0 then
                warning = nil
                face.Enabled = false
            end
            for i = #live, 1, -1 do
                if live[i].id == id then
                    retire(i)
                end
            end
            return
        end
        if kind == "Nova" then
            warning = stamp
            plate.CFrame = F(cf.X, 0.78, cf.Z)
        end
        local cam = workspace.CurrentCamera
        if not cam or (cf.Position - cam.CFrame.Position).Magnitude > (if compact then 100 else 155) then
            rejected += 1
            return
        end
        local key = if kind == "Slash" then "Slash" .. math.clamp(combo or 1, 1, 3) else kind
        local lead = if clips[key] then clips[key].events.Open / 100 else 0
        local plan = recipe(kind, combo, lead)
        local max = math.min(#plan, if compact then 8 else 18)
        local count, release = reserve(max)
        if not release then
            rejected += 1
            return
        end
        local cue = {
            id = id,
            kind = kind,
            cf = cf,
            subject = subject,
            stamp = stamp,
            items = {},
            release = release,
            ttl = 0,
            lead = lead,
        }
        for i = 1, count do
            local k = if max < #plan then math.floor((i - 1) * #plan / max) + 1 else i
            local row = plan[k]
            local obj = borrow()
            obj.row = row
            obj.started = false
            cue.ttl = math.max(cue.ttl, row.at + row.life)
            table.insert(cue.items, obj)
            used += 1
        end
        table.insert(live, cue)
        peak = math.max(peak, used)
    end
    local function step(now, reduced)
        if warning then
            local u = (now - warning) / 0.95
            face.Enabled = u >= 0 and u < 1.25
            timer.Size = UDim2.fromScale(0.98 * math.clamp(u, 0, 1), 0.98 * math.clamp(u, 0, 1))
            if u >= 1.25 then
                warning = nil
            end
        end
        for i = #live, 1, -1 do
            local cue = live[i]
            local t = now - cue.stamp
            if t >= cue.ttl then
                retire(i)
                continue
            end
            local cf = cue.cf
            if cue.kind == "Wave" then
                cf *= F(0, 0, -math.clamp((t - cue.lead) * 65, 0, 52))
            elseif cue.subject and cue.subject.Parent and (cue.kind == "Slash" or cue.kind == "Guard") then
                cf = F(cue.subject.Position) * cf.Rotation
            end
            for j, obj in cue.items do
                local row = obj.row
                local age = t - row.at
                local bill, e = obj.bill, obj.e
                if age < 0 or age >= row.life or (reduced and j > 3) then
                    bill.Enabled = false
                    continue
                end
                local spec = art[row.key]
                local u = age / row.life
                local grid = spec[2]
                local cell = (spec[3] or 1024) / grid
                if not obj.started then
                    obj.started = true
                    obj.a.Parent = workspace.Terrain
                    e.Image = "rbxassetid://" .. spec[1]
                    e.ImageRectSize = Vector2.new(cell, cell)
                    e.ZIndex = j
                    bill.StudsOffset = V(0, 0, 0.05 * j)
                end
                local angle = math.rad(row.angle)
                local drift = V(math.sin(angle) * age, age * (1 - u * 0.8), 0) * row.speed
                obj.a.CFrame = cf * F(row.offset + (if reduced then V(0, 0, 0) else drift))
                local size = row.size
                    * (if reduced then 0.84 else 1.17)
                    * (0.75 + 0.29 * math.sin(math.min(1, u * 3) * 1.57) + 0.09 * u)
                local frame = math.min(grid * grid - 1, math.floor(u * grid * grid))
                if row.key == "sweep" then
                    frame = if u < 0.12 then 0 elseif u < 0.52 then 1 elseif u < 0.79 then 2 else 3
                end
                bill.Size = UDim2.fromScale(size, size)
                e.ImageRectOffset = Vector2.new((frame % grid) * cell, math.floor(frame / grid) * cell)
                e.ImageColor3 = C(row.color):Lerp(C(row.finish), u * u)
                e.ImageTransparency = math.clamp((u - 0.64) / 0.36, 0, 1)
                e.Rotation = row.angle + (if reduced then 0 else (u - 0.5) * 26)
                bill.Enabled = true
            end
        end
    end
    local function destroy()
        for i = #live, 1, -1 do
            retire(i)
        end
        for _, item in pool do
            item.a:Destroy()
        end
        table.clear(pool)
        folder:Destroy()
    end
    return {
        emit = emit,
        step = step,
        destroy = destroy,
        stats = function()
            return {
                active = #live,
                used = used,
                pooled = #pool,
                allocated = total,
                peak = peak,
                cap = cap,
                refused = rejected,
            }
        end,
    }
end
return { new = new }
