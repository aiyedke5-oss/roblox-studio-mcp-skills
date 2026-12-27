--!strict
-- Edit command in a disposable, unpublished place. Use a fresh file with no BaseParts.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
assert(not workspace:FindFirstChild("KilnStudy"))
local kit = game.ServerStorage.TestKit
local preview = require(kit.MeshPreview)
local glaze = require(kit.Glaze)
local root = Instance.new("Model")
root.Name = "KilnStudy"
local origin = Vector3.new(0, 100, 0)
assert(#workspace:GetPartBoundsInBox(CFrame.new(origin), Vector3.new(100, 60, 100)) == 0)
local clean: { () -> () } = {}
local function studio()
    local function block(position: Vector3, size: Vector3, color: Color3)
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.Size = size
        part.Color = color
        part.Material = Enum.Material.SmoothPlastic
        part.Position = origin + position
        part.Parent = root
        return part
    end
    block(Vector3.new(0, -1, 0), Vector3.new(90, 2, 90), Color3.fromRGB(68, 94, 108))
    block(Vector3.new(0, 18, -9), Vector3.new(90, 40, 1), Color3.fromRGB(36, 61, 75))
    for i, offset in { Vector3.new(-5, 8, 3), Vector3.new(3, 6, -3) } do
        local source = block(offset, Vector3.one, Color3.new())
        source.Name = "Fill"
        source.Transparency = 1
        local light = Instance.new("PointLight")
        light.Color = if i == 1 then Color3.fromRGB(255, 232, 205) else Color3.fromRGB(177, 221, 255)
        light.Range = 14
        light.Brightness = if i == 1 then 0.58 else 0.71
        light.Shadows = true
        light.Parent = source
    end
    local faces = 0
    local function vessel(
        name: string,
        x: number,
        z: number,
        lift: number,
        tint: string,
        periods: number,
        rings: { { number } }
    )
        local pedestal =
            block(Vector3.new(x, lift / 2, z), Vector3.new(lift, 4.3, 4.3), Color3.fromRGB(215, 185, 146))
        pedestal.Shape = Enum.PartType.Cylinder
        pedestal.Orientation = Vector3.new(0, 0, 90)
        local profile = {}
        for _, ring in rings do
            table.insert(profile, { y = ring[1], radius = ring[2] })
        end
        local item = preview.create(profile, 48)
        table.insert(clean, item.destroy)
        table.insert(clean, glaze(item.part, Color3.fromHex(tint), periods))
        assert(item.mesh:GetCenter().Magnitude < 0.001, "mesh offset")
        faces += #item.mesh:GetFaces()
        local surface = assert(item.part:FindFirstChildOfClass("SurfaceAppearance"))
        assert(
            surface.ColorMapContent.Object
                and surface.NormalMapContent.Object
                and surface.RoughnessMapContent.Object
                and surface.MetalnessMapContent.Object
        )
        item.part.Name = name
        item.part.Position = origin + Vector3.new(x, lift + item.part.Size.Y / 2, z)
        item.part.Parent = root
    end
    vessel("Lagoon", -4.3, 0.5, 0.75, "008E89", 12, {
        { 0, 0.85 },
        { 0.14, 0.95 },
        { 0.28, 0.92 },
        { 0.54, 1.34 },
        { 0.97, 1.68 },
        { 1.68, 1.91 },
        { 2.15, 1.87 },
        { 2.57, 1.62 },
        { 2.96, 1.08 },
        { 3.09, 0.78 },
        { 3.32, 0.79 },
        { 3.4, 0.91 },
        { 3.58, 0.91 },
    })
    vessel("Ember", 0, -0.6, 1.35, "CA482A", 14, {
        { 0, 1.05 },
        { 0.19, 1.16 },
        { 0.34, 1.09 },
        { 1.02, 1.35 },
        { 2.5, 1.81 },
        { 3.03, 1.87 },
        { 3.5, 1.78 },
        { 3.94, 1.5 },
        { 4.25, 1.01 },
        { 4.61, 0.7 },
        { 5.26, 0.65 },
        { 5.58, 0.84 },
        { 5.66, 0.92 },
        { 5.82, 0.92 },
    })
    vessel("Ink", 4.3, 0.85, 0.45, "2F559A", 9, {
        { 0, 0.99 },
        { 0.16, 1.06 },
        { 0.28, 1.03 },
        { 0.56, 1.33 },
        { 1.23, 1.48 },
        { 2.54, 1.47 },
        { 3.03, 1.28 },
        { 3.54, 0.65 },
        { 3.86, 0.58 },
        { 4.56, 0.61 },
        { 4.72, 0.77 },
        { 4.92, 0.77 },
    })
    root.Parent = workspace
    return faces
end
local ok, result = pcall(studio)
if not ok then
    for i = #clean, 1, -1 do
        clean[i]()
    end
    root:Destroy()
    error(tostring(result))
end
return { faces = result, parts = #root:GetChildren(), maps = 12 }
