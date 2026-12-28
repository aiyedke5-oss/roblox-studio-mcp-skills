-- Separate state per binding and explicit disposal.
local TS = game:GetService("TweenService")
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Back, Quad = Enum.EasingStyle.Back, Enum.EasingStyle.Quad
local Out, In = Enum.EasingDirection.Out, Enum.EasingDirection.In
local Motion = {}
local tracks = setmetatable({}, { __mode = "k" })
local function still()
    return Gui.ReducedMotionEnabled
end
local function cancel(target)
    local t = tracks[target]
    tracks[target] = nil
    if t then
        t:Cancel()
    end
end
-- One channel per instance. Group simultaneous goals or give each effect its own child.
local function to(target, duration, goal, style, dir, arrive)
    cancel(target)
    if still() then
        for k, v in pairs(goal) do
            target[k] = v
        end
        if arrive then
            arrive()
        end
        return
    end
    local t = TS:Create(target, TweenInfo.new(duration, style or Quad, dir or Out), goal)
    tracks[target] = t
    t.Completed:Once(function(state)
        if tracks[target] ~= t then
            return
        end
        tracks[target] = nil
        if state == Enum.PlaybackState.Completed and arrive and target.Parent then
            arrive()
        end
    end)
    t:Play()
    return t
end
Motion.to = to
Motion.cancel = cancel
function Motion.pop(scale, start, seconds, rest)
    cancel(scale)
    if not still() then
        scale.Scale = start
    end
    to(scale, seconds or 0.32, { Scale = rest or 1 }, Back)
end
function Motion.pulse(scale, rest)
    local base = rest or 1
    to(scale, 0.092, { Scale = base * 1.16 }, Quad, Out, function()
        to(scale, 0.225, { Scale = base }, Back)
    end)
end
-- Bind once. The view owns its displayed value. Supply an authoritative new total.
function Motion.counter(label, initial, format)
    local meter = Instance.new("NumberValue")
    local live = true
    local function render(value)
        if live then
            label.Text = if format then format(value) else tostring(math.round(value))
        end
    end
    meter.Name = "Reading"
    meter.Value = initial
    meter.Parent = label
    render(initial)
    local changed = meter.Changed:Connect(render)
    local destroying
    local function dispose()
        if not live then
            return
        end
        live = false
        destroying:Disconnect()
        changed:Disconnect()
        cancel(meter)
        meter:Destroy()
    end
    destroying = label.Destroying:Connect(dispose)
    local function update(goal, up)
        if not live then
            return
        end
        local growing = goal > meter.Value
        to(meter, 0.47, { Value = goal }, Enum.EasingStyle.Cubic, Out, function()
            if live and growing and up then
                up()
            end
        end)
    end
    return update, dispose
end
-- Window is centre-anchored in a sized Fit frame. Fit owns the responsive scale.
function Motion.window(window, visible, done)
    local s = window.Motion
    local xy = UDim2.fromScale
    cancel(s)
    cancel(window)
    if visible then
        if not window.Visible and not still() then
            s.Scale = 0.73
            window.Position = xy(0.5, 0.56)
        end
        window.Visible = true
        to(window, 0.32, { Position = xy(0.5, 0.5) })
        to(s, 0.385, { Scale = 1 }, Back, Out, done)
    else
        to(s, 0.178, { Scale = 0.61 }, Back, In)
        to(window, 0.18, { Position = xy(0.5, 0.565) }, Quad, In, function()
            window.Visible = false
            if done then
                done()
            end
        end)
    end
end
-- A shared tooltip owner should only hide the tooltip it opened.
function Motion.bind(button, activate, opts)
    opts = opts or {}
    local scale = button:FindFirstChild("Press")
    assert(scale and scale:IsA("UIScale"), "expected a UIScale named Press before binding")
    local disposed = false
    local hovering, focused, held, serial = false, false, nil, 0
    local links, ending = {}, nil
    local function on(signal, fn)
        table.insert(links, signal:Connect(fn))
    end
    local function allowed()
        return not disposed
            and button.Visible
            and button.Interactable
            and (not opts.enabled or opts.enabled())
    end
    local function paint(release)
        local over = (hovering or focused) and allowed()
        local power = if held then (opts.heldScale or 0.913) elseif over then (opts.hoverScale or 1.048) else 1
        local seconds = if held
            then (opts.pressTime or 0.072)
            elseif release then (opts.releaseTime or 0.24)
            else (opts.hoverTime or 0.15)
        to(
            scale,
            seconds,
            { Scale = power * (opts.rest and opts.rest() or 1) },
            held and Quad or (opts.returnStyle or Back)
        )
        if opts.paint then
            opts.paint(over, held ~= nil)
        end
    end
    local function change()
        serial += 1
        paint(false)
        if not opts.hint then
            return
        end
        if not hovering and not focused then
            opts.hint(false)
            return
        end
        local key = serial
        task.delay(0.26, function()
            if key == serial and not held and allowed() and button.Parent then
                opts.hint(true)
            end
        end)
    end
    on(button.MouseEnter, function()
        if Input.PreferredInput ~= Enum.PreferredInput.Touch then
            hovering = true
            change()
        end
    end)
    on(button.MouseLeave, function()
        hovering = false
        change()
    end)
    on(button.SelectionGained, function()
        focused = true
        change()
    end)
    on(button.SelectionLost, function()
        focused = false
        change()
    end)
    on(button.InputBegan, function(key)
        if held or not allowed() then
            return
        end
        if
            key.UserInputType ~= Enum.UserInputType.MouseButton1
            and key.UserInputType ~= Enum.UserInputType.Touch
            and key.KeyCode ~= Enum.KeyCode.ButtonA
        then
            return
        end
        serial += 1
        held = key
        if opts.hint then
            opts.hint(false)
        end
        paint(false)
        ending = key:GetPropertyChangedSignal("UserInputState"):Connect(function()
            local state = key.UserInputState
            if state ~= Enum.UserInputState.End and state ~= Enum.UserInputState.Cancel then
                return
            end
            ending:Disconnect()
            ending = nil
            held = nil
            paint(true)
        end)
    end)
    local function releaseIfInactive()
        if not button.Interactable or not button.Visible then
            serial += 1
            if ending then
                ending:Disconnect()
                ending = nil
            end
            held, hovering, focused = nil, false, false
            if opts.hint then
                opts.hint(false)
            end
            paint(true)
        end
    end
    on(button:GetPropertyChangedSignal("Visible"), releaseIfInactive)
    on(button:GetPropertyChangedSignal("Interactable"), releaseIfInactive)
    on(button.Activated, function(...)
        if allowed() then
            activate(...)
        end
    end)
    local function dispose()
        if disposed then
            return
        end
        disposed = true
        serial += 1
        for _, link in links do
            link:Disconnect()
        end
        if ending then
            ending:Disconnect()
        end
        cancel(scale)
        held, hovering, focused = nil, false, false
        if scale.Parent then
            scale.Scale = if opts.rest then opts.rest() else 1
            if opts.paint then
                opts.paint(false, false)
            end
        end
        if opts.hint then
            opts.hint(false)
        end
    end
    on(button.Destroying, dispose)
    return dispose
end
-- The fill is a left-anchored child of the track. Keep its vertical sizing.
function Motion.progress(fill, value, maximum, seconds, arrived)
    local ratio = if maximum > 0 then math.clamp(value / maximum, 0, 1) else 0
    local y = fill.Size.Y
    local goal = UDim2.new(ratio, 0, y.Scale, y.Offset)
    if seconds == 0 then
        cancel(fill)
        fill.Size = goal
        if arrived then
            arrived()
        end
        return
    end
    return to(fill, seconds or 0.47, { Size = goal }, Enum.EasingStyle.Cubic, Out, arrived)
end

-- Use entrance-only scales. Stop before closing, rebuilding or replaying.
function Motion.stagger(scales, options)
    local opts = options or {}
    local active = true
    local bases = {}
    local pending = {}
    local function stop()
        if not active then
            return
        end
        active = false
        for _, thread in pairs(pending) do
            task.cancel(thread)
        end
        table.clear(pending)
        for scale, base in pairs(bases) do
            cancel(scale)
            if scale.Parent then
                scale.Scale = base
            end
        end
        table.clear(bases)
    end
    if still() or opts.amount == 0 then
        return stop
    end
    for i, scale in ipairs(scales) do
        local base = scale.Scale
        bases[scale] = base
        cancel(scale)
        scale.Scale = base * (1 - (1 - (opts.from or 0.69)) * math.clamp(opts.amount or 1, 0, 1))
        local delay = if opts.delayFor then opts.delayFor(i) else 0.045 + 0.026 * i
        pending[i] = task.delay(delay, function()
            pending[i] = nil
            if not active or not scale.Parent then
                return
            end
            to(scale, opts.seconds or 0.31, { Scale = base }, Back, Out, function()
                bases[scale] = nil
            end)
        end)
    end
    return stop
end

-- Move an independent decorative child. The target button and layout stay fixed.
function Motion.follow(button, child, travel, degrees)
    local home, rotation = child.Position, child.Rotation
    local links = {}
    local function reset()
        if child.Parent then
            to(child, 0.19, { Position = home, Rotation = rotation }, Back)
        end
    end
    local function move(x, y)
        if still() or Input.PreferredInput == Enum.PreferredInput.Touch or not button.Interactable then
            reset()
            return
        end
        local p, size = button.AbsolutePosition, button.AbsoluteSize
        if size.X < 1 or size.Y < 1 then
            return
        end
        -- MouseMoved includes the top bar. AbsolutePosition uses the GUI origin.
        local inset = Gui:GetGuiInset()
        x, y = x - inset.X, y - inset.Y
        local dx = math.clamp(2 * (x - p.X) / size.X - 1, -1, 1)
        local dy = math.clamp(2 * (y - p.Y) / size.Y - 1, -1, 1)
        local reach = travel or 3
        to(child, 0.12, {
            Position = home + UDim2.fromOffset(dx * reach, dy * reach),
            Rotation = rotation + dx * (degrees or 4),
        }, Quad)
    end
    local function bind(signal, fn)
        table.insert(links, signal:Connect(fn))
    end
    local function stop()
        for _, link in ipairs(links) do
            link:Disconnect()
        end
        table.clear(links)
        cancel(child)
        if child.Parent then
            child.Position, child.Rotation = home, rotation
        end
    end
    bind(button.MouseMoved, move)
    bind(button.MouseLeave, reset)
    bind(button:GetPropertyChangedSignal("Interactable"), reset)
    bind(Gui:GetPropertyChangedSignal("ReducedMotionEnabled"), reset)
    bind(button.Destroying, stop)
    bind(child.Destroying, stop)
    return stop
end
return table.freeze(Motion)
