-- NOVA / cinematic timeline, seconds. World space is relative to a temporary stage.
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local pi, sin, cos, rad, abs = math.pi, math.sin, math.cos, math.rad, math.abs
local rgb = Color3.fromRGB
local N, R, K = NumberSequence.new, NumberRange.new, NumberSequenceKeypoint.new
local frost = rgb(224, 227, 255)
local silver = rgb(173, 187, 224)
local stone = rgb(67, 68, 81)
local neon = Enum.Material.Neon
local slate = Enum.Material.Slate
local base = C(0, 4600, 0)
local zero = Vector3.zero
local function sat(x)
    return math.clamp(x, 0, 1)
end
local function smooth(a, b, x)
    local t = sat((x - a) / (b - a))
    return t * t * (3 - 2 * t)
end
local function create(c, p, n)
    local o = Instance.new(c)
    o.Name = n or c
    o.Parent = p
    return o
end
local function part(parent, cf, size, color, material, trans, name)
    local p = Instance.new("Part")
    p.Name = name or "Stone"
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or slate
    p.Anchored = true
    p.CanTouch = false
    p.CanCollide = false
    p.CanQuery = false
    p.CastShadow = false
    p.Transparency = trans or 0
    p.Parent = parent
    return p
end
local function pivot(parent, cf, name)
    return part(parent, cf, V(0.1, 0.1, 0.1), stone, nil, 1, name)
end
local function node(p, v)
    local a = create("Attachment", p)
    a.Position = v
    return a
end
local function light(p, color, r, k)
    local l = create("PointLight", p)
    l.Color = color
    l.Range = r
    l.Brightness = k
    return l
end
local function emit(p, id, color, size, life, tr, emission)
    local e = Instance.new("ParticleEmitter")
    e.Name = id
    e.Texture = script[id].Texture
    e.Color = typeof(color) == "ColorSequence" and color or ColorSequence.new(color)
    e.Size = typeof(size) == "number" and N(size) or size
    e.Speed = R(0)
    e.Enabled = false
    e.LightInfluence = 0
    e.LightEmission = emission or 1
    e.Transparency = typeof(tr) == "number" and N(tr) or tr
    e.Lifetime = typeof(life) == "number" and R(life) or life
    e.Brightness = 1.15
    e.Parent = p
    return e
end
local function glow(p, c, size, life, tr)
    local e = emit(p, "Glow", c, size, life, tr)
    e.LockedToPart = true
    e:Emit(1)
    return e
end
local function burst(p, c, count, speed, sz, life, drag)
    local e = emit(
        p,
        "Cinder",
        ColorSequence.new(frost, c),
        N({ K(0, sz), K(0.3, sz * 0.64), K(1, 0.04) }),
        R(life * 0.44, life),
        N(0.04, 1)
    )
    e.Speed = R(speed * 0.32, speed)
    e.Drag = drag or 2
    e.Squash = N(-2, -0.38)
    e.Orientation = Enum.ParticleOrientation.VelocityParallel
    e.SpreadAngle = Vector2.new(180, 180)
    e.Brightness = 3
    e:Emit(count)
    return e
end
local function shock(p, size, life, vertical)
    local a = node(p, zero)
    if vertical then
        a.CFrame = A(pi / 2, 0, 0)
    end
    for i, id in { "Vortex", "Corona" } do
        local e = emit(
            a,
            id,
            frost,
            N({ K(0, size * 0.14), K(0.35, size * 0.8), K(1, size * 1.28) }),
            life,
            N(0.07, 1)
        )
        e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
        e.Speed = R(0.1)
        e.RotSpeed = R(120 * i)
        e:Emit(1)
    end
end
local function flare(p, size, c, life)
    glow(p, c, size, life, N(0.05, 1))
    local e = emit(p, "Star", frost, N(size * 0.87, size * 0.24), life, N(0.01, 1))
    e.LockedToPart = true
    e.Rotation = R(-180, 180)
    e:Emit(2)
end

local exp, log = math.exp, math.log
local white = rgb(255, 250, 243)
local gold = rgb(255, 181, 93)
local blue = rgb(91, 117, 255)
local black = rgb(0, 0, 0)
local function bell(t, x, w)
    return exp(-((t - x) / w) ^ 2)
end
local function span(t, a, b, c, d)
    return smooth(a, b, t) * (1 - smooth(c, d, t))
end
local function flip(p)
    return V(p.X, -p.Y, p.Z)
end
local function reflection(cf)
    return CFrame.fromMatrix(flip(cf.Position), flip(cf.XVector), -flip(cf.YVector))
end

-- Textures baked in Blender and embedded as compressed RGBA planes
local sheets = {
    Whirlpool = { 1024, 1024 },
    Vault = { 1024, 512 },
    Dusk = { 32, 512 },
    Dawn = { 32, 512 },
    Umbra = { 320, 320 },
    Beacon = { 256, 256 },
    Plume = { 448, 448 },
    Glass = { 512, 256 },
}
local maps = {}
local function decode()
    local code = game:GetService("EncodingService")
    local files = game:GetService("AssetService")
    for name, data in sheets do
        local src = {}
        for i = 1, script:WaitForChild(name .. "Count", 12).Value do
            src[i] = script:WaitForChild(name .. i, 12).Value
        end
        local pixels = code:Base64Decode(buffer.fromstring(table.concat(src)))
        if not script:FindFirstChild("RawRGBA") then
            pixels = code:DecompressBuffer(pixels, Enum.CompressionAlgorithm.Zstd)
        end
        local b = files:CreateEditableImage({ Size = Vector2.new(data[1], data[2]) })
        b:WritePixelsBuffer(Vector2.zero, b.Size, pixels)
        maps[name] = b
    end
end
local ok, err = pcall(decode)
if not ok then
    warn("Nova image buffer: " .. tostring(err))
end
local function canvas(group, id, power, invert)
    local screen = pivot(group, base, id)
    local gui = create("SurfaceGui", screen, "Light")
    gui.Face = Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    local d = sheets[id]
    gui.CanvasSize = Vector2.new(d[1], d[2])
    gui.LightInfluence = 0
    gui.Brightness = power or 1
    gui.MaxDistance = 800
    gui.Enabled = false
    local image = create("ImageLabel", gui, id)
    image.Size = UDim2.fromScale(1, 1)
    image.BackgroundTransparency = 1
    if maps[id] then
        image.ImageContent = Content.fromObject(maps[id])
        if invert then
            image.ImageRectOffset = Vector2.new(0, d[2])
            image.ImageRectSize = Vector2.new(d[1], -d[2])
        end
    else
        if id == "Dusk" or id == "Dawn" then
            image.BackgroundTransparency = 0
            image.BackgroundColor3 = rgb(3, 4, 12)
        else
            image.Image = script[id == "Whirlpool" and "Vortex" or "Glow"].Texture
        end
    end
    return { p = screen, g = gui, i = image }
end
local reverse = A(0, pi, 0)
local function show(q, cf, w, h, a, color)
    if a <= 0.002 or w <= 0.01 or h <= 0.01 then
        q.g.Enabled = false
        return
    end
    q.p.Size = V(w, h, 0.012)
    q.p.CFrame = base * cf * reverse
    q.i.ImageTransparency = 1 - sat(a)
    if color then
        q.i.ImageColor3 = color
    end
    q.g.Enabled = true
end
local function pair(self, id, power, refpower)
    return { canvas(self.group, id, power), canvas(self.group, id, refpower or power * 0.67, true) }
end
local function mirror(q, cf, w, h, a, intensity, tint)
    show(q[1], cf, w, h, a, tint)
    show(q[2], reflection(cf), w, h, a * intensity, tint)
end
local function face(self, pos)
    return CFrame.lookAt(pos, self.eye) * reverse
end
-- Angles relative to stage. A continuous lens move tracks the throw to the target row.
local keys = {
    { 0, 0, 7.2, 12.3, 0, 3.1, 0, 61, 0 },
    { 0.28, 0, 6.4, 11.6, 0, 3.1, 0, 60, 0 },
    { 0.63, 2.6, 2.55, 10.2, 2.94, 3.28, 0, 55, 0 },
    { 1.4, 3.24, 1.98, 10.52, 3.45, 3.33, 0, 56, 0 },
    { 2.6, 4.62, 1.34, 10.79, 4.78, 3.74, 0, 54, 0 },
    { 3.94, 5.96, 1.13, 9.53, 6.4, 4.25, 0, 51, 0 },
    { 5.24, 6.11, 1.23, 9.31, 6.52, 3.89, 0, 51, 0 },
    { 6.29, 5.22, 1.67, 9.79, 5.48, 3.96, 0, 52, 0 },
    { 6.97, 3.59, 1.99, 10.17, 3.71, 3.97, 0, 52, 0 },
    { 7.88, 1.96, 2.2, 9.89, 2.05, 3.69, 0, 51, 0 },
    { 8.36, 1.66, 2.25, 8.53, 1.71, 3.99, 0, 49, 0 },
    { 9.16, 0.2, 2.38, 9.3, 1.89, 3.19, 0, 53, 0 },
    { 9.81, 0.6, 2.7, 10.7, 2.92, 3.16, 0, 54, 0 },
    { 10, 1.05, 2.99, 10, 3.14, 3.65, -1.23, 54, 0 },
    { 10.19, 4.2, 3.31, -8.1, 0, 5.65, -48, 48, 0 },
    { 10.47, 1.5, 3.2, -29.4, 0, 5.44, -58, 49, 0 },
    { 10.79, 0, 2.93, -34, 0, 4.03, -58, 52, 0 },
    { 10.99, 0, 2.28, -33, 0, 4.92, -58, 51, 0 },
    { 11.2, 0, 2.49, -24, 0, 6.42, -58, 47, 0 },
    { 11.43, 0.45, 5.61, -3.3, 0, 9.18, -58, 44, 0 },
    { 11.54, 0.59, 8.01, 12.44, 0, 10.85, -58, 43, 0 },
    { 11.79, 0.43, 5.53, 22.81, 0, 12.61, -58, 40, 0 },
    { 12.32, 0, 4.61, 28.31, 0, 13.85, -58, 36, 0 },
    { 13.05, -0.22, 4.38, 28.13, 0, 13.72, -58, 36, 0 },
    { 13.68, 0.09, 4.22, 24, 0.2, 13.18, -58, 37, 0 },
    { 14.44, 3.12, 2.63, 15.74, 0, 8.11, -58, 44, 0 },
    { 14.69, 3.13, 2.44, 14.43, 0, 7.24, -58, 43, 0 },
    { 14.95, 1.61, 2.15, 18.6, 0.03, 9.1, -58, 55, -1 },
    { 15.48, 0.06, 2.24, 34.8, 0, 12.44, -58, 52, 0 },
    { 15.74, 0, 2.21, 36.4, 0, 13.69, -58, 53, 0 },
    { 16.28, 0, 2.32, 42.8, 0, 14.1, -58, 51, 0 },
    { 16.84, 0, 2.52, 38.3, 0, 14.08, -58, 49, 0 },
    { 17.39, 0, 2.36, 25.23, 0, 13.3, -58, 46, 0 },
    { 18.1, 0, 1.91, 14.02, 0, 12.39, -58, 45, 0 },
    { 18.6, 0, 2.3, 12.8, 0, 11.46, -58, 47, 0 },
}
local function camera(self, t)
    local i = 1
    while i < #keys - 1 and t > keys[i + 1][1] do
        i += 1
    end
    local a, b, c, d = keys[math.max(1, i - 1)], keys[i], keys[i + 1], keys[math.min(i + 2, #keys)]
    local f = sat((t - b[1]) / (c[1] - b[1]))
    local function value(k)
        local m = (c[k] - a[k]) / (c[1] - a[1]) * (c[1] - b[1])
        local n = (d[k] - b[k]) / (d[1] - b[1]) * (c[1] - b[1])
        return b[k] + (c[k] - b[k]) * f * f * (3 - 2 * f) + m * f * (1 - f) ^ 2 - n * f * f * (1 - f)
    end
    local eye = V(value(2), value(3), value(4))
    local focus = V(value(5), value(6), value(7))
    self.eye = eye
    self.focus = focus
    local shake = 0.068 * bell(t, 7.95, 0.1)
        + 0.118 * bell(t, 10, 0.18)
        + 0.12 * bell(t, 11.03, 0.16)
        + 0.028 * bell(t, 13.51, 0.83)
        + 0.38 * bell(t, 14.81, 0.19)
        + 0.27 * bell(t, 15.65, 0.35)
    local cam = self.cam
    cam.CameraType = Enum.CameraType.Scriptable
    cam.CFrame = base
        * CFrame.lookAt(eye, focus)
        * A(0, 0, rad(value(9)))
        * C(sin(t * 83) * shake, sin(t * 119) * shake, 0)
    cam.Focus = base * C(focus)
    cam.FieldOfView =
        math.min(105, value(8) * math.max(1, (1.86 * cam.ViewportSize.Y / cam.ViewportSize.X) ^ 0.59))
end

local function actor(self, character)
    local old = character.Archivable
    character.Archivable = true
    local cloned, model = pcall(character.Clone, character)
    character.Archivable = old
    assert(cloned and model, "Preview rig unavailable")
    model.Name = "Conductor"
    for _, x in model:GetDescendants() do
        if
            x:IsA("LuaSourceContainer")
            or x:IsA("Tool")
            or x:IsA("ForceField")
            or x:IsA("Sound")
            or x:IsA("Animator")
        then
            x:Destroy()
        end
    end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
    local root = model:FindFirstChild("HumanoidRootPart")
    local origin = root.CFrame
    local parts = {}
    local floor = 2.77
    for _, p in model:GetDescendants() do
        if p:IsA("BasePart") then
            p.Anchored = true
            p.CastShadow = true
            p.CanCollide = false
            p.CanTouch = false
            p.CanQuery = false
            p.LocalTransparencyModifier = 0
            local rel = origin:ToObjectSpace(p.CFrame)
            local tag = "Body"
            local name = p.Name
            if p.Parent:IsA("Accessory") then
                local weld = p:FindFirstChildWhichIsA("Weld")
                if weld and weld.Part1 then
                    name = weld.Part1.Name
                else
                    name = "Head"
                end
            end
            if name == "Head" then
                tag = "Head"
            elseif name:find("Arm") or name:find("Hand") then
                tag = name:find("Right") and "Right" or "Left"
            elseif name:find("Leg") or name:find("Foot") then
                tag = name:find("Right") and "RLeg" or "LLeg"
                floor = math.max(floor, -rel.Y + p.Size.Y * 0.5)
            end
            table.insert(parts, { p, rel, tag })
        end
    end
    for _, x in model:GetDescendants() do
        if x:IsA("JointInstance") or x:IsA("Constraint") or x:IsA("WeldConstraint") then
            x:Destroy()
        end
    end
    model.Parent = self.group
    local h = create("Highlight", model, "Starlight")
    h.FillTransparency = 1
    h.OutlineColor = silver
    h.OutlineTransparency = 0.68
    self.rim = h
    self.actor = model
    self.body = parts
    self.floor = floor
end

local function pose(self, t)
    local cast = span(t, 0.26, 0.75, 1, 1.45)
    local call = span(t, 1.4, 2.12, 4.06, 5.7)
    local windup = span(t, 4.17, 6.14, 6.54, 7.3)
    local catch = span(t, 6.48, 7.16, 9.99, 10.39)
    local toss = span(t, 8.8, 9.43, 9.73, 10.07)
    local sweep = span(t, 9.7, 10.01, 10.21, 11.16)
    local spread = span(t, 11.37, 12.41, 13.25, 14.16)
    local fold = span(t, 13.27, 14.49, 14.69, 15.02)
    local slam = span(t, 14.65, 14.82, 14.92, 15.52)
    local up = span(t, 1.07, 2.33, 7.93, 8.35) + span(t, 11.62, 12.34, 14.21, 15.1)
    local step = span(t, 0, 0.13, 0.38, 0.65) * cos(t * 11.7)
    local bend = windup * 0.48 + 0.26 * sweep + 0.35 * fold
    local root = C(0, self.floor + 0.04 * sin(t * 3.66) - 0.39 * bend, 0.83 * (1 - smooth(0, 0.56, t)))
        * A(
            -bend - 0.15 * cast - 0.14 * slam,
            0.42 * cast - 0.53 * call + 0.31 * windup + 0.46 * toss - 0.41 * sweep,
            0.05 * sin(t * 2.61) + 0.32 * windup - 0.11 * catch + 0.14 * toss - 0.22 * sweep
        )
    local function joint(x, y, z, rot)
        return root * C(x, y, z) * rot * C(-x, -y, -z)
    end
    local ra = 2.78 * cast
        + 1.85 * call
        - 0.75 * windup
        + catch * (2.2 + 0.16 * sin(t * 5.48))
        + 0.74 * toss
        - 0.86 * sweep
        + 0.99 * fold
        + 0.37 * spread
        + 1.69 * slam
        + 0.56 * step
    local rigs = {
        Body = root,
        Head = joint(0, 1, 0, A(0.36 * up + 0.19 * catch - 0.12 * fold, -0.32 * catch - 0.49 * call, 0)),
        Right = joint(
            1.21,
            0.81,
            0,
            A(
                ra,
                0.23 * sweep,
                0.13 + 0.22 * call + 0.34 * catch - 0.84 * toss + 1.67 * spread + 0.65 * fold + 0.79 * slam
            )
        ),
        Left = joint(
            -1.21,
            0.81,
            0,
            A(
                0.22 * call
                    + 0.65 * windup
                    - 0.18 * catch
                    + 0.72 * toss
                    + 0.41 * spread
                    + fold
                    + 0.92 * slam
                    - 0.56 * step,
                0,
                -0.14 - 0.4 * sweep - 1.67 * spread - 0.65 * fold - 0.86 * slam
            )
        ),
        RLeg = joint(
            0.46,
            -0.72,
            0,
            A(0.08 - 0.46 * windup - 0.29 * sweep - 0.69 * step, 0, 0.065 + 0.09 * cast + 0.15 * fold)
        ),
        LLeg = joint(
            -0.46,
            -0.72,
            0,
            A(-0.1 + 0.41 * windup + 0.35 * sweep + 0.69 * step, 0, -0.065 - 0.09 * cast - 0.15 * fold)
        ),
    }
    local grip
    for _, row in self.body do
        local p = row[1]
        local cf = rigs[row[3]] * row[2]
        p.CFrame = base * cf
        p.LocalTransparencyModifier = span(t, 10.053, 10.112, 11.5, 11.57)
        if p.Name == "RightHand" then
            grip = cf.Position
        elseif p.Name == "Right Arm" then
            grip = cf * V(0, -0.89, 0)
        end
        if row[4] then
            row[4].CFrame = base * reflection(cf)
        end
    end
    self.grip = (grip or rigs.Right * V(1.39, -0.99, 0)) + V(0.05, 0.67, -0.1)
    self.rim.OutlineTransparency = 1
        - 0.45 * span(t, 1.59, 2.29, 5.7, 6.64)
        - 0.32 * span(t, 6.32, 7.01, 10, 10.18)
        - 0.5 * span(t, 7.51, 7.87, 10, 10.19)
        - 0.19 * span(t, 11.51, 11.99, 14.7, 15.1)
    self.rim.Enabled = t < 10.08 or t > 11.54
    self.rim.OutlineColor = silver:Lerp(gold, span(t, 6.57, 7.8, 10, 10.62))
end

local function buildStage(self)
    local g = self.group
    local rng = self.rng
    local flat = Enum.Material.SmoothPlastic
    self.floorPart = part(g, base * C(0, -1, 0), V(950, 2, 950), rgb(118, 121, 132), flat)
    local grid = create("Texture", self.floorPart, "Tiles")
    grid.Face = Enum.NormalId.Top
    grid.Texture = "rbxasset://textures/Studs.png"
    grid.StudsPerTileU = 5
    grid.StudsPerTileV = 5
    grid.Transparency = 0.84
    self.grid = grid
    local tiles = create("SurfaceGui", self.floorPart, "Checker")
    tiles.Face = Enum.NormalId.Top
    tiles.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    tiles.CanvasSize = Vector2.new(190, 190)
    local square = create("ImageLabel", tiles)
    square.BackgroundTransparency = 1
    square.Size = UDim2.fromScale(1, 1)
    square.ResampleMode = Enum.ResamplerMode.Pixelated
    if not maps.Check then
        pcall(function()
            local im = game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(190, 190) })
            local raw = buffer.create(190 * 190 * 4)
            for y = 0, 189 do
                for x = y % 2, 189, 2 do
                    buffer.writeu32(raw, 4 * (x + y * 190), 0x36000000)
                end
            end
            im:WritePixelsBuffer(Vector2.zero, im.Size, raw)
            maps.Check = im
        end)
    end
    if maps.Check then
        square.ImageContent = Content.fromObject(maps.Check)
    end
    self.check = square
    for _, row in self.body do
        local p = row[1]
        if p.Transparency < 0.9 then
            local q = part(g, base, p.Size, black, flat, 0.22, "Shadow")
            row[4] = q
        end
    end
    self.sky = pair(self, "Dusk", 1, 0.5)
    self.dawn = pair(self, "Dawn", 1.18, 0.7)
    self.field = pair(self, "Vault", 1.71, 1.39)
    self.glass = {}
    for i = 1, 4 do
        local v = canvas(g, "Glass", 1)
        self.glass[i] = v
        show(v, C(0, -0.03, 60 - i * 69) * A(-pi / 2, 0, 0), 227, 84, 0.69)
    end
    self.star = pair(self, "Beacon", 2.42, 1.25)
    self.pulse = pair(self, "Beacon", 3, 1.65)
    self.plasma = {}
    for i = 1, 18 do
        self.plasma[i] = canvas(g, "Plume", 1.49)
    end
    self.seed = pivot(g, base, "Seed")
    self.fire = light(self.seed, gold, 8, 0)
    self.trail = emit(self.seed, "Glow", ColorSequence.new(white, gold), N(0.24, 0.01), 0.085, N(0.1, 1))
    self.trail.Rate = 85
    self.trail.Brightness = 2
    self.trail2 =
        emit(self.seed, "Cinder", ColorSequence.new(white, gold), N(0.16, 0.018), R(0.12, 0.47), N(0, 1))
    self.trail2.Rate = 240
    self.trail2.Speed = R(2, 7)
    self.trail2.SpreadAngle = Vector2.new(180, 180)
    self.skyDots = {}
    local rng = Random.new(4727)
    for i = 1, 397 do
        local q = part(g, base, V(0.12, 0.12, 0.12), i % 5 == 0 and gold or frost, neon, 1, "Drift")
        local s = rng:NextNumber(0.063, 0.258)
        local p = V(rng:NextNumber(-160, 160), rng:NextNumber(1, 84), rng:NextNumber(-133, -55))
        self.skyDots[i] = { q, p, s, rng:NextNumber(), rng:NextNumber(2, 8) }
    end
end
local function heavens(self, t)
    local dusk = smooth(0.77, 1.37, t)
    local dawn = smooth(18.01, 18.57, t)
    local stars = span(t, 1.31, 2.79, 4.44, 6.22) + span(t, 14.77, 16.3, 17.96, 18.53)
    local tilt = self.focus - self.eye
    local dir = V(tilt.X, 0, tilt.Z).Unit
    local flat = CFrame.lookAt(V(0, 0, 0), dir)
    local cf = C(self.eye.X, 0, self.eye.Z) * flat
    self.grid.Transparency = 0.93 + dusk * 0.07
    self.floorPart.Transparency = dusk
    self.check.ImageTransparency = 0.52 + dusk * 0.48
    Lighting.ClockTime = 14.5 - 13 * dusk
    Lighting.Brightness = 3 * (1 - dusk)
    Lighting.Ambient = rgb(70, 70, 70):Lerp(rgb(1, 1, 2), dusk)
    Lighting.OutdoorAmbient = Lighting.Ambient
    Lighting.EnvironmentDiffuseScale = 1 - dusk
    Lighting.EnvironmentSpecularScale = 1 - dusk
    mirror(self.sky, cf * C(0, 154.8, -316), 850, 310, dusk, 0.92)
    mirror(self.dawn, cf * C(0, 152.83, -312), 842, 306, dawn, 0.71)
    mirror(
        self.field,
        C(0, 105.9, -186) * A(0, -0.36, 0) * C(80, 0, 0),
        680,
        212,
        stars,
        0.91,
        rgb(189, 210, 255)
    )
    local seed = CFrame.lookAt(self.eye, self.focus)
        * V(
            10 + 34 * smooth(1.36, 4.5, t) - 33 * smooth(4.67, 7.18, t),
            10 + 8 * smooth(1.3, 3.42, t) - 4 * smooth(5.32, 6.7, t) + 8 * smooth(6.96, 7.55, t),
            -81
        )
    local pull = smooth(7.23, 7.98, t)
    local throw = smooth(9.97, 10.58, t)
    local pos = seed:Lerp(self.grip, pull) + V(0.23, 3.6, 0) * sin(pull * pi)
    pos = pos:Lerp(V(0, 5.3, -58), throw) + V(2.2, 0.3, 0) * sin(pi * throw)
    local k = span(t, 1.37, 1.9, 10.64, 11.14)
    if t > 15 then
        pos = V(0, 28, -62)
        k = span(t, 16.6, 17.85, 18.23, 18.58)
    end
    local d = (self.eye - pos).Magnitude
    local z = (0.11 + 0.058 * smooth(5.63, 7.33, t) + 0.308 * pull - 0.187 * throw) * d
    if t > 15 then
        z = d * 0.207
    end
    self.seed.CFrame = base * C(pos)
    self.fire.Brightness = 0.185 * span(t, 7.63, 7.99, 9.99, 10.21)
    self.trail.Enabled = t > 7.48 and t < 10.01
    self.trail2.Enabled = t > 7.52 and t < 10.68
    if t >= 10.021 and not self.fired then
        self.fired = true
        self.trail2:Clear()
        self.trail:Clear()
        self.trail2.Size = N(0.054, 0.004)
    end
    mirror(self.star, face(self, pos) * A(0, 0, t * 0.25), z, z, k, 0.46)
    mirror(self.pulse, face(self, pos) * A(0, 0, -t * 0.77), z * 0.72, z * 0.72, k * 0.8, 0.25)
    local neb = span(t, 4.07, 4.52, 5.28, 6.12)
    for i, q in self.plasma do
        local u = i / 18
        local p = seed + flat * V(-62 * (1 - u) - 6, -18 * (1 - u) - 8 + 3 * sin(i + t * 2), 5 * cos(i))
        local w = (13 + u * 21) * (1 + 0.21 * sin(11 * i - t * 3))
        show(
            q,
            face(self, p) * A(0, 0, i + t * 0.57),
            w,
            w * 0.78,
            neb * (0.23 + 0.23 * u),
            rgb(145, 164, 255)
        )
    end
    if t < 6.94 or t > 14.6 then
        for i, row in self.skyDots do
            local q, p, s, u, f = unpack(row)
            local drift = t > 14 and 0 or smooth(4 + u * 0.65, 5.59 + u * 0.91, t)
            local here = p:Lerp(seed, drift) + V(0, 6 * sin(i + drift * 3) * sin(drift * pi), 0)
            local len = s + drift * (1 - drift) * 4.62
            local shine = span(t, 1.29 + u * 0.95, 1.79 + u, 5.54 + u * 0.69, 6.01 + u * 0.74)
                + span(t, 15.13 + u, 15.94 + u, 18, 18.48)
            q.Transparency = 1 - shine * (0.74 + 0.26 * sin(t * f + i))
            if shine > 0.001 then
                q.Size = V(s, s, len)
                q.CFrame = base * CFrame.lookAt(here, seed + V(0.002, 0, 0))
            end
        end
    end
end

local function buildDisk(self)
    local g = self.group
    self.arm = pair(self, "Whirlpool", 1.64, 1.89)
    self.inner = pair(self, "Whirlpool", 1.59, 1.32)
    self.core = pair(self, "Umbra", 1.39, 1.15)
    self.center = pivot(g, base, "Quasar")
    self.fogArc = {}
    for i = 1, 12 do
        self.fogArc[i] = pair(self, "Plume", 1.19, 1.07)
    end
    self.suns = {}
    self.locations = {}
    self.orbits = {}
    local rng = self.rng
    for i = 1, 620 do
        local r = rng:NextNumber(0.121, 0.916)
        local angle = 2.52 * log((r + 0.086) / 0.87) + 0.23
        local star = part(
            g,
            base,
            V(0.1, 0.1, 0.1),
            r < 0.39 and (i % 2 == 1 and gold or white) or (i % 4 == 0 and rgb(78, 97, 249) or frost),
            neon,
            1,
            "Orbit"
        )
        local w = rng:NextNumber(0.025, 0.103)
        local len = rng:NextNumber(0.05, 1.08) * r * 1.93
        self.suns[i] = star
        self.orbits[i] = {
            r,
            angle + rng:NextNumber(-1, 1) * (i % 4 == 0 and 3.14 or 0.26),
            w,
            len,
            rng:NextNumber(-0.03, 0.03),
            rng:NextNumber(-0.31, 0.31),
        }
    end
end
local function flow(t)
    local rise = smooth(10.91, 12.05, t)
    local fall = smooth(13.72, 14.52, t)
    return V(0, 5.3 + rise * 16.2 - 12 * fall, -58)
end
local function wheel(self, t)
    if t < 9.16 or self.dissolved then
        return
    end
    local arrive = smooth(9.97, 10.58, t)
    local spin = -0.64 - 2.11 * (t - 11.02) - 3.2 * smooth(13.32, 14.58, t)
    local sw = span(t, 9.16, 9.46, 14.24, 14.48)
    local u = smooth(10.02, 10.69, t)
    local open = smooth(10.97, 12.24, t)
    local crush = smooth(13.71, 14.49, t)
    local pos = self.seed.Position - base.Position
    if t >= 10.58 then
        pos = flow(t)
    end
    local radius = (1.82 + 5.33 * u + 55 * open) * (1 - 0.993 * crush)
    local plane = face(self, pos)
        * A(0, 0, 0.197 + 0.05 * sin(t * 4))
        * A(-1.34 + 0.04 * sin(3 * t) + 0.16 * crush, 0, 0)
    local size = 2 * radius
    local blackHole = span(t, 11.01, 11.2, 13.88, 14.31)
    local core = blackHole * (2.69 + 0.84 * open)
    local ref = 0.99 - 0.13 * open
    self.center.CFrame = base * C(pos)
    mirror(self.arm, plane * A(0, 0, spin), size, size, sw, ref, rgb(228, 227, 255))
    local second = size * (0.6 - 0.17 * open)
    mirror(self.inner, plane * A(0, 0, spin * 1.39 + 1.8), second, second, sw * 0.79, ref, rgb(255, 157, 77))
    for i, q in self.fogArc do
        local r = 0.16 + i * 0.054
        local a = 2.52 * log((r + 0.086) / 0.87) + 0.23 + spin
        local xyz = plane * V(radius * r * cos(a), radius * r * sin(a), -radius * 0.042)
        local fade = sw * (0.19 + 0.131 * open)
        local color = i <= 4 and rgb(254, 144, 79) or rgb(77, 104, 255)
        local w = radius * (0.64 + 0.31 * r)
        mirror(q, face(self, xyz) * A(0, 0, 0.16 + sin(spin + i) * 0.14), w, w * 0.42, fade, 0.86, color)
    end
    local eye = face(self, pos)
    local distance = (pos - self.eye).Magnitude
    local offset = math.min(0.39 * distance, core * 1.26 + 0.39 * radius)
    local diameter = 4.2 * core * (1 - offset / distance)
    mirror(self.core, eye * C(0, 0, offset), diameter, diameter, blackHole, 0.72, rgb(255, 213, 177))
    if t > 14.49 then
        for _, p in self.suns do
            p.Transparency = 1
        end
        self.dissolved = true
        return
    end
    local cf = base * plane
    local shape = 0.061 + 0.93 * open
    local time = (t - 12.63)
    local len = 0.19 + 0.84 * smooth(11.14, 11.78, t) + 2.22 * smooth(13.19, 14.18, t)
    local gain = sw * (0.16 + 0.84 * smooth(9.25, 10.57, t))
    for i, b in self.orbits do
        local r, theta, w, l, h, dist = unpack(b)
        local a = theta + spin + time * (dist - 0.32 / r + 0.49)
        local d = radius * r
        local scale = w * (0.44 + 0.67 * shape)
        local p = self.suns[i]
        p.Transparency = 1 - gain * (0.66 + 0.31 * sin(i * 4.13 + t * 7.42))
        p.Size = V(scale, scale, math.max(scale, l * shape * len))
        self.locations[i] = cf * C(d * cos(a), d * sin(a), h * radius) * A(0, 0, a) * A(pi / 2, 0, 0)
    end
    workspace:BulkMoveTo(self.suns, self.locations, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Five local, breakaway targets. No forces are applied to gameplay characters.
local function lineup(self)
    self.targets = {}
    local colors = { rgb(255, 205, 44), rgb(223, 73, 18), rgb(246, 199, 40), rgb(246, 199, 40), white, white }
    for i = 1, 5 do
        local model = create("Model", self.group, "Echo " .. i)
        local rows = {}
        for j, sz in { V(1.17, 1.19, 1.17), V(2, 2, 1), V(1, 2, 1), V(1, 2, 1), V(1, 2, 1), V(1, 2, 1) } do
            local p = part(model, base, sz, colors[j], Enum.Material.SmoothPlastic)
            if j == 1 then
                p.Shape = Enum.PartType.Ball
            end
            local q = part(self.group, base, sz, black, Enum.Material.SmoothPlastic, 0.32)
            q.Shape = p.Shape
            rows[j] = { p, q }
        end
        local h = create("Highlight", model, "Rim")
        h.FillTransparency = 1
        h.OutlineColor = gold
        h.OutlineTransparency = 1
        self.targets[i] = { rows, h }
    end
end
local function targets(self, t)
    local pull = smooth(10.48, 11.67, t)
    local fly = smooth(11.4, 12.4, t)
    local inward = smooth(12.68, 13.71, t)
    local gather = smooth(13.91, 14.45, t)
    local burst = smooth(14.71, 15.47, t)
    local down = smooth(15.71, 16.92, t)
    for i, set in self.targets do
        local rows, rim = set[1], set[2]
        local start = V((i - 3) * 14 + (i == 3 and -5.81 or 0), 3, -58 + (i == 3 and 4.2 or 1))
        local a = i * 1.256637 + 1.38
        local theta = a - (t - 11.86) * 2.94
        local r = 24 - 15 * inward
        local orb =
            V(r * cos(theta), 0.46 * r * sin(theta) + 2 * sin(i * 7.5 + t * 4), -1.24 * r * sin(theta))
        local p = start:Lerp(V((i - 3) * 7 + (i == 3 and -3.7 or 0), 6.2 + 2 * cos(i * 8), -53), pull)
        p = p:Lerp(flow(t) + orb, fly)
        p = p:Lerp(V(8 * cos(a), 9 + 8 * sin(a), -48 + 3 * sin(a)), gather)
        local endPos = V((i - 3) * 9 + 0.6, 1.18, -51 + 5.2 * cos(i * 4.33))
        local out = V((i - 3) * 9, 14 + 15 * abs(sin(i * 4.1)), -52 + 5.2 * cos(i * 4.33))
        p = p:Lerp(out, burst):Lerp(endPos, down)
        local tilt = span(t, 10.54, 11.87, 16.1, 16.93)
        local cf = C(p)
            * A(
                (1.2 + 0.4 * i) * (t - 10.91) * tilt + down * pi / 2,
                0.3 * tilt + down * i,
                tilt * (a + 3.7 * (t - 11.7))
            )
        local wave = tilt * 0.67 * sin(i + t * 6.8)
        local localCF = {
            C(0, 1.52, 0),
            C(),
            C(1.5, 0.8, 0) * A(wave, 0, tilt) * C(0, -0.8, 0),
            C(-1.5, 0.8, 0) * A(-wave, 0, -0.74 * tilt) * C(0, -0.8, 0),
            C(0.5, -1, 0) * A(0.4 * wave, 0, 0.31 * tilt) * C(0, -1, 0),
            C(-0.5, -1, 0) * A(-0.34 * wave, 0, -0.38 * tilt) * C(0, -1, 0),
        }
        for j, row in rows do
            local at = cf * localCF[j]
            row[1].CFrame = base * at
            row[2].CFrame = base * reflection(at)
        end
        rim.OutlineTransparency = 1 - 0.71 * span(t, 10.12, 10.86, 11.39, 11.82)
    end
end

local function supernova(self)
    local rng = self.rng
    local g = self.group
    self.detonator = pivot(g, base * C(0, 10, -58), "Supernova")
    self.surface = pivot(g, base * C(0, 0.22, -58), "Shock wave")
    self.dust = {}
    for j = 1, 56 do
        local angle = rng:NextNumber(0, pi * 2)
        local hot = j <= 28
        local r = hot and rng:NextNumber(0.02, 1.04) or rng:NextNumber(0.48, 1.6)
        local b = pair(self, "Plume", hot and 2.07 or 0.81, hot and 1.64 or 0.39)
        self.dust[j] =
            { b, angle, r, rng:NextNumber(-1, 1), rng:NextNumber(0.58, 1.31), rng:NextNumber(0.2, 0.94) }
    end
    self.flash = pair(self, "Beacon", 3.85, 2.5)
    self.haze = pair(self, "Plume", 2.2, 1.63)
    self.shimmer = pair(self, "Beacon", 3.49, 3.28)
    self.flood = pair(self, "Plume", 2.04, 1.58)
    self.spears = {}
    for i = 1, 244 do
        local a = rng:NextNumber(-0.06, pi + 0.06)
        local p = part(g, base, V(0.1, 0.1, 0.1), i % 4 == 0 and gold or white, neon, 1, "Ray")
        local u = V(cos(a), sin(a) * 0.67, rng:NextNumber(-0.57, 0.79)).Unit
        self.spears[i] = {
            p,
            u,
            rng:NextNumber(46, 133),
            rng:NextNumber(0.037, 0.145),
            rng:NextNumber(0.013, 0.32),
            rng:NextNumber(2, 21),
        }
    end
end
local function blast(self, t)
    local function hit(time)
        if t < time or self.hits[time] then
            return false
        end
        self.hits[time] = true
        return true
    end
    if hit(1.06) then
        shock(self.surface, 55, 0.27, false)
    end
    if hit(7.84) then
        flare(self.seed, 3, gold, 0.49)
    end
    if hit(10.94) then
        shock(self.surface, 61, 0.86, false)
        burst(self.center, gold, 152, 30, 0.22, 1.2, 0.79)
    end
    if hit(11.14) then
        flare(self.center, 12, gold, 0.32)
    end
    if hit(14.2) then
        burst(self.detonator, blue, 111, 51, 0.31, 0.36, 4)
    end
    local first, second = hit(14.71), hit(15.54)
    if first or second then
        shock(self.surface, 224, 0.99, false)
        burst(self.detonator, gold, 387, 165, 0.68, 1.39, 0.92)
        burst(self.detonator, frost, 235, 87, 0.35, 2.23, 1.11)
        local e =
            emit(self.detonator, "Mist", ColorSequence.new(white, gold), N(8, 29), R(0.47, 1.33), N(0.76, 1))
        e.Speed = R(17, 38)
        e.SpreadAngle = Vector2.new(180, 180)
        e.Drag = 1.73
        e.RotSpeed = R(-65, 65)
        e:Emit(32)
    end
    if t < 14 then
        return
    end
    local wave = bell(t, 14.81, 0.19) + 0.78 * bell(t, 15.68, 0.26)
    local hot = span(t, 14.67, 14.89, 16.29, 17.17)
    local light = span(t, 14.17, 14.44, 16.03, 16.95)
    local center = V(0, 9.5 + 4 * smooth(14.7, 15.42, t), -58)
    local z = 18 + 26 * bell(t, 14.44, 0.21) + 133 * wave + hot * 63
    mirror(self.flash, face(self, center), z, z, light, 0.88)
    local ball = 18 + hot * 68 + wave * 57
    mirror(
        self.haze,
        face(self, center) * A(0, 0, t * 0.44),
        ball,
        ball,
        light,
        0.95,
        gold:Lerp(white, 0.54 + wave * 0.72)
    )
    mirror(self.shimmer, C(0, 0.7, -43), 327, 6 + 8 * wave, light * sat(0.26 * hot + wave * 1.2), 0.84)
    local glow = span(t, 14.1, 14.44, 14.58, 14.84)
    mirror(self.flood, face(self, center) * A(0, 0, -t), 50, 45, glow, 0.54, blue)
    for i, b in self.dust do
        local q, a, r, speed, size, k = unpack(b)
        local warm = i <= 28
        local f = smooth(14.68, 15.57 + k, t) ^ 0.61
        local m = warm and 33 or 63
        local move = warm and (f + 0.31 * wave) or (f + 0.69 * smooth(15.34, 18.36, t))
        local p = center + V(m * r * cos(a), m * 0.72 * r * sin(a), 12 * speed) * move + V(0, 6 * f, 0)
        p = V(p.X, math.max(1.5, p.Y), p.Z)
        local w = (warm and 38 or 36) * size * (0.53 + 0.83 * f + 0.48 * wave)
        local opacity = warm and span(t, 14.65 + 0.11 * k, 14.95, 15.68 + k, 16.9 + k * 0.43)
            or span(t, 14.67 + 0.22 * k, 15.3, 17.05 + k, 18.27)
        local color = warm and rgb(255, 123, 32):Lerp(rgb(255, 245, 203), sat(1 - r + 0.63 * wave))
            or rgb(110, 131, 232)
        mirror(
            q,
            face(self, p) * A(0, 0, a + speed * (t - 14.68) * 0.52),
            w,
            w * (0.6 + 0.42 * k),
            opacity * (warm and 0.94 or 0.46),
            0.55,
            color
        )
    end
    for i, b in self.spears do
        local p, v, l, w, k, extent = unpack(b)
        local age = t - 14.69 - k * 0.71
        if i % 3 == 1 then
            age -= 0.82
        end
        local visibility = span(age, 0, 0.098, 0.49, 1.16)
        p.Transparency = 1 - visibility * 0.87
        if visibility > 0 then
            local tail = extent * (1.25 - 0.81 * age)
            local at = center + v * (age * l + tail * 0.5)
            p.CFrame = base * CFrame.lookAt(at, at + v)
            p.Size = V(w, w, tail)
        end
    end
end
local Film = {}
Film.__index = Film
function Film.new(character)
    local self = setmetatable({}, Film)
    self.rng = Random.new(2376)
    self.hits = {}
    self.group = create("Folder", workspace, "NovaFX")
    self.char = character
    self.cam = workspace.CurrentCamera
    local ok, msg = pcall(function()
        actor(self, character)
        buildStage(self)
        lineup(self)
        buildDisk(self)
        supernova(self)
    end)
    if not ok then
        self:Destroy()
        error(msg)
    end
    return self
end
function Film:Frame(t)
    camera(self, t)
    pose(self, t)
    heavens(self, t)
    wheel(self, t)
    targets(self, t)
    blast(self, t)
    local flash = 0.025 * bell(t, 7.89, 0.11) + 0.14 * bell(t, 14.76, 0.098) + 0.076 * bell(t, 15.57, 0.15)
    self.correction.Brightness = flash - 0.82 * smooth(18.46, 18.74, t)
    self.correction.Contrast = 0.014 * smooth(0.92, 1.33, t)
    self.bloom.Intensity = 0.242 + 0.11 * bell(t, 7.87, 0.48) + 0.46 * bell(t, 14.86, 0.35)
end
function Film:Play(asset)
    local cam = self.cam
    self.saved = {
        cam.CameraType,
        cam.CFrame,
        cam.Focus,
        cam.FieldOfView,
        Lighting.ClockTime,
        Lighting.Brightness,
        Lighting.Ambient,
        Lighting.OutdoorAmbient,
        Lighting.ExposureCompensation,
        Lighting.EnvironmentDiffuseScale,
        Lighting.EnvironmentSpecularScale,
    }
    Lighting.ClockTime = 1.37
    Lighting.Brightness = 0.85
    Lighting.Ambient = rgb(47, 49, 56)
    Lighting.OutdoorAmbient = rgb(75, 77, 91)
    Lighting.ExposureCompensation = 0.02
    self.correction = create("ColorCorrectionEffect", cam, "NovaGrade")
    self.bloom = create("BloomEffect", cam, "NovaLight")
    self.bloom.Intensity = 0.196
    self.bloom.Threshold = 1.09
    self.bloom.Size = 20
    local output = create("AudioDeviceOutput", self.group)
    local function sound(id, rate, volume)
        local a = create("AudioPlayer", self.group)
        a.Asset = id
        a.PlaybackSpeed = rate
        a.Volume = volume
        local wire = create("Wire", a)
        wire.SourceInstance = a
        wire.TargetInstance = output
        return a
    end
    if asset and asset ~= "" then
        sound(asset, 1, 0.67):Play()
    else
        local air = sound("rbxasset://sounds/action_falling.ogg", 0.62, 0.16)
        air.Looping = true
        air:Play()
        for _, info in
            {
                { 1.13, 0.69, 0.33 },
                { 4.42, 1.3, 0.11 },
                { 7.87, 1.71, 0.18 },
                { 10.05, 1.18, 0.23 },
                { 11.02, 0.49, 0.46 },
                { 14.36, 1.59, 0.11 },
                { 14.72, 0.78, 0.68 },
                { 15.55, 0.51, 0.57 },
            }
        do
            local a = sound("rbxasset://sounds/impact_explosion_03.mp3", info[2], info[3])
            task.delay(info[1], function()
                if not self.done then
                    a:Play()
                end
            end)
        end
    end
    local start = os.clock()
    self.conn = Run.RenderStepped:Connect(function()
        local t = os.clock() - start
        if t > 18.75 or cam ~= workspace.CurrentCamera or not self.char:IsDescendantOf(workspace) then
            self:Destroy()
            return
        end
        local ok, msg = pcall(self.Frame, self, t)
        if not ok then
            self:Destroy()
            warn("Nova: " .. tostring(msg))
        end
    end)
end
function Film:Destroy()
    if self.done then
        return
    end
    self.done = true
    if self.conn then
        self.conn:Disconnect()
    end
    local s = self.saved
    if s then
        local cam = self.cam
        if cam == workspace.CurrentCamera then
            cam.CFrame = s[2]
            cam.Focus = s[3]
            cam.FieldOfView = s[4]
            cam.CameraType = s[1]
        end
        Lighting.ClockTime = s[5]
        Lighting.Brightness = s[6]
        Lighting.Ambient = s[7]
        Lighting.OutdoorAmbient = s[8]
        Lighting.ExposureCompensation = s[9]
        Lighting.EnvironmentDiffuseScale = s[10]
        Lighting.EnvironmentSpecularScale = s[11]
    end
    for _, key in { "bloom", "correction", "group" } do
        if self[key] then
            self[key]:Destroy()
        end
    end
end
return Film
