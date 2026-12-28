-- Client only. The caller owns all instances and the modal input context.
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local function scope(owner, finish)
    local links, live = {}, true
    local function connect(signal, fn)
        table.insert(links, signal:Connect(fn))
    end
    local function close()
        if not live then
            return
        end
        live = false
        for _, link in links do
            link:Disconnect()
        end
        table.clear(links)
        if finish then
            finish()
        end
    end
    connect(owner.Destroying, close)
    return connect, close, function()
        return live
    end
end

-- rows contains {button=..., page=...}. Avoid destroying pages while switching.
local function tabs(owner, rows, initial, changed)
    assert(rows[initial], "unknown initial tab")
    local connect, close, alive = scope(owner)
    local chosen
    local function selectTab(index)
        if not alive() or not rows[index] or index == chosen then
            return false
        end
        local focus = Gui.SelectedObject
        local move = focus
            and chosen
            and (focus == rows[chosen].page or focus:IsDescendantOf(rows[chosen].page))
        chosen = index
        for i, row in ipairs(rows) do
            row.page.Visible = i == index
            row.button:SetAttribute("SelectedTab", i == index)
        end
        if move then
            Gui.SelectedObject = rows[index].button
        end
        changed(index)
        return true
    end
    for i, row in ipairs(rows) do
        connect(row.button.Activated, function()
            selectTab(i)
        end)
    end
    selectTab(initial)
    return selectTab, close
end

-- Integer ticks in [0,steps]. Paint receives (tick,fraction), including initial mount.
-- The left-anchored fill must share an unrotated parent rail, with no inset padding.
local function slider(rail, fill, minus, plus, steps, initial, paint)
    assert(steps > 0 and steps % 1 == 0)
    local connect, close, alive = scope(rail)
    local tick, drag
    local function enabled()
        return alive() and rail.Visible and rail.Interactable
    end
    local function cancelDrag()
        drag = nil
    end
    connect(rail:GetPropertyChangedSignal("Visible"), cancelDrag)
    connect(rail:GetPropertyChangedSignal("Interactable"), cancelDrag)
    local function set(value)
        if not alive() or value ~= value then
            return false
        end
        local n = math.clamp(math.round(value), 0, steps)
        if n == tick then
            return false
        end
        tick = n
        fill.Size = UDim2.new(n / steps, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
        paint(n, n / steps)
        return true
    end
    local function position(pointer)
        local width = rail.AbsoluteSize.X
        if width > 0 then
            set((pointer.Position.X - rail.AbsolutePosition.X) * steps / width)
        end
    end
    local mouse = Enum.UserInputType.MouseButton1
    local touch = Enum.UserInputType.Touch
    connect(rail.InputBegan, function(event)
        if not drag and enabled() and (event.UserInputType == mouse or event.UserInputType == touch) then
            drag = event
            position(event)
        end
    end)
    connect(Input.InputChanged, function(event)
        if not drag then
            return
        end
        if not rail.Interactable or not rail.Visible or drag.UserInputState == Enum.UserInputState.Cancel then
            drag = nil
        elseif
            event == drag
            or (drag.UserInputType == mouse and event.UserInputType == Enum.UserInputType.MouseMovement)
        then
            position(event)
        end
    end)
    connect(Input.InputEnded, function(event)
        if drag and (event == drag or (drag.UserInputType == mouse and event.UserInputType == mouse)) then
            drag = nil
        end
    end)
    connect(Input.WindowFocusReleased, cancelDrag)
    connect(minus.Activated, function()
        if enabled() then
            set(tick - 1)
        end
    end)
    connect(plus.Activated, function()
        if enabled() then
            set(tick + 1)
        end
    end)
    set(initial)
    return set, close
end

-- Button focus and hover are independent. Touch users need the same text on the page.
local function hint(button, label)
    local hover, focus = false, Gui.SelectedObject == button
    local function draw()
        label.Visible = button.Visible and button.Interactable and (hover or focus)
    end
    local connect, close = scope(button, function()
        label.Visible = false
    end)
    local function reset()
        hover = false
        focus = Gui.SelectedObject == button
        draw()
    end
    connect(button:GetPropertyChangedSignal("Visible"), reset)
    connect(button:GetPropertyChangedSignal("Interactable"), reset)
    connect(button.MouseEnter, function()
        hover = true
        draw()
    end)
    connect(button.MouseLeave, function()
        hover = false
        draw()
    end)
    connect(button.SelectionGained, function()
        focus = true
        draw()
    end)
    connect(button.SelectionLost, function()
        focus = false
        draw()
    end)
    draw()
    return close
end

-- Use two sibling containers. Hide the old page and return focus before the result callback.
local function dialog(page, overlay, yes, no, decided)
    local visible, prior = page.Visible, Gui.SelectedObject
    local connect, close, alive = scope(overlay, function()
        overlay.Visible = false
        if page.Parent then
            page.Visible = visible
        end
        if Gui.SelectedObject and Gui.SelectedObject:IsDescendantOf(overlay) then
            Gui.SelectedObject = if prior and prior.Parent then prior else nil
        end
    end)
    local function finish(ok)
        if not alive() then
            return
        end
        close()
        decided(ok == true)
    end
    connect(yes.Activated, function()
        finish(true)
    end)
    connect(no.Activated, function()
        finish(false)
    end)
    overlay.Visible = true
    if prior then
        Gui.SelectedObject = no
    end
    page.Visible = false
    return finish, close
end

return table.freeze({ tabs = tabs, slider = slider, hint = hint, dialog = dialog })
