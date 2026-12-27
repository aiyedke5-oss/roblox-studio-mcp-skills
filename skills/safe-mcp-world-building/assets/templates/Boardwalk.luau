--!strict
-- ProceduralModel Generator. Generate a walkable deck with a single collision slab.
local Boardwalk = {}
Boardwalk.Attributes = { PlankLength = 2, Gap = 0.08 }

type Params = {
    Size: Vector3,
    Attributes: typeof(Boardwalk.Attributes),
    Pause: (self: any) -> (),
}

function Boardwalk.OnGenerate(params: Params, folder: GeneratedFolder)
    local size = params.Size
    local length, gap = params.Attributes.PlankLength, params.Attributes.Gap
    assert(length >= 0.25 and length <= 16 and gap >= 0 and gap < length / 2, "invalid plank inputs")
    assert(
        size.X >= 1 and size.Y >= 0.25 and size.Z >= 1 and size:Max(Vector3.one).Magnitude <= 2048,
        "invalid deck"
    )
    local count = math.clamp(math.floor(size.Z / length + 0.5), 1, 128)
    local step = size.Z / count
    local seam = math.min(gap, step * 0.25)
    local slab = Instance.new("Part")
    slab.Name = "WalkSurface"
    slab.Anchored = true
    slab.CanTouch = false
    slab.Transparency = 1
    slab.Size = size
    slab.Parent = folder
    for i = 1, count do
        local front = -size.Z * 0.5 + (i - 1) * step + (if i == 1 then 0 else seam / 2)
        local back = -size.Z * 0.5 + i * step - (if i == count then 0 else seam / 2)
        local board = Instance.new("Part")
        board.Name = "Plank" .. i
        board.Anchored = true
        board.CanCollide = false
        board.CanTouch = false
        board.CanQuery = false
        board.Size = Vector3.new(size.X, size.Y, back - front)
        board.Position = Vector3.new(0, 0, (front + back) / 2)
        board.Material = Enum.Material.WoodPlanks
        board.Color = if i % 2 == 0 then Color3.fromRGB(144, 104, 77) else Color3.fromRGB(158, 120, 85)
        board.Parent = folder
        if i % 16 == 0 then
            params:Pause()
        end
    end
end

return Boardwalk
