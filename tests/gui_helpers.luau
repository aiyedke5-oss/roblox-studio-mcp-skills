-- Executed by test_gui.py with the installed bundle and read-only audit.
local function signal()
    local callbacks = {}
    return {
        Connect = function(_, callback)
            callbacks[callback] = true
            return {
                Disconnect = function()
                    callbacks[callback] = nil
                end,
            }
        end,
        fire = function(...)
            for fn in callbacks do
                fn(...)
            end
        end,
    }
end
local function point(x, y)
    return { X = x, Y = y }
end
local Vector2 = { new = point }
local UDim2 = {
    fromScale = point,
    fromOffset = point,
    new = function(x)
        return { X = x, Y = { Scale = 1, Offset = 0 } }
    end,
}
local UDim, Color3 = {}, {}
local Enum =
    { EasingStyle = {}, EasingDirection = {}, UserInputType = { Touch = 1 }, UserInputState = { Cancel = 5 } }
local input = { InputChanged = signal(), InputEnded = signal(), WindowFocusReleased = signal() }
local frame = signal()
local gui = { ReducedMotionEnabled = false }
local services = { GuiService = gui, UserInputService = input, RunService = { PreRender = frame } }
local game = {
    GetService = function(_, name)
        return services[name]
    end,
}
local function time()
    return 0
end
local meter
local Instance = {
    new = function()
        meter = {
            Changed = signal(),
            Destroy = function(self)
                self.dead = true
            end,
        }
        return meter
    end,
}
-- BUNDLE

local function crop(x, width)
    return Surface.atlas("icon", point(7, 4), point(10, 8), point(x, 1), point(width, 2))
end
local a, b = crop(1, 2), crop(3, 4)
assert(a.offset.X + a.size.X == b.offset.X and b.offset.X + b.size.X == 10)
assert(a.offset.Y == 2 and a.size.Y == 4 and not pcall(crop, 6, 2))
assert(not pcall(Surface.atlas, "x", point(100, 100), point(2, 2), point(0, 0), point(1, 1)))

local scale = {
    Scale = 0.75,
    Parent = true,
    IsDescendantOf = function()
        return true
    end,
}
local visible = true
local stop = Effects.notice(scale, function()
    return visible
end)
frame.fire()
assert(scale.Scale > 0.75)
visible = false
frame.fire()
assert(scale.Scale == 0.75)
visible = true
gui.ReducedMotionEnabled = true
frame.fire()
assert(scale.Scale == 0.75)
stop()
scale.Scale = 2
stop()
assert(scale.Scale == 2)
gui.ReducedMotionEnabled = false
local arrived = 0
Effects.arc({ AbsoluteSize = point(0, 100) }, nil, nil, nil, 1, 0, 1, 1, function()
    arrived += 1
end)()
assert(arrived == 1)

local label = { Destroying = signal() }
local update, dispose = Motion.counter(label, 2, function(value)
    return "XP " .. value
end)
assert(label.Text == "XP 2")
meter.Changed.fire(9)
assert(label.Text == "XP 9")
dispose()
dispose()
update(10)
meter.Changed.fire(12)
assert(meter.dead and label.Text == "XP 9")

local changes = { Visible = signal(), Interactable = signal() }
local rail = {
    Visible = true,
    Interactable = true,
    Destroying = signal(),
    InputBegan = signal(),
    AbsoluteSize = point(100, 1),
    AbsolutePosition = point(0, 0),
    GetPropertyChangedSignal = function(_, key)
        return changes[key]
    end,
}
local plus = { Activated = signal() }
local tick
local set, close = Selection.slider(
    rail,
    { Size = UDim2.new(0) },
    { Activated = signal() },
    plus,
    10,
    0,
    function(n)
        tick = n
    end
)
local touch = { UserInputType = 1, Position = point(30, 0) }
rail.InputBegan.fire(touch)
assert(tick == 3)
rail.Visible = false
changes.Visible.fire()
plus.Activated.fire()
rail.Visible = true
touch.Position = point(80, 0)
input.InputChanged.fire(touch)
assert(tick == 3)
rail.Interactable = false
plus.Activated.fire()
assert(tick == 3 and set(4))
close()
assert(not set(9))

local function node(kind, name, children)
    return {
        Name = name,
        Visible = true,
        Enabled = true,
        AbsoluteSize = point(100, 100),
        GetChildren = function()
            return children or {}
        end,
        IsA = function(_, class)
            return kind == class or (class == "GuiObject" and kind ~= "ScreenGui")
        end,
        GetFullName = function()
            return "PG." .. name
        end,
    }
end
local icon = node("ImageLabel", "Art")
icon.Image = ""
icon.ImageRectSize = point(4, 0)
icon.GetAttribute = function(_, k)
    return k == "RequiredImage"
end
local button = node("GuiButton", "Claim")
button.Interactable = true
button.AbsoluteSize = point(0, 5)
button.FindFirstAncestorWhichIsA = function()
    return true
end
local hidden = node("Frame", "Hidden", { icon })
hidden.Visible = false
local screen = node("ScreenGui", "Page", { icon, button, hidden })
services.Players = {
    LocalPlayer = {
        PlayerGui = {
            GetFullName = function()
                return "PG"
            end,
            GetChildren = function()
                return { screen }
            end,
        },
    },
}
services.HttpService = {
    JSONEncode = function(_, data)
        return data
    end,
}
local function inspect()
    -- INSPECT
end
local audit = inspect().Page
assert(#audit.missingImages == 1 and audit.partialRects[1] == "Art" and audit.zeroButtons[1] == "Claim")
