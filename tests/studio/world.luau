--!strict
-- Edit command, only in a blank, disposable, backed-up local file.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
local kit = game.ServerStorage.TestKit
local g = require(kit.Geometry)
local tile = require(kit.TerrainTile)
assert(not workspace:FindFirstChild("GeometryTest"))
assert(
    #workspace:GetPartBoundsInBox(CFrame.new(0, 10, 0), Vector3.new(44, 30, 44)) == 0,
    "clear test area required"
)
local root = Instance.new("Folder")
root.Name = "GeometryTest"
root.Parent = workspace
local function near(a: Vector3, b: Vector3)
    assert((a - b).Magnitude < 0.002, tostring(a) .. " vs " .. tostring(b))
end
local function check()
    local model = Instance.new("Model")
    model.Name = "Wall"
    local wall = g.span(Vector3.new(-5, 4, 0), Vector3.new(5, 4, 0), 2, 6)
    near(wall.Position + wall.CFrame.LookVector * 5, Vector3.new(5, 4, 0))
    wall.Parent = model
    wall.PivotOffset = CFrame.new(1, 1, -2)
    model.PrimaryPart = wall
    model.Parent = root
    local pivot = CFrame.new(4, 10, 3) * CFrame.Angles(math.rad(20), math.rad(45), math.rad(8))
    local box, size = g.boxAt(model, pivot)
    local lo, hi = g.bounds(box, size)
    local first, last = box.Position, box.Position
    for _, x in { -1, 1 } do
        for _, y in { -1, 1 } do
            for _, z in { -1, 1 } do
                local v = box:PointToWorldSpace(size * Vector3.new(x, y, z) / 2)
                first = first:Min(v)
                last = last:Max(v)
            end
        end
    end
    near(first, lo)
    near(last, hi)
    local grid = CFrame.Angles(0, math.rad(45), 0)
    local snapped = g.snap(model, grid, 4, pivot)
    model:PivotTo(snapped)
    local snappedBox = model:GetBoundingBox()
    local cell = grid:PointToObjectSpace(snappedBox.Position) / 4
    near(cell, Vector3.new(math.round(cell.X), math.round(cell.Y), math.round(cell.Z)))
    assert(not g.slopeAllowed(Vector3.new(1, 1, 0), 30))
    assert(g.slopeAllowed(Vector3.new(1, 1, 0), 45))
    assert(not g.slopeAllowed(Vector3.zero, 45))
    local vertical = g.span(Vector3.zero, Vector3.new(0, 4, 0), 1, 1)
    near(vertical.CFrame.LookVector, Vector3.yAxis)
    vertical:Destroy()
    local floor = g.span(Vector3.new(0, -1, 20), Vector3.new(0, -1, -20), 40, 2)
    floor.Parent = root
    local floorColor = floor.Color
    local accent = Color3.fromRGB(80, 96, 90)
    local function addArena()
        local found = root:FindFirstChild("Arena")
        if found then
            assert(found:GetAttribute("Batch") == "world03" and #found:GetChildren() == 4)
            return false
        end
        local arena = Instance.new("Model")
        arena.Name = "Arena"
        arena:SetAttribute("Batch", "world03")
        for i = 0, 3 do
            local frame = CFrame.Angles(0, math.rad(45 + 90 * i), 0)
            local beam = g.span(
                frame:PointToWorldSpace(Vector3.new(-8, 2, -8)),
                frame:PointToWorldSpace(Vector3.new(8, 2, -8)),
                0.5,
                4
            )
            beam.Name = "Side" .. i
            beam.Parent = arena
        end
        arena.Parent = root
        return true
    end
    floor.Color = accent
    assert(addArena() and not addArena())
    local arena = root.Arena
    for i = 0, 3 do
        local a = arena["Side" .. i]
        -- Positive Y rotation sends local +X toward -Z. The next end is at the previous index.
        local b = arena["Side" .. ((i + 3) % 4)]
        near(a.Position + a.CFrame.LookVector * 8, b.Position - b.CFrame.LookVector * 8)
    end
    assert(
        floor.Color == accent and #arena:GetDescendants() == 4 and arena:GetAttribute("Batch") == "world03"
    )
    floor.Color = floorColor
    arena:Destroy()
    assert(floor.Color == floorColor and not root:FindFirstChild("Arena"))
    local rays = RaycastParams.new()
    rays.ExcludeInstances = { model }
    local hit = assert(workspace:Raycast(Vector3.new(0, 20, 0), Vector3.new(0, -30, 0), rays))
    assert(hit.Instance == floor)
    local target = assert(g.onSurface(model, hit, pivot, 10))
    model:PivotTo(target)
    local low = g.bounds(model:GetBoundingBox())
    assert(math.abs(low.Y) < 0.002)
    assert(#g.candidates(workspace, model, target - Vector3.yAxis, {}) > 0)
    assert(#g.candidates(workspace, model, target - Vector3.yAxis, { floor }) == 0)
    local inlet, outlet = Instance.new("Attachment"), Instance.new("Attachment")
    inlet.CFrame = CFrame.new(0, 0, -5)
    outlet.CFrame = CFrame.new(6, 4, 1) * CFrame.Angles(0, math.rad(45), 0)
    inlet.Parent = wall
    outlet.Parent = floor
    model:PivotTo(g.connect(model, inlet, outlet))
    near(inlet.WorldPosition, outlet.WorldPosition)
    near(inlet.WorldCFrame.LookVector, -outlet.WorldCFrame.LookVector)
    local one = g.scatter(19, grid, Vector2.new(30, 30), 12)
    local two = g.scatter(19, grid, Vector2.new(30, 30), 12)
    for i = 1, 12 do
        near(one[i].Position, two[i].Position)
    end
    assert(one[1] ~= g.scatter(20, grid, Vector2.new(30, 30), 1)[1])
    assert(tile.height(32, 4, 100) == tile.height(32, 4, 100))
end
local ok, message = pcall(check)
root:Destroy()
assert(ok, tostring(message))
assert(not workspace:FindFirstChild("GeometryTest"))
assert(not pcall(tile.region, Vector3.one, Vector3.new(8, 8, 8)))
local terrain = workspace.Terrain
local region = tile.region(Vector3.new(80, 0, 0), Vector3.new(96, 8, 8))
local border = tile.region(Vector3.new(76, -4, -4), Vector3.new(100, 12, 12))
local initial = tile.read(terrain, border)
for _, x in initial.SolidOccupancy do
    for _, y in x do
        for _, v in y do
            assert(v == 0)
        end
    end
end
for _, x in initial.LiquidOccupancy do
    for _, y in x do
        for _, v in y do
            assert(v == 0)
        end
    end
end
local cell = Vector3.new(4, 4, 4)
terrain:FillBlock(CFrame.new(82, 2, 2), cell, Enum.Material.Water)
terrain:FillBlock(CFrame.new(86, 2, 2), cell, Enum.Material.Sand)
local baseline = tile.read(terrain, region)
assert(baseline.LiquidOccupancy[1][1][1] > 0 and baseline.SolidOccupancy[2][1][1] > 0)
terrain:FillBlock(CFrame.new(86, 2, 2), cell, Enum.Material.Grass)
local changed = tile.read(terrain, region)
assert(not tile.same(changed, baseline))
terrain:FillBlock(CFrame.new(90, 2, 2), cell, Enum.Material.Rock)
assert(not tile.restore(terrain, region, baseline, changed), "overwrote drift")
assert(tile.read(terrain, region).SolidOccupancy[3][1][1] > 0)
-- Only this isolated test introduced the third cell.
terrain:FillBlock(CFrame.new(90, 2, 2), cell, Enum.Material.Air)
assert(tile.restore(terrain, region, baseline, changed))
assert(tile.same(tile.read(terrain, region), baseline))
terrain:FillBlock(CFrame.new(82, 2, 2), cell, Enum.Material.Air)
terrain:FillBlock(CFrame.new(86, 2, 2), cell, Enum.Material.Air)
assert(tile.same(tile.read(terrain, border), initial))
-- A free local slot can change while voxel bytes are unchanged.
local slot = nil
for index = 23, 63 do
    if terrain:GetMaterialSlot(index) == nil then
        slot = index
        break
    end
end
assert(slot)
local tint = Color3.fromRGB(129, 108, 90)
local original = tile.read(terrain, region)
terrain:SetMaterialSlot(slot, Enum.Material.Rock, "", tint)
local patch = terrain:ReadVoxelChannels(region, 4, { "SolidMaterialIndex", "SolidOccupancy" })
patch.SolidMaterialIndex[1][1][1] = slot
patch.SolidOccupancy[1][1][1] = 1
terrain:WriteVoxelChannels(
    region,
    4,
    { SolidMaterialIndex = patch.SolidMaterialIndex, SolidOccupancy = patch.SolidOccupancy }
)
local post = tile.read(terrain, region)
assert(post.SolidMaterialIndex[1][1][1] == slot)
terrain:SetMaterialSlot(slot, Enum.Material.Rock, "", Color3.fromRGB(54, 40, 60))
assert(not tile.restore(terrain, region, original, post), "slot drift ignored")
terrain:SetMaterialSlot(slot, Enum.Material.Rock, "", tint)
assert(tile.restore(terrain, region, original, post))
terrain:ResetMaterialSlot(slot)
assert(terrain:GetMaterialSlot(slot) == nil and tile.same(tile.read(terrain, border), initial))
return "WORLD05 material slot drift, WORLD01 geometry, WORLD03 arena retry and WORLD02 channel restore, drift and border PASS"
