--!strict
-- A single, bounded CanvasGroup outside layout control. Center it before binding.
local tweenService = game:GetService("TweenService")
local gui = game:GetService("GuiService")
local cleanup = require(script.Parent.ConnectionCleanup)
local duration = require(script.Parent.Theme).AnimationDuration.Panel
local bound: { [CanvasGroup]: () -> () } = {}
return function(panel: CanvasGroup, reduce: (() -> boolean)?)
    local previous = bound[panel]
    if previous then
        previous()
    end
    local scope = cleanup(panel)
    local origin = panel.Position
    local hidden = origin + UDim2.fromOffset(0, 12)
    local active: Tween? = nil
    local completion: RBXScriptConnection? = nil
    local target = panel.Visible
    local function cancel()
        if completion then
            completion:Disconnect()
            completion = nil
        end
        if active then
            active:Cancel()
            active:Destroy()
            active = nil
        end
    end
    local function finish()
        panel.Visible = target
        panel.GroupTransparency = if target then 0 else 1
        panel.Position = if target then origin else hidden
        panel:SetAttribute("Transition", if target then "Open" else "Closed")
    end
    local function set(open: boolean, instant: boolean?)
        if not scope.alive() then
            return
        end
        if target == open and not instant then
            return
        end
        target = open
        cancel()
        if instant or gui.ReducedMotionEnabled or (reduce and reduce()) then
            finish()
            return
        end
        panel.Visible = true
        panel:SetAttribute("Transition", if open then "Opening" else "Closing")
        local tween = tweenService:Create(
            panel,
            TweenInfo.new(duration, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
            {
                Position = if open then origin else hidden,
                GroupTransparency = if open then 0 else 1,
            }
        )
        active = tween
        completion = tween.Completed:Connect(function(state)
            if active ~= tween or not scope.alive() then
                return
            end
            cancel()
            if state == Enum.PlaybackState.Completed then
                finish()
            end
        end)
        tween:Play()
    end
    scope.watch(gui:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
        if gui.ReducedMotionEnabled then
            set(target, true)
        end
    end))
    scope.add(function()
        cancel()
        bound[panel] = nil
        panel.Position = origin
        panel.Visible = target
        panel.GroupTransparency = if target then 0 else 1
    end)
    bound[panel] = scope.dispose
    finish()
    return set, scope.dispose
end
