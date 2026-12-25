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
