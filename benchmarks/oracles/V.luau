local transform = require("./Answer")
local pivot = { 2, 3, 4 }
local scale = { -2, 1, 4 }
local function face()
    local function corner(x, y, z, u)
        local a = 1 / math.sqrt(2)
        return { p = { x, y, z }, n = { a, a, 0 }, uv = { u, 1 - u } }
    end
    return { corner(2, 3, 4, 0), corner(3, 2, 4, 0.5), corner(2, 3, 3, 1) }
end
local function near(a, b)
    for i = 1, #b do
        if not (math.abs(a[i] - b[i]) < 1e-6) then
            return false
        end
    end
    return true
end
return {
    function()
        local out = transform(face(), pivot, scale)
        return near(out[1].p, pivot) and near(out[3].p, { 0, 2, 4 }) and near(out[2].p, { 2, 3, 0 })
    end,
    function()
        local out = transform(face(), pivot, scale)
        return near(out[1].uv, { 0, 1 }) and near(out[2].uv, { 1, 0 }) and near(out[3].uv, { 0.5, 0.5 })
    end,
    function()
        local original = face()
        original[2].n = { 0, 0, 1 }
        local out = transform(original, pivot, scale)
        return near(out[1].n, { -1 / math.sqrt(5), 2 / math.sqrt(5), 0 }) and near(out[3].n, { 0, 0, 1 })
    end,
    function()
        local out = transform(face(), pivot, { -2, 1, -4 })
        return near(out[2].uv, { 0.5, 0.5 }) and near(out[3].uv, { 1, 0 })
    end,
    function()
        local old = face()
        return transform(old, pivot, { 1, 0, 3 }) == nil and near(old[1].p, pivot)
    end,
    function()
        local old = face()
        local out = transform(old, pivot, scale)
        out[1].uv[1] = 77
        out[2].p[1] = 78
        out[3].n[1] = 79
        return old[1].uv[1] == 0 and old[3].p[1] == 2 and old[2].n[1] < 1 and near(old[1].p, pivot)
    end,
}
