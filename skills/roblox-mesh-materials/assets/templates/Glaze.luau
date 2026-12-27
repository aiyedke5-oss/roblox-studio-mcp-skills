--!strict
-- Original four-map glaze for the Lathe UV layout. Use on a new local preview only.
local assets = game:GetService("AssetService")
local size = Vector2.new(512, 512)
local gold = Color3.fromRGB(241, 164, 60)
local slip = Color3.fromRGB(255, 238, 194)

local function pixel(data: buffer, offset: number, r: number, g: number, b: number)
    buffer.writeu8(data, offset, math.round(math.clamp(r, 0, 255)))
    buffer.writeu8(data, offset + 1, math.round(math.clamp(g, 0, 255)))
    buffer.writeu8(data, offset + 2, math.round(math.clamp(b, 0, 255)))
    buffer.writeu8(data, offset + 3, 255)
end

local function paint(base: Color3, repeats: number)
    local maps: { [string]: buffer } = {}
    for _, name in { "ColorMap", "RoughnessMap", "MetalnessMap", "NormalMap" } do
        maps[name] = buffer.create(size.X * size.Y * 4)
    end
    for y = 0, size.Y - 1 do
        if y % 64 == 63 then
            task.wait()
        end
        local t = ((y + 0.5) / size.Y - 0.02) / 0.6
        for x = 0, size.X - 1 do
            local u = ((x + 0.5) / size.X - 0.02) / 0.96
            local phase = 2 * math.pi * u * repeats
            local v = math.abs(t - 0.51)
            local band = math.abs(t - 0.09) < 0.017
                or math.abs(t - 0.91) < 0.015
                or math.abs(v - 0.137) < 0.009
            local diamond = math.abs(u * repeats % 1 - 0.5) * 2 + v * 10
            local motif = (diamond < 0.32 or (diamond > 0.66 and diamond < 0.93))
            local clay = base:Lerp(slip, 0.028 * (1 + math.cos(phase * 2)) + 0.02 * math.cos(t * 140))
            local color = if t > 1.04 then base elseif band then gold elseif motif then slip else clay
            -- Color the upper cap inside its own UV island. The mesh stays watertight.
            if t > 1.04 then
                local radius = Vector2.new((x + 0.5) / size.X - 0.75, (y + 0.5) / size.Y - 0.81).Magnitude
                if radius < 0.115 then
                    color = base:Lerp(Color3.new(), 0.92 - radius * 1.8)
                elseif radius < 0.13 then
                    color = gold
                    band = true
                end
            end
            local rough = if band then 86 elseif motif then 144 else 103
            local metal = if band then 235 else 0
            local i = (y * size.X + x) * 4
            pixel(maps.ColorMap, i, color.R * 255, color.G * 255, color.B * 255)
            pixel(maps.RoughnessMap, i, rough, rough, rough)
            pixel(maps.MetalnessMap, i, metal, metal, metal)
            local ripple = if t > 1.04 or band then 0 else 13 * math.sin(phase * 2)
            pixel(maps.NormalMap, i, 128 + ripple, 128, 255)
        end
    end
    return maps
end

return function(part: MeshPart, base: Color3, repeats: number): () -> ()
    assert(
        not part.Parent and not part:FindFirstChildOfClass("SurfaceAppearance"),
        "use a fresh detached part"
    )
    assert(repeats >= 3 and repeats <= 20 and repeats % 1 == 0)
    local images: { EditableImage } = {}
    local surface: SurfaceAppearance? = nil
    local function dispose()
        if surface then
            surface:Destroy()
            surface = nil
        end
        for _, image in images do
            image:Destroy()
        end
        table.clear(images)
    end
    local ok, err = pcall(function()
        local content: { [string]: Content } = {}
        for name, data in paint(base, repeats) do
            local image = assert(assets:CreateEditableImage({ Size = size }), "editable image budget")
            table.insert(images, image)
            image:WritePixelsBuffer(Vector2.zero, size, data)
            content[name] = Content.fromObject(image)
        end
        local result = assets:CreateSurfaceAppearanceAsync(content)
        surface = result
        result.Parent = part
    end)
    if not ok then
        dispose()
        error(tostring(err), 2)
    end
    return dispose
end
