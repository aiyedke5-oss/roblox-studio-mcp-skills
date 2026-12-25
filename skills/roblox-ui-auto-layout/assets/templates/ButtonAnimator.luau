--!strict
-- One owner of the decorative UIScale. The hit target and the layout cell never move.
local tweenService = game:GetService("TweenService")
local gui = game:GetService("GuiService")
local input = game:GetService("UserInputService")
local cleanup = require(script.Parent.ConnectionCleanup)
local times = require(script.Parent.Theme).AnimationDuration
local bound: { [GuiButton]: () -> () } = {}
local function bind(button: GuiButton, scale: UIScale, reduce: (() -> boolean)?)
    assert(scale:IsDescendantOf(button) and scale.Parent ~= button, "Use a centered inner face")
    local previous = bound[button]
    if previous then
        previous()
    end
    local scope = cleanup(button)
    local hover, focus = false, gui.SelectedObject == button
    local held: InputObject? = nil
    local base = scale.Scale
    local active: Tween? = nil
    local function refresh()
        if not scope.alive() then
            return
        end
        if active then
            active:Cancel()
            active:Destroy()
            active = nil
        end
        local enabled = button.Interactable and button.Active
        if not enabled then
            held = nil
        end
        local state = if not enabled
            then "Disabled"
            elseif held then "Pressed"
            elseif focus then "Selected"
            elseif hover then "Hover"
            else "Idle"
        button:SetAttribute("MotionState", state)
        local goal = base * (if held then 0.955 elseif enabled and (focus or hover) then 1.025 else 1)
        if gui.ReducedMotionEnabled or (reduce and reduce()) then
            scale.Scale = base
            return
        end
        local info = TweenInfo.new(
            if held then times.Press else times.Hover,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        )
        local tween = tweenService:Create(scale, info, { Scale = goal })
        active = tween
        tween:Play()
    end
    scope.watch(button.MouseEnter:Connect(function()
        hover = input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
        refresh()
    end))
    scope.watch(button.MouseLeave:Connect(function()
        hover = false
        refresh()
    end))
    scope.watch(button.SelectionGained:Connect(function()
        focus = true
        refresh()
    end))
    scope.watch(button.SelectionLost:Connect(function()
        focus = false
        held = nil
        refresh()
    end))
    scope.watch(button.InputBegan:Connect(function(key)
        if
            key.UserInputType == Enum.UserInputType.MouseButton1
            or key.UserInputType == Enum.UserInputType.Touch
            or key.KeyCode == Enum.KeyCode.ButtonA
        then
            held = key
            refresh()
        end
    end))
    scope.watch(input.InputEnded:Connect(function(key)
        if key == held then
            held = nil
            refresh()
        end
    end))
    scope.watch(input.WindowFocusReleased:Connect(function()
        held = nil
        hover = false
        refresh()
    end))
    scope.watch(input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
        hover = false
        held = nil
        refresh()
    end))
    for _, prop in { "Active", "Interactable" } do
        scope.watch(button:GetPropertyChangedSignal(prop):Connect(refresh))
    end
    scope.watch(gui:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(refresh))
    scope.add(function()
        if active then
            active:Cancel()
            active:Destroy()
        end
        bound[button] = nil
        scale.Scale = base
        button:SetAttribute("MotionState", nil)
    end)
    bound[button] = scope.dispose
    refresh()
    return scope.dispose, refresh
end
return bind
