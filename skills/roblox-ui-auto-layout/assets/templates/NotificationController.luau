--!strict
-- One inline notification. A new message supersedes the previous one.
local gui = game:GetService("GuiService")
local service = game:GetService("TweenService")
local cleanup = require(script.Parent.ConnectionCleanup)
local theme = require(script.Parent.Theme)
return function(label: TextLabel, reduce: (() -> boolean)?)
    local scope = cleanup(label)
    local active: Tween? = nil
    local function reset()
        if active then
            active:Cancel()
            active:Destroy()
            active = nil
        end
        label.TextTransparency = 0
    end
    scope.watch(gui:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(reset))
    scope.add(reset)
    local function show(message: string, tone: Color3, emphasize: boolean)
        if not scope.alive() then
            return
        end
        reset()
        label.Text = message
        label.TextColor3 = tone
        if emphasize and not gui.ReducedMotionEnabled and not (reduce and reduce()) then
            label.TextTransparency = 0.42
            local tween = service:Create(
                label,
                TweenInfo.new(theme.AnimationDuration.Reward, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { TextTransparency = 0 }
            )
            active = tween
            tween:Play()
        end
    end
    return show, scope.dispose
end
