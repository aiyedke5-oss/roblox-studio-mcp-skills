-- Offline arithmetic, state transitions, spatial-query calls and negative controls only.
local V
local mt = {
    __add = function(a, b)
        return V(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
    end,
    __sub = function(a, b)
        return V(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
    end,
    __mul = function(a, b)
        return V(a.X * b, a.Y * b, a.Z * b)
    end,
    __unm = function(a)
        return V(-a.X, -a.Y, -a.Z)
    end,
}
V = function(x, y, z)
    return setmetatable({
        X = x,
        Y = y,
        Z = z,
        Magnitude = math.sqrt(x * x + y * y + z * z),
        Lerp = function(a, b, t)
            return a + (b - a) * t
        end,
    }, mt)
end
local Vector3 = { new = V, yAxis = V(0, 1, 0) }
local function typeof(v)
    if getmetatable(v) == mt then
        return "Vector3"
    end
    return type(v)
end
local leash = (function()
    -- LEASH_BODY
end)()
local home = V(0, 3, 0)
local settings = { radius = 9, aggro = 7, speed = 8, stop = 1 }
local agent = leash.new(home, { V(2, 3, 0), V(2, 3, 2) }, settings)
local idle = leash.new(home, {}, settings)
assert(select(2, idle:step(0.1, {})) == "Idle")
local pos, state, id = agent:step(0.25, { V(10, 3, 0) })
assert(pos.X == 2 and state == "Patrol" and not id)
pos, state, id = agent:step(0.25, { V(10, 3, 0) })
assert(pos.Z == 2 and state == "Patrol")
local goals = { V(10, 3, 0), V(7, 50, 2), V(2, 3, 7) }
pos, state, id = agent:step(10, goals)
assert(state == "Chase" and id == 2 and pos.X == 4 and pos.Y == 3)
pos, state, id = agent:step(1, goals, true)
assert(state == "Frozen" and id == nil and pos.X == 4)
pos, state, id = agent:step(0.25, goals)
assert(state == "Hold" and pos.X == 6 and pos.Z == 2)
pos, state, id = agent:step(0.25, { V(9.5, 3, 2) })
assert(state == "Return" and pos.X < 6 and pos.Z < 2)
for _ = 1, 3 do
    pos, state, id = agent:step(0.25, {})
end
assert(state == "Return" and pos == home)
assert(select(2, agent:step(0.25, {})) == "Patrol")
assert(not pcall(leash.new, home, { V(10, 3, 2) }, settings))
assert(not pcall(agent.step, agent, 0 / 0, {}))
assert(not pcall(agent.step, agent, 1, table.create(257, home)))
for i = 1, 600 do
    local p = agent:step(0.2, { V(math.sin(i) * 10, 3, math.cos(i * 2) * 7) })
    assert(p.Y == 3 and (p - home).Magnitude <= 9.0001)
end

local wide = leash.new(home, {}, { radius = 9, aggro = 12, speed = 8, stop = 5, spacing = 4 })
pos, state = wide:step(0.25, { home })
assert(pos.Z == -2 and state == "Chase")
pos, state = wide:step(0.25, { home })
assert(pos.Z == -4 and state == "Hold")
for i = 1, 500 do
    local prior = pos
    pos = wide:step(0.125, { if i < 14 then pos else V(math.sin(i) * 8, 3, math.cos(i) * 8) })
    assert((pos - home).Magnitude <= 9.001 and (pos - prior).Magnitude <= 1.001)
end
assert(not pcall(leash.new, home, {}, { radius = 9, aggro = 12, speed = 8, stop = 4, spacing = 5 }))

local CFrame = {
    new = function(p)
        return {
            Position = p,
            GetComponents = function()
                return p.X, p.Y, p.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1
            end,
        }
    end,
}
local Enum = { PartType = { Block = { Name = "Block" } } }
local RaycastParams, OverlapParams =
    {
        new = function()
            return {}
        end,
    }, {
        new = function()
            return {}
        end,
    }
local function node(kind, name, parent)
    local n = { ClassName = kind, Name = name, children = {} }
    if parent then
        table.insert(parent.children, n)
    end
    function n:IsDescendantOf(other)
        return parent and (parent == other or parent:IsDescendantOf(other))
    end
    function n:GetChildren()
        return self.children
    end
    function n:IsA(k)
        return k == kind or (k == "BasePart" and kind == "Part")
    end
    if kind == "Part" then
        n.CFrame = CFrame.new(V(0, -1, 0))
        n.Size = V(20, 2, 20)
        n.Shape = Enum.PartType.Block
        n.CanCollide, n.CanQuery, n.CanTouch, n.Anchored, n.Transparency = true, true, false, true, 0
    end
    return n
end
local game = {}
local function version()
    return "mock"
end
function game:GetService(s)
    assert(s == "RunService")
    return {
        IsStudio = function()
            return true
        end,
        IsEdit = function()
            return true
        end,
    }
end
local workspace = node("Workspace", "scene")
local root = node("Model", "map", workspace)
local base = node("Part", "support", root)
local outside = node("Part", "neighbor", workspace)
local feature = "ok"
function workspace:Raycast(from, d, params)
    assert(params.RespectCanCollide and params.IgnoreWater and params.CollisionGroup == "Default")
    assert(d.Y < 0 and from.Y > 0)
    if feature == "gap" and from.X > 2 then
        return
    end
    return {
        Instance = if feature == "outside" then outside else base,
        Normal = if feature == "steep" then V(1, 0, 0) else V(0, 1, 0),
        Position = V(from.X, if feature == "step" and from.X > 2 then 1.2 else 0, from.Z),
    }
end
function workspace:Blockcast(frame, body, delta, params)
    assert(params.RespectCanCollide and body.X == 2 and frame.Position.Y > 2 and delta.Magnitude > 0)
    if feature == "sweep" then
        return { Instance = outside }
    end
end
function workspace:GetPartBoundsInBox(frame, size, params)
    assert(params.RespectCanCollide and params.MaxParts == 8 and frame.Position.Y > 2 and size.Y > 2)
    return if feature == "overlap" then { outside } else {}
end
local audit = (function()
    -- WORLD_BODY
end)()
local options = {
    id = "dock",
    budgets = { parts = 1 },
    tolerance = 1.5,
    ground = { { id = "place", point = V(0, 0, 0), support = root } },
    clearance = { { id = "space", frame = CFrame.new(home), size = V(2, 4, 2) } },
    routes = { { id = "walk", points = { V(0, 0, 0), V(3, 0, 0), V(6, 0, 0) }, support = root } },
    roles = { { part = base, collide = true, query = true, anchored = true } },
}
local report = audit(root, options)
local m = report.scan.metrics
assert(not report.scan.partial and #report.scan.issues == 0)
assert(m.scanned == 2 and m.parts == 1 and m.solid == 1 and m.query == 1)
assert(m.samples == 5 and m.sweeps == 4 and m.boxes == 6 and m.rays == 6)
for _, probe in report.assertions do
    assert(probe.actual == "clear")
end
for mode, reason in
    {
        gap = "no solid",
        outside = "wrong support",
        steep = "too steep",
        step = "exceeds step",
        sweep = "sweep hit",
        overlap = "solid block",
    }
do
    feature = mode
    local result = audit(root, options)
    assert(result.assertions[3].actual:find(reason), mode)
end
feature = "overlap"
outside.Shape = { Name = "Ball" }
report = audit(root, options)
assert(report.assertions[2].actual == nil and report.scan.issues[1].code == "BOUNDS")
feature = "ok"
node("Part", "copy", root)
node("Model", "same", root)
node("Folder", "same", root)
base.CanCollide = false
report = audit(root, options)
assert(report.scan.metrics.duplicates == 1 and report.scan.metrics.namesakes == 1)
assert(report.scan.metrics.queryOnly == 1 and report.scan.issues[3].code == "ROLE")
assert(audit(root, { id = "small", limit = 1 }).scan.partial)
assert(not pcall(audit, root, { id = "bad", limit = 0 / 0 }))
assert(not pcall(audit, root, { id = "bad", budgets = { typo = 70 } }))
options.routes[1].points = { V(0, 0, 0), V(15000, 0, 0) }
assert(audit(root, options).assertions[3].actual == nil)
assert(#root.children == 4 and not base.CanCollide)
print("Leash state transitions and world probe controls passed in a mock")
