--!strict
-- Edit-time only. A snapshot in memory is not a durable backup.
type Grid = { { { number } } }
type Channels = { SolidMaterialIndex: Grid, SolidOccupancy: Grid, LiquidOccupancy: Grid }
type Slot = { material: Enum.Material, variant: string, tint: Color3 }
type Slots = { [number]: Slot }
local Tile = {}
-- Keep provenance out of the dictionary passed to WriteVoxelChannels.
local origins: { [Channels]: { terrain: Terrain, region: Region3, slots: Slots } } = setmetatable(
    {},
    { __mode = "k" }
) :: any

local function freezeGrid(grid: Grid): Grid
    for _, column in grid do
        for _, row in column do
            table.freeze(row)
        end
        table.freeze(column)
    end
    return table.freeze(grid)
end

function Tile.region(lo: Vector3, hi: Vector3): Region3
    local cells = (hi - lo) / 4
    for _, v in { lo.X, lo.Y, lo.Z, hi.X, hi.Y, hi.Z } do
        assert(v % 4 == 0, "unaligned boundary")
    end
    assert(cells.X > 0 and cells.Y > 0 and cells.Z > 0 and cells.X * cells.Y * cells.Z <= 32768, "split tile")
    return Region3.new(lo, hi)
end

-- The index alone cannot identify a material after a slot is retinted or reused.
local function readSlots(terrain: Terrain, grid: Grid): Slots
    local slots: Slots = {}
    for _, column in grid do
        for _, row in column do
            for _, index in row do
                if not slots[index] then
                    local material, variant, tint = terrain:GetMaterialSlot(index)
                    assert(material and variant and tint, "undefined material slot")
                    slots[index] = { material = material, variant = variant, tint = tint }
                end
            end
        end
    end
    return slots
end

local function matches(terrain: Terrain, slots: Slots): boolean
    for index, saved in slots do
        local material, variant, tint = terrain:GetMaterialSlot(index)
        if material ~= saved.material or variant ~= saved.variant or tint ~= saved.tint then
            return false
        end
    end
    return true
end

function Tile.read(terrain: Terrain, region: Region3): Channels
    local d =
        terrain:ReadVoxelChannels(region, 4, { "SolidMaterialIndex", "SolidOccupancy", "LiquidOccupancy" })
    local snapshot = table.freeze({
        SolidMaterialIndex = freezeGrid(d.SolidMaterialIndex),
        SolidOccupancy = freezeGrid(d.SolidOccupancy),
        LiquidOccupancy = freezeGrid(d.LiquidOccupancy),
    })
    origins[snapshot] =
        { terrain = terrain, region = region, slots = readSlots(terrain, snapshot.SolidMaterialIndex) }
    return snapshot
end

local function sameGrid(a: Grid, b: Grid): boolean
    if #a ~= #b then
        return false
    end
    for x, column in a do
        if #column ~= #b[x] then
            return false
        end
        for y, row in column do
            if #row ~= #b[x][y] then
                return false
            end
            for z, value in row do
                if value ~= b[x][y][z] then
                    return false
                end
            end
        end
    end
    return true
end

function Tile.same(a: Channels, b: Channels): boolean
    return sameGrid(a.SolidMaterialIndex, b.SolidMaterialIndex)
        and sameGrid(a.SolidOccupancy, b.SolidOccupancy)
        and sameGrid(a.LiquidOccupancy, b.LiquidOccupancy)
end

-- Compare before writing. Use only complete snapshots for the same region and unchanged material slots.
function Tile.restore(terrain: Terrain, region: Region3, before: Channels, expected: Channels): boolean
    for _, snapshot in { before, expected } do
        local origin = origins[snapshot]
        if
            not origin
            or origin.terrain ~= terrain
            or origin.region ~= region
            or not matches(terrain, origin.slots)
        then
            return false
        end
    end
    if not Tile.same(Tile.read(terrain, region), expected) then
        return false
    end
    terrain:WriteVoxelChannels(region, 4, before)
    return Tile.same(Tile.read(terrain, region), before)
end

-- Continuous world coordinates avoid seams at chunk boundaries.
function Tile.height(x: number, z: number, seed: number): number
    local ridge = math.noise(x / 96, z / 96, seed + 0.37)
    local detail = math.noise(x / 25, z / 25, seed + 0.73)
    return 12 + 24 * ridge + 4 * detail
end

return Tile
