-- Offline. Simulate two equal-sized tiles and a second terrain with the same post-image.
local tile = require("../skills/safe-mcp-world-building/assets/templates/TerrainTile")
local left, right = {}, {}
local writes = 0
local tints = { 10, 20, 30 }
local function fake()
    local cells = { [left] = 1, [right] = 2 }
    return {
        GetMaterialSlot = function(_, index)
            if tints[index] then
                return "Rock", "", tints[index]
            end
            return nil
        end,
        ReadVoxelChannels = function(_, region, resolution)
            assert(resolution == 4)
            return {
                SolidMaterialIndex = { { { cells[region] } } },
                SolidOccupancy = { { { 1 } } },
                LiquidOccupancy = { { { 0 } } },
            }
        end,
        WriteVoxelChannels = function(_, region, resolution, channels)
            assert(resolution == 4)
            writes += 1
            cells[region] = channels.SolidMaterialIndex[1][1][1]
        end,
        cells = cells,
    }
end
local terrain, other = fake(), fake()
local before = tile.read(terrain, left)
terrain.cells[left] = 2
local after = tile.read(terrain, left)
local neighbor = tile.read(terrain, right)
assert(not tile.restore(terrain, right, before, neighbor))
assert(not tile.restore(terrain, left, before, neighbor))
assert(not tile.restore(other, left, before, after))
assert(not tile.restore(terrain, left, table.clone(before), after))
assert(not pcall(function()
    before.SolidMaterialIndex[1][1][1] = 3
end))
terrain.cells[left] = 3
assert(not tile.restore(terrain, left, before, after) and writes == 0)
terrain.cells[left] = 2
tints[1] = 77
assert(not tile.restore(terrain, left, before, after) and writes == 0)
tints[1] = 10
tints[2] = nil
assert(not tile.restore(terrain, left, before, after) and writes == 0)
assert(not pcall(tile.read, terrain, left))
tints[2] = 20
assert(tile.restore(terrain, left, before, after) and writes == 1)
assert(terrain.cells[left] == 1 and terrain.cells[right] == 2)
print("WORLD04 PASS provenance, immutability, slot and cell drift and restore")
