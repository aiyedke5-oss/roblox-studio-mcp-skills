-- Use a dedicated transparent effects layer sized to fill the design canvas.
local Run = game:GetService("RunService")
local TS = game:GetService("TweenService")
local Gui = game:GetService("GuiService")
local P, V = UDim2.fromOffset, Vector2.new
local Effects = {}
local function measured(layer)
    return layer.AbsoluteSize.X > 0 and layer.AbsoluteSize.Y > 0
end
local function center(layer, obj, extent)
    local delta = obj.AbsolutePosition + obj.AbsoluteSize * 0.5 - layer.AbsolutePosition
    return delta * extent / layer.AbsoluteSize
end
local function sprite(source, layer)
    local pic = Instance.new("ImageLabel")
    pic.BackgroundTransparency = 1
    pic.Image = source.Image
    pic.ImageColor3 = source.ImageColor3
    pic.ImageRectOffset = source.ImageRectOffset
    pic.ImageRectSize = source.ImageRectSize
    pic.ScaleType = Enum.ScaleType.Fit
    pic.AnchorPoint = V(0.5, 0.5)
    pic.ZIndex = 10
    pic.Parent = layer
    return pic
end
local function noop() end
-- The same arc supports a card-to-slot flight and a slot-to-hero merge.
function Effects.arc(layer, extent, source, target, duration, lift, initial, final, arrive, makeFlyer)
    if Gui.ReducedMotionEnabled or duration <= 0 or not measured(layer) then
        if arrive then
            arrive()
        end
        return noop
    end
    local bounds = layer.AbsoluteSize
    local a, z = center(layer, source, extent), center(layer, target, extent)
    local control = (a + z) * 0.5 - V(0, lift)
    -- A factory can draw a fresh decorative group, with proportional children.
    local flyer = if makeFlyer then makeFlyer(layer) else sprite(source, layer)
    assert(
        flyer:IsA("GuiObject") and flyer.Parent == layer,
        "Return a new GuiObject parented to the effects layer"
    )
    flyer.AnchorPoint = V(0.5, 0.5)
    flyer.ZIndex = 10
    flyer.Position = P(a.X, a.Y)
    flyer.Size = P(initial, initial)
    local start, link = os.clock(), nil
    local function stop()
        if link then
            link:Disconnect()
            link = nil
        end
        flyer:Destroy()
    end
    link = Run.PreRender:Connect(function()
        if not layer:IsDescendantOf(game) or not flyer.Parent or not target:IsDescendantOf(game) then
            stop()
            return
        end
        local u = math.clamp((os.clock() - start) / duration, 0, 1)
        if u >= 1 or Gui.ReducedMotionEnabled or layer.AbsoluteSize ~= bounds then
            stop()
            if arrive then
                arrive()
            end
            return
        end
        local t = TS:GetValue(u, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        local pt = a * (1 - t) ^ 2 + control * (2 * t * (1 - t)) + z * t ^ 2
        local pixels = initial + (final - initial) * t + math.sin(t * math.pi) * 19
        flyer.Position = P(pt.X, pt.Y)
        flyer.Size = P(pixels, pixels)
        flyer.Rotation = math.sin(u * math.pi) * 18
        local fade = math.max(0, (u - 0.78) * 4)
        if flyer:IsA("ImageLabel") then
            flyer.ImageTransparency = fade
        elseif flyer:IsA("CanvasGroup") then
            flyer.GroupTransparency = fade
        end
    end)
    return stop
end
-- Stagger three visible socket sprites. Completion is visual only.
-- Keep the authoritative reply and the reveal decision in the caller.
function Effects.merge(layer, extent, sources, hero, arrived)
    assert(#sources == 3, "Expected three socket images")
    if Gui.ReducedMotionEnabled then
        if arrived then
            arrived()
        end
        return noop
    end
    local cancelled, remaining, stops = false, 3, {}
    local function stop()
        cancelled = true
        for _, cancel in ipairs(stops) do
            cancel()
        end
        table.clear(stops)
    end
    local function finishOne()
        remaining -= 1
        if remaining == 0 and not cancelled and arrived then
            arrived()
        end
    end
    for i, source in ipairs(sources) do
        task.delay((i - 1) * 0.075, function()
            if cancelled then
                return
            end
            if
                not (layer:IsDescendantOf(game) and hero:IsDescendantOf(game) and source:IsDescendantOf(game))
                or layer.AbsoluteSize.X * layer.AbsoluteSize.Y == 0
            then
                stop()
                return
            end
            table.insert(
                stops,
                Effects.arc(layer, extent, source, hero, 0.44, i == 2 and 24 or 66, 72, 23, finishOne)
            )
        end)
    end
    return stop
end

-- Start only after the server has accepted the result. Uses a native UIStroke.
function Effects.ring(layer, extent, hero, tint)
    if Gui.ReducedMotionEnabled or not measured(layer) then
        return noop
    end
    local p = center(layer, hero, extent)
    local shape = Instance.new("Frame")
    shape.Name = "Ring"
    shape.Position = P(p.X, p.Y)
    shape.AnchorPoint = V(0.5, 0.5)
    shape.Size = P(40, 40)
    shape.BackgroundTransparency = 1
    local rounded = Instance.new("UICorner")
    rounded.CornerRadius = UDim.new(0.5, 0)
    rounded.Parent = shape
    local rim = Instance.new("UIStroke")
    rim.Thickness = 14
    rim.Color = tint or Color3.fromHex("fffbc0")
    rim.Parent = shape
    shape.Parent = layer
    local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local grow = TS:Create(shape, info, { Size = P(372, 372) })
    local fade = TS:Create(rim, info, { Transparency = 1, Thickness = 1 })
    local function stop()
        shape:Destroy()
    end
    fade.Completed:Once(stop)
    grow:Play()
    fade:Play()
    return stop
end

-- Scatter two caller-supplied images.
function Effects.reward(layer, extent, art, star, tall)
    if Gui.ReducedMotionEnabled then
        return noop
    end
    local mid = extent * 0.5
    local particles = {}
    for j = 1, 26 do
        local a = j * math.pi * 2 / 26
        local u = V(math.cos(a), math.sin(a))
        local pic = sprite(j % 3 == 0 and art or star, layer)
        particles[j] = pic
        local goal = mid + u * (j % 2 == 0 and 330 or 260) * (tall and 0.77 or 1)
        local size = j % 3 == 0 and 49 or 21 + j % 4 * 5
        pic.Size = P(3, 3)
        pic.Position = P(mid.X, mid.Y)
        local life = 0.38 + (j % 4) * 0.055
        local t = TS:Create(pic, TweenInfo.new(life, Enum.EasingStyle.Quart), {
            Size = P(size, size),
            Position = P(goal.X, goal.Y),
            Rotation = j % 2 == 0 and -69 or 61,
        })
        t.Completed:Once(function(state)
            if state ~= Enum.PlaybackState.Completed or not pic.Parent then
                return
            end
            local fade = TS:Create(pic, TweenInfo.new(0.39, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                ImageTransparency = 1,
                Position = P(goal.X + 18 * u.X, goal.Y + 43),
                Size = P(7, 7),
            })
            fade.Completed:Once(function()
                pic:Destroy()
            end)
            fade:Play()
        end)
        t:Play()
    end
    return function()
        for _, pic in ipairs(particles) do
            pic:Destroy()
        end
    end
end
-- A vertical ScrollingFrame with a single unrotated page and no layout on the scroller.
function Effects.pager(scroll, page, motion)
    local home = page.Position
    local prior = nil
    return function(delta, scale, render)
        if prior then
            prior:Destroy()
            prior = nil
        end
        motion.cancel(scroll)
        motion.cancel(page)
        local old = page:Clone()
        old.Name = "Previous"
        old.Position = page.Position - P(0, scroll.CanvasPosition.Y / math.max(0.01, scale))
        old.Parent = scroll
        prior = old
        local dir = math.sign(delta)
        local distance = page.Size.X.Offset + 38
        render()
        scroll.CanvasPosition = V(0, 0)
        page.Position = home + P(dir * distance, 0)
        motion.to(
            old,
            0.36,
            { Position = old.Position - P(dir * distance, 0) },
            Enum.EasingStyle.Cubic,
            nil,
            function()
                if prior == old then
                    prior = nil
                end
                old:Destroy()
            end
        )
        motion.to(page, 0.36, { Position = home }, Enum.EasingStyle.Cubic)
    end
end
function Effects.notice(scale, visible)
    if Gui.ReducedMotionEnabled then
        return noop
    end
    local base = scale.Scale
    local link
    local function stop()
        if not link then
            return
        end
        link:Disconnect()
        link = nil
        if scale.Parent then
            scale.Scale = base
        end
    end
    link = Run.PreRender:Connect(function()
        if not scale:IsDescendantOf(game) then
            stop()
            return
        end
        local active = not Gui.ReducedMotionEnabled and visible()
        scale.Scale = if active then base * (1 + math.max(0, math.cos(time() * 3.6)) ^ 6 * 0.108) else base
    end)
    return stop
end
return table.freeze(Effects)
