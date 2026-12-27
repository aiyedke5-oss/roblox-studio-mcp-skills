--!strict
local layout = require("../skills/roblox-ui-auto-layout/assets/templates/ResponsiveLayout")
for _, bounds in
    { { 1583, 706 }, { 750, 323 }, { 401, 720 }, { 1375, 974 }, { 320, 440 }, { 280, 600 }, { 1920, 480 } }
do
    for _, large in { true, false } do
        local w, h = bounds[1], bounds[2]
        local m = layout(w, h, large)
        assert(m.scale > 0 and m.scale <= (if large then 1.18 else 1.08))
        assert(m.stacked == (w < 570 and h >= 500))
        if m.stacked then
            assert(m.cardWidth == m.width - 62 and 3 * m.cardHeight + 2 * m.gap == 356)
        else
            assert(3 * m.cardWidth + 2 * m.gap == m.width - 62)
        end
        if m.useScroll then
            assert(m.scale < 0.82)
        else
            assert(m.scale * m.width <= w and m.scale * m.height <= h)
        end
    end
end
assert(not pcall(layout, 0, 720, false))
assert(not pcall(layout, 390, math.huge, true))
assert(not pcall(layout, 0 / 0, 200, true))
print("UI PASS 14 layout cases and invalid bounds")

local WindowGrid = require("../skills/roblox-ui-auto-layout/assets/templates/WindowGrid")
local list = WindowGrid.new(32)
local keys: { string } = {}
for index = 1, 10001 do
    keys[index] = "key" .. index
end
list.setItems(keys)
keys[1] = "modified outside"
local opening = list.layout(-4, 220, 4, 90, 50, 5)
local held = opening.changed[1]
assert(list.resolve(held) == "key1" and opening.offset == 0)
assert(#opening.changed == 20 and not list.resolve(opening.changed[20]))
assert(#list.layout(0, 220, 4, 90, 50, 5).changed == 0)
assert(not pcall(list.layout, 0, 999, 4, 90, 50, 5))
assert(not pcall(list.setItems, { "duplicate", "duplicate" }))
assert(list.resolve(held) == "key1")
local pool: { [number]: WindowGrid.Binding } = {}
for _, cell in opening.changed do
    pool[cell.slot] = cell
end
for _, offset in { 1, 51, 55, 170, 421, 443, 0, 64000, 880, 999999 } do
    local update = list.layout(offset, 220, 4, 90, 50, 5)
    for _, slot in update.hidden do
        pool[slot] = nil
    end
    for _, cell in update.changed do
        pool[cell.slot] = cell
    end
    local expected: { [string]: boolean } = {}
    for index = 1, 10001 do
        local y = math.floor((index - 1) / 4) * 55
        if y < update.offset + 220 and y + 50 > update.offset then
            expected["key" .. index] = true
        end
    end
    for slot, cell in pool do
        assert(slot >= 1 and slot <= 32 and cell.slot == slot)
        local key = list.resolve(cell)
        if key then
            assert(expected[key])
            expected[key] = nil
        end
    end
    assert(not next(expected), "missed visible row")
end
assert(not list.resolve(held))
local reopened = list.layout(0, 220, 4, 90, 50, 5).changed[1]
assert(list.resolve(reopened) == "key1" and not list.resolve(held))
list.setItems({ "key1", "key2" })
assert(not list.resolve(reopened))
local compact = list.layout(400, 100, 1, 140, 44, 4)
assert(compact.offset == 0 and compact.canvasHeight == 92 and #compact.changed == 2)
assert(#list.layout(0, 0, 1, 140, 44, 4).hidden == 2)
assert(not list.resolve(compact.changed[1]))
local restored = list.layout(0, 100, 1, 140, 44, 4).changed[1]
list.clear()
assert(not list.resolve(restored) and list.layout(0, 10, 1, 140, 44, 4).canvasHeight == 0)
print("UI PASS virtual inventory, bounded slots, independent visibility and stale press checks")
