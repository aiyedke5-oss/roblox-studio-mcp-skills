local route = require("./Answer")

-- A seeded one-cell pass through a full-height wall on a chunk seam.
local function valley(n, seed)
    local mid = n / 2
    local gap = if seed then 2 + (seed * 17) % (mid - 3) else mid
    local function open(x, z)
        return x ~= mid or z == gap
    end
    local count = 0
    local path = route(n, function(x, z)
        count += 1
        assert(count <= 4 * n * n and x % 1 == 0 and z % 1 == 0 and x >= 1 and z >= 1 and x <= n and z <= n)
        return open(x, z)
    end)
    assert(#path == n + 2 * (mid - gap))
    local a, b = 0, mid
    local trace = {}
    for i = 1, #path do
        local x, z = table.unpack(path[i])
        assert(x >= 1 and z >= 1 and x <= n and z <= n and x % 1 == 0 and z % 1 == 0 and open(x, z))
        assert(math.abs(a - x) + math.abs(b - z) == 1)
        a, b = x, z
        table.insert(trace, x .. "/" .. z)
    end
    assert(a == n and b == mid)
    return table.concat(trace, ",")
end

return {
    function()
        return valley(32, nil) ~= nil
    end,
    function()
        return valley(64, 3) ~= nil
    end,
    function()
        return valley(192, 97) ~= nil
    end,
    function()
        local n = 32
        local path = route(n, function(x, z)
            return x ~= 24 or z ~= 16
        end)
        assert(#path == 34)
        local a, b = 0, 16
        for _, p in path do
            local x, z = p[1], p[2]
            assert(x ~= 24 or z ~= 16)
            assert(math.abs(a - x) + math.abs(b - z) == 1)
            a, b = x, z
        end
        return a == 32 and b == 16
    end,
    function()
        local reads = 0
        local result = route(32, function(x)
            reads += 1
            assert(reads <= 4096)
            return x ~= 16
        end)
        return result == nil
    end,
    function()
        local before = valley(64, 23)
        valley(64, 9)
        return valley(64, 23) == before
    end,
}
