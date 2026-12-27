-- Minimal interaction probe only. Design your own geometry and styling.
local pg = game:GetService("Players").LocalPlayer.PlayerGui
assert(not pg:FindFirstChild("InputStudy"))
local g = Instance.new("ScreenGui")
g.Name = "InputStudy"
g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
g.DisplayOrder = 99
g.Parent = pg
local s = Surface.withStyle({ ink = "201d19", font = Enum.Font.BuilderSansBold })
local fit = s.center(s.box(g, "Fit", 0, 0, 460, 220, 1), 0, 0)
fit.Position = UDim2.fromScale(0.5, 0.5)
local scale = s.scale(fit)
local function layout()
    scale.Scale = math.min(1.4, g.AbsoluteSize.X * 0.9 / 460, g.AbsoluteSize.Y * 0.8 / 220)
end
layout()
g:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
local w = s.center(s.box(fit, "Window", 0, 0, 460, 220, 1, "302d29", 8), 230, 110)
s.scale(w, "Motion")
w.Visible = false
local value = s.text(w, "Seconds", "0", 30, 12, 310, 88, 48, 4)

local read = Motion.counter(value, 0)
local track = s.box(w, "Track", 28, 92, 404, 9, 3, "534f47", 3)
local fill = s.box(track, "Fill", 0, 0, 0, 9, 4, "ffd78c", 3)
local enters, followers, stopEntry = {}, {}, nil
local plate = { "f6eddb", "e0d5bf", "c2b7a4", "81796a", "fff7eb" }
local function key(host, n, label, x, y, width, fn)
    local b = s.button(host, n, x, y, width, 66, 5)
    s.plate(b, plate, 7, 5)
    s.text(b, "Caption", label, 0, 0, width, 60, 23, 6, "24231e", nil, 0)
    Motion.bind(b, fn)
    return b
end
local open
local function show(on)
    open.Visible = false
    if stopEntry then
        stopEntry()
    end
    for _, stop in ipairs(followers) do
        stop()
    end
    table.clear(followers)
    if on then
        stopEntry = Motion.stagger(enters)
        for i = 1, 3 do
            local b = w["Time" .. i]
            table.insert(followers, Motion.follow(b, b.Caption, 4, 5))
        end
    end
    Motion.window(w, on, function()
        open.Visible = not on
    end)
end
open = key(fit, "Open", "Timer", 230, 110, 140, function()
    show(true)
end)
key(w, "Close", "Close", 390, 52, 104, function()
    show(false)
end)
local selected
for i, n in ipairs({ 15, 30, 60 }) do
    local b
    b = key(w, "Time" .. i, n .. " s", 90 + (i - 1) * 140, 151, 124, function()
        if selected then
            selected.Caption.Text = selected:GetAttribute("Rest")
        end
        selected = b
        b.Caption.Text = "[" .. n .. " s]"
        read(n)
        Motion.progress(fill, n, 60)
    end)
    table.insert(enters, s.scale(b.Caption, "Entrance"))
    b:SetAttribute("Rest", n .. " s")
end
show(true)
