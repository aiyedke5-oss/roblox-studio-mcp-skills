-- Prepend local Controls = (function() ...Selection.luau... end)() on a Play client.
local gui = Instance.new("ScreenGui")
gui.Name = "ControlCheck"
gui.DisplayOrder = 100
local function item(class, parent, name, x, y, w)
    local a = Instance.new(class)
    a.Name = name
    a.Size = UDim2.fromOffset(w or 72, 50)
    a.Position = UDim2.fromOffset(x or 0, y or 0)
    a.Parent = parent
    return a
end
local page = item("Frame", gui, "Page", 60, 90, 500)
local first = item("TextButton", page, "First")
local last = item("TextButton", page, "Last", 85)
local a = item("Frame", page, "A", 0, 60)
local b = item("Frame", page, "B", 85, 60)
local tip = item("TextLabel", page, "Tip", 175)
local rail = item("TextButton", page, "Rail", 80, 120, 240)
local fill = item("Frame", rail, "Fill")
local less = item("TextButton", page, "Less", 0, 120)
local more = item("TextButton", page, "More", 330, 120)
local modal = item("Frame", gui, "Modal", 60, 90, 160)
local yes = item("TextButton", modal, "Yes")
local no = item("TextButton", modal, "No", 80)
gui.Parent = game.Players.LocalPlayer.PlayerGui
local ok, err = pcall(function()
    local current, n, painted, clicks = 0, 0, 0, 0
    local choose, unbind = Controls.tabs(
        page,
        { { button = first, page = a }, { button = last, page = b } },
        1,
        function(index)
            current = index
        end
    )
    assert(
        current == 1
            and a.Visible
            and not b.Visible
            and choose(2)
            and not choose(2)
            and b.Visible
            and not a.Visible
    )
    local set, release = Controls.slider(rail, fill, less, more, 10, 5, function(value)
        n = value
        painted += 1
    end)
    assert(n == 5 and set(87) and n == 10 and not set(10) and set(-2) and n == 0 and painted == 3)
    local hide = Controls.hint(last, tip)
    local service = game:GetService("GuiService")
    local old = service.SelectedObject
    service.SelectedObject = last
    task.wait()
    assert(tip.Visible)
    local finish, dispose = Controls.dialog(page, modal, yes, no, function(accept)
        assert(accept)
        clicks += 1
    end)
    assert(service.SelectedObject == no and modal.Visible and not page.Visible)
    finish(true)
    finish(false)
    dispose()
    assert(page.Visible and not modal.Visible and service.SelectedObject == last and clicks == 1)
    service.SelectedObject = old
    hide()
    release()
    unbind()
    assert(not tip.Visible and not choose(1) and not set(4) and n == 0 and current == 2)
end)
gui:Destroy()
assert(ok, tostring(err))
return "selection checks passed"
