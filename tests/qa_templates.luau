-- Exercise the documented Coast and Wake calls. Identity rotations only, no physics or rendering.
local function identity(a)
    return a
end
local V
local function scale(a, b)
    if type(a) == "number" then
        a, b = b, a
    end
    return V(a.X * b, a.Y * b, a.Z * b)
end
local vectorMT = {
    __add = function(a, b)
        return V(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
    end,
    __sub = function(a, b)
        return V(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
    end,
    __mul = scale,
    __div = function(a, b)
        return scale(a, 1 / b)
    end,
    __index = function(a, key)
        if key == "Unit" then
            return a / a.Magnitude
        end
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
        Cross = function(a, b)
            return V(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X)
        end,
    }, vectorMT)
end
local Vector3 = { new = V, yAxis = V(0, 1, 0) }
local F
local frameMT = {
    __mul = function(a, b)
        if b.Position then
            return F(a.Position + b.Position)
        end
        return a.Position + b
    end,
}
F = function(x, y, z)
    local p = if type(x) == "table" then x else V(x or 0, y or 0, z or 0)
    return setmetatable({ Position = p, X = p.X, Y = p.Y, Z = p.Z }, frameMT)
end
local CFrame = {
    new = F,
    Angles = function()
        return F()
    end,
    lookAt = F,
}
local Color3 = { fromHex = identity }
local Random = {
    new = function()
        return {
            NextNumber = function(_, a, b)
                return (a + b) / 2
            end,
        }
    end,
}
local Enum =
    { Material = { SmoothPlastic = 1, Wood = 2, Plastic = 3, Neon = 4 }, SurfaceType = { Studs = 1 } }
local created = {}
local Instance = {
    new = function(kind)
        local n = { ClassName = kind }
        function n:Destroy()
            self.gone = true
        end
        table.insert(created, n)
        return n
    end,
}
local workspace = {
    CurrentCamera = { CFrame = F() },
    GetServerTimeNow = function()
        return 100
    end,
}
local script = { Parent = { Coast = "Coast", BurstBudget = "BurstBudget", Wake = "Wake" } }
local modules = {}
local function require(name)
    return assert(modules[name])
end
modules.Coast = (function()
    -- COAST_SOURCE
end)()
modules.Wake = (function()
    -- WAKE_SOURCE
end)()
modules.BurstBudget = (function()
    -- BUDGET_SOURCE
end)()
local draft = (function()
    -- COAST_DOC
end)()
local root = draft(F(), 712)
assert(#created == 125 and created[1] == root and root.Parent == nil)
local solid = 0
for _, record in created do
    if record ~= root then
        assert(record.Parent == root and record.Anchored and not record.CanTouch)
        assert(record.CanCollide == record.CanQuery)
        if record.CanCollide then
            solid += 1
        end
    end
end
assert(solid == 92)
local small = modules.Coast.new(root, F(), 712, 2)
assert(not pcall(small.bridge, root, V(0, 0, 0), V(0, 0, 24), 6, 1, 12))
assert(small.count() == 2)
root.Parent = workspace
assert(not pcall(modules.Coast.new, root, F(), 712, 100))
table.clear(created)
do
    -- WAKE_DOC
end
assert(#created == 21)
for _, p in created do
    assert(p.gone)
end

for _, compact in { false, true } do
    local wake = modules.Wake.new(workspace, modules.BurstBudget, compact)
    for _, kind in { "Guard", "Parry", "Hit", "Slash", "Dash", "Wave", "Light", "Victory", "Nova", "Recoil" } do
        wake.emit("actor", kind, F(), 5, 1)
        wake.step(5.25, true)
        wake.step(6, false)
        wake.step(7, false)
        assert(wake.stats().used == 0)
    end
    local subject = { Parent = workspace, Position = V(0, 0, 0) }
    wake.emit("actor", "Hit", F(), 8, 0, subject)
    subject.Parent = nil
    wake.step(8.1, true)
    assert(wake.stats().active == 0)
    wake.emit("actor", "Hit", F(200, 0, 0), 9)
    wake.emit("actor", "Unknown", F(), 9)
    assert(wake.stats().refused == 2)
    for _ = 1, 20 do
        wake.emit("actor", "Nova", F(), 10)
    end
    local peak = wake.stats()
    assert(peak.allocated == peak.cap and peak.used == peak.cap and peak.refused > 2)
    wake.step(10.2, false)
    wake.emit("actor", "Cancel")
    assert(wake.stats().active == 0 and wake.stats().pooled == peak.cap)
    wake.destroy()
    assert(wake.stats().allocated == 0)
end
print("Documented coast part counts and Wake pool lifecycle passed with engine stubs")
