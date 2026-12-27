local layout = require("./Answer")
local function matches(args, c, y, first, last)
    local columns, offset, a, b = layout(table.unpack(args))
    return columns == c and offset == y and a == first and b == last
end
return {
    function()
        return matches({ 401, 720, 21, 21, 24, 0, 200, 0 }, 4, 0, 1, 32)
            and matches({ 1375, 974, 0, 0, 0, 0, 200, 0 }, 8, 0, 1, 96)
    end,
    function()
        return matches({ 400, 312, 20, 20, 8, 8, 47, 0, 47 }, 5, 560, 36, 47)
            and matches({ 400, 312, 20, 20, 8, 8, 47, 540, 6 }, 5, 80, 6, 20)
            and matches({ 400, 312, 20, 20, 8, 8, 47, 121, 12 }, 5, 121, 6, 25)
    end,
    function()
        return matches({ 750, 323, 60, 60, 18, 9, 500, 80 }, 8, 80, 9, 32)
            and matches({ 750, 323, 60, 60, 18, 9, 500, 81 }, 8, 81, 9, 40)
    end,
    function()
        return matches({ 401, 720, 21, 21, 24, 0, 0, 1200, 34 }, 4, 0, 0, 0)
            and matches({ 401, 720, 21, 21, 24, 0, 2, 1200, 34 }, 4, 0, 1, 2)
            and matches({ 72, 136, 0, 0, 0, 0, 12, -1, 0 }, 1, 0, 1, 1)
    end,
    function()
        return matches({ 750, 323, 60, 60, 18, 9, 1000000, 0, 1000000 }, 8, 9999760, 999977, 1000000)
    end,
}
