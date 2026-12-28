-- Editable primitives extracted from the Studio builds. Hex colors have no #.
local P, U, V, D, C = UDim2.fromOffset, UDim2.fromScale, Vector2.new, UDim.new, Color3.fromHex
local function make(kind, parent, name, props)
    local v = Instance.new(kind)
    v.Name = name
    for k, x in pairs(props or {}) do
        v[k] = x
    end
    v.Parent = parent
    return v
end
-- Map both pixel edges so adjacent cells share exactly one rounded boundary.
local function atlas(image, source, uploaded, offset, size)
    local function axis(length, target, start, span)
        assert(
            length > 0 and target > 0 and start >= 0 and span > 0 and start + span <= length,
            "Invalid atlas bounds"
        )
        local first = math.round(start * target / length)
        local last = math.round((start + span) * target / length)
        assert(last > first, "Atlas cell collapsed after import")
        return first, last - first
    end
    local x, w = axis(source.X, uploaded.X, offset.X, size.X)
    local y, h = axis(source.Y, uploaded.Y, offset.Y, size.Y)
    return { image = image, offset = V(x, y), size = V(w, h) }
end

local function withStyle(style)
    style = style or {}
    local classic = style.classic == true
    local ink = style.ink or (classic and "0A101F" or "181818")
    local weight = classic and 4 or 3
    local lining = style.lining or (classic and "A5BBD9" or "777777")
    local floor = style.well
        or (classic and { "121B2D", "27354C", "43536C" } or { "151515", "292929", "383838" })
    local fontFace = style.fontFace
    if classic and not fontFace and not style.font then
        fontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
    end
    local function edge(v, r, c, t)
        if r and r > 0 then
            make("UICorner", v, "Round", { CornerRadius = D(0, r) })
        end
        if c then
            local square = classic and (r or 0) <= 0 and not v:IsA("TextLabel")
            return make("UIStroke", v, "Rim", {
                Color = C(c),
                Thickness = t or (classic and weight or 2),
                LineJoinMode = square and Enum.LineJoinMode.Miter or Enum.LineJoinMode.Round,
            })
        end
    end
    local function box(p, n, x, y, w, h, z, c, r, line, t)
        local v = make("Frame", p, n, {
            Size = P(w, h),
            Position = P(x, y),
            BackgroundTransparency = c and 0 or 1,
            BackgroundColor3 = C(c or "ffffff"),
            BorderSizePixel = 0,
            ZIndex = z,
        })
        edge(v, r, line, t)
        return v
    end
    local function center(v, x, y)
        v.AnchorPoint = V(0.5, 0.5)
        v.Position = P(x, y)
        return v
    end
    local function scale(v, n, s)
        return make("UIScale", v, n or "Bounce", { Scale = s or 1 })
    end
    local function grad(v, a, b, c, rot)
        local k = ColorSequenceKeypoint.new
        return make(
            "UIGradient",
            v,
            "Enamel",
            { Color = ColorSequence.new({ k(0, C(a)), k(0.52, C(b)), k(1, C(c)) }), Rotation = rot or 90 }
        )
    end
    local function fade(v, points, rot)
        local t = {}
        for _, it in ipairs(points) do
            table.insert(t, NumberSequenceKeypoint.new(it[1], it[2]))
        end
        return make("UIGradient", v, "Fade", { Transparency = NumberSequence.new(t), Rotation = rot or 0 })
    end
    local function words(p, n, s, x, y, w, h, sz, z, col, align, th)
        local v = make("TextLabel", p, n, {
            Text = s,
            Font = if fontFace then nil else style.font or Enum.Font.BuilderSansBold,
            FontFace = fontFace,
            TextColor3 = C(col or "ffffff"),
            BackgroundTransparency = 1,
            Position = P(x, y),
            Size = P(w, h),
            TextXAlignment = align or Enum.TextXAlignment.Center,
            TextSize = sz,
            TextWrapped = false,
            BorderSizePixel = 0,
            ZIndex = z,
        })
        if th ~= 0 then
            local outline = classic and math.clamp(sz * 0.105, 2, 6) or math.clamp(sz * 0.088, 1.5, 5.5)
            edge(v, 0, ink, th or outline)
        end
        return v
    end
    local function btn(p, n, x, y, w, h, z)
        local v = make("TextButton", p, n, {
            Size = P(w, h),
            AnchorPoint = V(0.5, 0.5),
            Position = P(x, y),
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            ZIndex = z,
        })
        scale(v, "Press")
        return v
    end
    -- Supply only art made or authorized for this feature.
    local function icon(p, n, spec, x, y, w, h, z)
        if type(spec) == "string" then
            spec = { image = spec }
        end
        assert(
            type(spec) == "table" and type(spec.image) == "string" and #spec.image > 0,
            "Provide your feature image URI"
        )
        return make("ImageLabel", p, n, {
            AnchorPoint = V(0.5, 0.5),
            Size = P(w, h),
            Position = P(x, y),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Image = spec.image,
            ImageRectOffset = spec.offset or V(0, 0),
            ImageRectSize = spec.size or V(0, 0),
            ScaleType = spec.mode or Enum.ScaleType.Fit,
            ZIndex = z,
        })
    end
    local function art(p, n, num, x, y, w, h, z)
        local cast = icon(p, n .. "Shade", num, x + 1, y + 5, w, h, z)
        cast.ImageColor3 = C(ink)
        cast.ImageTransparency = 0.53
        return icon(p, n, num, x, y, w, h, z + 1)
    end
    local function studs(p, r, pitch, alpha)
        local v = make("ImageLabel", p, "Studs", {
            Position = P(1, 1),
            Size = UDim2.new(1, -2, 1, -2),
            BackgroundTransparency = 1,
            Image = style.tile or "rbxasset://textures/studs.dds",
            ScaleType = Enum.ScaleType.Tile,
            TileSize = style.tile and P(pitch * (style.columns or 6), pitch * (style.rows or 6))
                or P(2 * pitch, 32 * pitch),
            ImageTransparency = alpha or 0.69,
            ZIndex = 2,
        })
        edge(v, r)
        return v
    end
    -- In Tile mode Studio samples the entire built-in sheet (two columns by 32 rows).
    -- Its first eight rows are square studs. Only use on a strip up to eight pitches high.
    local function stripStuds(p, r, pitch, alpha)
        local layer = studs(p, r, pitch, alpha or 0.68)
        layer.Image = "rbxasset://textures/studs.dds"
        layer.TileSize = P(2 * pitch, 32 * pitch)
        return layer
    end
    local function gloss(p, r, t)
        local v = make("Frame", p, "Glaze", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = P(1, 1),
            BackgroundColor3 = C("ffffff"),
            BorderSizePixel = 0,
            ZIndex = 3,
            BackgroundTransparency = t or 0.87,
        })
        edge(v, r)
        fade(v, {
            { 0, 1 },
            { 0.28, 1 },
            { 0.281, 0.06 },
            { 0.346, 0.06 },
            { 0.347, 1 },
            { 0.37, 1 },
            { 0.371, 0.1 },
            { 0.396, 0.1 },
            { 0.397, 1 },
            { 0.72, 1 },
            { 0.721, 0.23 },
            { 0.8, 0.23 },
            { 0.801, 1 },
            { 1, 1 },
        }, 25)
    end
    local function lip(p, r)
        local v = make("Frame", p, "Lip", {
            Position = P(math.max(5, r * 0.6), 2),
            Size = UDim2.new(1, -math.max(10, r * 1.2), 0, 3),
            BackgroundColor3 = C("ffffff"),
            BackgroundTransparency = 0.36,
            BorderSizePixel = 0,
            ZIndex = 4,
        })
        edge(v, classic and 0 or 4)
        fade(v, { { 0, 1 }, { 0.12, 0 }, { 0.84, 0 }, { 1, 1 } })
    end
    local function fill(v, dx, dy, dw, dh)
        v.Position = P(dx, dy)
        v.Size = UDim2.new(1, dw, 1, dh)
        return v
    end
    -- Color stops: top, midtone, foot, heel, rim

    local function plate(p, q, r, depth, tile, alpha, stroke)
        r = r or 0
        depth = depth or (classic and 6 or 0)
        if style.studs == false then
            tile = nil
        elseif classic and tile == nil then
            -- The native sheet changes pattern after eight rows. Use a custom tile for tall faces.
            local pitch, height = 28, p.Size.Y
            if style.tile or (height.Scale == 0 and height.Offset > 0 and height.Offset <= 8 * pitch) then
                tile = pitch
            end
        end
        local drop = fill(box(p, "Shadow", 0, 0, 0, 0, 1, style.shadow or ink, r), 0, 5, 0, 1)
        drop.BackgroundTransparency = 0.48
        fill(box(p, "Heel", 0, 0, 0, 0, 2, q[4], r, ink, stroke or weight), 0, 0, 0, 0)
        local v = fill(box(p, "Face", 0, 0, 0, 0, 3, "ffffff", r - 2, q[5], 2), 2, 2, -4, -4 - depth)
        grad(v, q[1], q[2], q[3])
        if tile then
            if style.tile then
                studs(v, math.max(0, r - 2), tile, alpha or 0.69)
            else
                stripStuds(v, math.max(0, r - 2), tile, alpha or 0.69)
            end
        end
        lip(v, r)
        return v
    end
    local function well(p, n, x, y, w, h, z, r, line)
        r = r or 0
        local v = box(p, n, x, y, w, h, z, "ffffff", r, ink, weight)
        grad(v, floor[1], floor[2], floor[3])
        fill(box(v, "Lining", 0, 0, 0, 0, 1, nil, r - 2, line or lining, 2), 2, 2, -4, -4)
        return v
    end

    local function badge(p, n, x, y, w, h, colors, text, size, z)
        local b = center(box(p, n, 0, 0, w, h, z), x, y)
        local radius = style.badgeRadius or (classic and 0 or math.min(h * 0.36, 15))
        plate(b, colors, radius, 3, style.badgePitch, 0.71, classic and 3 or 2.5)
        words(b, "Value", text, 0, -2, w, h, size, 6)
        scale(b)
        return b
    end

    -- Use on a square card inset. Three strips avoid the cropped-tile seam.
    local function squareStuds(parent)
        for i = 0, 2 do
            make("ImageLabel", parent, "Pair" .. i, {
                BackgroundTransparency = 1,
                Size = U(1 / 3, 1),
                Position = U(i / 3, 0),
                ZIndex = 1,
                Image = "rbxasset://textures/studs.dds",
                ImageRectSize = V(64, 192),
                ImageTransparency = 0.79,
            })
        end
    end

    return table.freeze({
        withStyle = withStyle,
        box = box,
        center = center,
        scale = scale,
        text = words,
        button = btn,
        plate = plate,
        well = well,
        icon = icon,
        atlas = atlas,
        art = art,
        studs = studs,
        stripStuds = stripStuds,
        squareStuds = squareStuds,
        gloss = gloss,
        badge = badge,
        gradient = grad,
        fade = fade,
    })
end
return withStyle()
