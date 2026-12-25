--!strict
-- ModuleScript for Edit-time staging. Planning functions return transforms without moving the model.
local Geometry = {}
local EPS = 1e-5

local function finite(v: Vector3): boolean
    return v.Magnitude < math.huge
end

-- Projection of the oriented half-box onto a unit axis.
local function support(cf: CFrame, size: Vector3, axis: Vector3): number
    return (
        math.abs(cf.RightVector:Dot(axis)) * size.X
        + math.abs(cf.UpVector:Dot(axis)) * size.Y
        + math.abs(cf.LookVector:Dot(axis)) * size.Z
    ) / 2
end

function Geometry.bounds(cf: CFrame, size: Vector3): (Vector3, Vector3)
    local half = Vector3.new(
        support(cf, size, Vector3.xAxis),
        support(cf, size, Vector3.yAxis),
        support(cf, size, Vector3.zAxis)
    )
    return cf.Position - half, cf.Position + half
end

function Geometry.boxAt(model: Model, pivot: CFrame): (CFrame, Vector3)
    assert(model:FindFirstChildWhichIsA("BasePart", true), "empty model")
    local box, size = model:GetBoundingBox()
    return pivot * model:GetPivot():ToObjectSpace(box), size
end

function Geometry.slopeAllowed(normal: Vector3, maxDegrees: number): boolean
    if not finite(normal) or normal.Magnitude < EPS or not (maxDegrees >= 0 and maxDegrees <= 90) then
        return false
    end
    local angle = math.acos(math.clamp(normal.Unit:Dot(Vector3.yAxis), -1, 1))
    return angle <= math.rad(maxDegrees) + EPS
end

-- Keep the supplied world rotation. Rest the lowest support point on the hit plane.
function Geometry.onSurface(
    model: Model,
    hit: RaycastResult,
    orientation: CFrame,
    maxDegrees: number
): CFrame?
    if not Geometry.slopeAllowed(hit.Normal, maxDegrees) then
        return nil
    end
    local n = hit.Normal.Unit
    local rotated = orientation.Rotation
    local box, size = Geometry.boxAt(model, rotated)
    local center = hit.Position + n * support(box, size, n)
    return rotated + (center - box.Position)
end

function Geometry.snap(model: Model, grid: CFrame, step: number, desired: CFrame): CFrame
    assert(step > 0 and step < math.huge and finite(desired.Position))
    local box = Geometry.boxAt(model, desired)
    local v = grid:PointToObjectSpace(box.Position) / step
    local target =
        grid:PointToWorldSpace(Vector3.new(math.round(v.X), math.round(v.Y), math.round(v.Z)) * step)
    return desired + (target - box.Position)
end

-- A and B are centers of the end faces, not ground points.
function Geometry.span(a: Vector3, b: Vector3, width: number, height: number): Part
    local delta = b - a
    assert(finite(delta) and delta.Magnitude > EPS and width > 0 and height > 0)
    local up = if math.abs(delta.Unit.Y) > 0.999 then Vector3.xAxis else Vector3.yAxis
    local mid = (a + b) / 2
    local p = Instance.new("Part")
    p.Anchored = true
    p.Name = "Span"
    p.Size = Vector3.new(width, height, delta.Magnitude)
    assert((p.Size - Vector3.new(width, height, delta.Magnitude)).Magnitude < 0.001, "size clamped")
    p.CFrame = CFrame.lookAt(mid, b, up)
    return p
end

function Geometry.connect(model: Model, inlet: Attachment, outlet: Attachment): CFrame
    assert(inlet:IsDescendantOf(model) and not outlet:IsDescendantOf(model))
    local localIn = model:GetPivot():ToObjectSpace(inlet.WorldCFrame)
    return outlet.WorldCFrame * CFrame.Angles(0, math.pi, 0) * localIn:Inverse()
end

function Geometry.candidates(root: WorldRoot, model: Model, pivot: CFrame, ignore: { Instance }): { BasePart }
    local params = OverlapParams.new()
    local excluded = table.clone(ignore)
    table.insert(excluded, model)
    params.ExcludeInstances = excluded
    local box, size = Geometry.boxAt(model, pivot)
    return root:GetPartBoundsInBox(box, size, params)
end

-- A fresh ordered stream per tile. Use the same ordered candidate list for replays.
function Geometry.scatter(seed: number, tile: CFrame, size: Vector2, count: number): { CFrame }
    assert(count >= 0 and count <= 512 and count % 1 == 0 and size.X > 0 and size.Y > 0)
    local rng = Random.new(seed)
    local result: { CFrame } = {}
    for _ = 1, count do
        local x = (rng:NextNumber() - 0.5) * size.X
        local z = (rng:NextNumber() - 0.5) * size.Y
        table.insert(result, tile * CFrame.new(x, 0, z) * CFrame.Angles(0, rng:NextNumber() * 2 * math.pi, 0))
    end
    return result
end

return Geometry
