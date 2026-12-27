-- Prepend local audit = (function() ...WorldAudit.luau... end)()
-- Run on the local Play server. Park the avatar beside the path (8, 23) first.
local root, v = workspace.Tidebound, Vector3.new
local routes = {
    {
        id = "spawn",
        points = { v(0, 0.13, 34), v(0, 0.14, 11), v(0, 0.47, -16), v(0, 0.14, -45) },
        support = root,
    },
    { id = "summit", points = { v(0, 0.14, -45), v(0, 3.38, -62), v(0, 3.38, -72) }, support = root },
}
for _, s in { -1, 1 } do
    local pts = { v(0, 0.14, 11), v(42 * s, 0.26, 11) }
    for i = 1, 12 do
        local t = i / 12
        table.insert(pts, v(s * (42 + 27 * t), 0.26 + 10.4 * t * (1 - t), 11))
    end
    table.insert(pts, v(78 * s, 0.12, 11))
    table.insert(pts, v(83 * s, 1.2, 11))
    table.insert(routes, { id = if s == -1 then "dawn" else "dusk", points = pts, support = root })
end
local report = audit(root, {
    id = "tidebound-712",
    limit = 3200,
    budgets = { parts = 2100, unanchored = 0, duplicates = 0 },
    routes = routes,
    ground = { { id = "arrival", point = v(0, 0.125, 34), support = root } },
    clearance = {
        { id = "gate", frame = CFrame.new(39, 3.45, 11), size = v(3, 5, 3) },
        { id = "tower", frame = CFrame.new(0, 6.78, -67), size = v(3, 5, 3) },
    },
    roles = { { part = root.Dawn.Heart, query = false, touch = false, collide = false, anchored = true } },
    width = 2,
    height = 5.5,
    step = 1,
    tolerance = 0.79,
    spacing = 1.25,
})
return game:GetService("HttpService"):JSONEncode(report)
