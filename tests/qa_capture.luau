-- The CLI test inlines the read-only capture here. No engine or UI behavior is inferred.
local function node(class, name, parent)
    local gui = class == "Frame" or class == "ScrollingFrame" or class == "TextButton" or class == "TextLabel"
    local obj = {
        Name = name,
        Parent = parent,
        children = {},
        Active = true,
        Interactable = true,
        Visible = true,
        Enabled = true,
        Rotation = 0,
        Text = "label",
        TextTransparency = 0,
        TextFits = true,
        ScreenInsets = { Name = "CoreUISafeInsets" },
        DisplayOrder = 1,
        AbsolutePosition = { X = 0, Y = 0 },
        AbsoluteSize = { X = 50, Y = 50 },
    }
    if parent then
        table.insert(parent.children, obj)
    end
    function obj:GetChildren()
        return self.children
    end
    function obj:IsDescendantOf(root)
        return parent ~= nil and (parent == root or parent:IsDescendantOf(root))
    end
    function obj:IsA(kind)
        return kind == class
            or (kind == "GuiObject" and gui)
            or (kind == "GuiButton" and class == "TextButton")
            or (kind == "BasePart" and class == "SpawnLocation")
    end
    return obj
end
local function point(x, y)
    return setmetatable({ X = x, Y = y }, {
        __add = function(a, b)
            return point(a.X + b.X, a.Y + b.Y)
        end,
        __sub = function(a, b)
            return point(a.X - b.X, a.Y - b.Y)
        end,
    })
end
local game = node("DataModel", "Game")
local workspace = node("Workspace", "Workspace", game)
local pg = node("PlayerGui", "private", game)
local player = {
    FindFirstChildOfClass = function()
        return pg
    end,
}
local client = true
function game:GetService(name)
    if name == "Players" then
        return { LocalPlayer = if client then player else nil }
    end
    assert(name == "RunService")
    return {
        IsStudio = function()
            return true
        end,
        IsClient = function()
            return client
        end,
        IsEdit = function()
            return false
        end,
    }
end
local function version()
    return "offline"
end
local function place(kind, name, parent, x, y, w, h)
    local n = node(kind, name, parent)
    n.AbsolutePosition, n.AbsoluteSize = point(x, y), point(w, h)
    return n
end
local capture = (function()
    -- CAPTURE_BODY
end)()
local screen = place("ScreenGui", "Inventory", pg, 0, 0, 320, 240)
local first = place("TextButton", "Buy", screen, 10, 5, 70, 45)
local second = place("TextButton", "Buy", screen, 100, 5, 65, 46)
local label = place("TextLabel", "Cost", screen, 180, 5, 70, 46)
local scroll = place("ScrollingFrame", "List", screen, 0, 60, 300, 150)
scroll.AbsoluteCanvasSize = point(300, 500)
scroll.CanvasPosition = point(0, 10)
scroll.AbsoluteWindowSize = point(300, 150)
scroll.ScrollingEnabled = true
local item = place("TextButton", "Last", scroll, 25, 440, 150, 50)
local clipped = place("Frame", "Clip", screen, 10, 90, 130, 50)
clipped.ClipsDescendants = true
local inside = place("TextButton", "Slot", clipped, 12, 90, 120, 45)
local opts = { id = "mock", actions = { first }, labels = { label } }
local report = capture({ screen, screen }, opts)
assert(report.scan.metrics.buttons == 4 and #report.scan.issues == 0 and not report.scan.partial)
assert(report.scan.metrics.scanned == 8 and report.scan.metrics.required == 2)
second.AbsolutePosition = point(12, 2)
second.AbsoluteSize = point(20, 20)
second.NextSelectionRight = label
label.TextFits = false
item.AbsolutePosition = point(25, 575)
inside.AbsolutePosition = point(15, 125)
local function issues()
    local result = {}
    for _, issue in capture({ screen }, opts).scan.issues do
        assert(not issue.path:find("private"))
        result[issue.code] = true
    end
    return result
end
local bad = issues()
assert(bad.CLIP and bad.OVERLAP and bad.SCROLL and bad.TOUCH and bad.FOCUS and bad.TEXT)
clipped.Visible = false
first.Active = false
second.Visible = false
label.Text = ""
local hidden = issues()
assert(not hidden.CLIP and not hidden.OVERLAP and not hidden.TOUCH and hidden.ACTION and hidden.LABEL)
assert(capture({ screen }, { id = "cap", limit = 2 }).scan.partial)
assert(not pcall(capture, { screen }, { id = "cap", limit = math.huge }))
client = false
assert(issues().UI_CONTEXT)
local spawn = node("SpawnLocation", "Harbor", workspace)
spawn.Anchored = false
spawn.CanCollide = true
spawn.Transparency = 0.5
local emitter = node("ParticleEmitter", "Mist", spawn)
emitter.Rate, emitter.TimeScale = 40, 0
local world = capture({ workspace }, { id = "world" })
assert(world.scan.metrics.emissionRate == 40 and world.scan.metrics.unanchored == 1)
assert(world.scan.metrics.transparent == 1 and world.scan.metrics.enabledSpawns == 1)
assert(world.scan.issues[1].code == "SPAWN" and world.scan.issues[2].code == "FROZEN")
assert(not spawn.Anchored and #workspace.children == 1)
print("QA capture bounds, visibility, controls and world evidence passed in a mock")
