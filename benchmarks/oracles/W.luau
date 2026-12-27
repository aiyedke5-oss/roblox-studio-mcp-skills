local compare = require("./Answer")
local function sample(high, tail, n)
    local ms = table.create(n or 22, 16)
    ms[1], ms[2] = 500, 600
    ms[3], ms[5] = high, tail
    return { route = "tower", quality = 4, seed = 32, ms = ms }
end
return {
    function()
        local out = compare(sample(30, 35), sample(21, 32), 20, 2)
        return out.old95 == 30 and out.new95 == 21 and out.new99 == 32 and out.improved == true
    end,
    function()
        return compare(sample(30, 35), sample(20, 32), 20, 2).late == 1
    end,
    function()
        return compare(sample(30, 35), sample(28, 35), 20, 2).improved == false
            and compare(sample(30, 35), sample(24, 36), 20, 2).improved == false
            and compare(sample(30, 35), sample(27, 35), 20, 2).improved == true
    end,
    function()
        for _, key in { "route", "quality", "seed" } do
            local a, b = sample(30, 36), sample(21, 32)
            b[key] = "mismatch"
            assert(compare(a, b, 20, 2) == nil)
        end
        return compare(sample(30, 36), sample(21, 32, 23), 20, 2) == nil
    end,
    function()
        for _, bad in { 0, 0 / 0, -1, math.huge, "17" } do
            local a, b = sample(30, 36), sample(21, 32)
            b.ms[1] = bad
            assert(compare(a, b, 20, 2) == nil)
            assert(compare(b, a, 20, 2) == nil)
        end
        return compare(sample(30, 36, 21), sample(21, 32, 21), 20, 2) == nil
    end,
    function()
        local a, b = sample(30, 36), sample(21, 32)
        local result = compare(a, b, 20, 2)
        return result and a.ms[1] == 500 and b.ms[2] == 600 and b.ms[3] == 21 and a.ms[5] == 36
    end,
}
