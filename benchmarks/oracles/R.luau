local new = require("./Answer")
local function rig(onRelease)
    local log = {}
    local live = 0
    local start = new(function(id, n)
        assert(live == 0)
        live = n
        table.insert(log, id .. "+" .. n)
        return function()
            assert(live == n)
            live = 0
            table.insert(log, id .. "-")
            if onRelease then
                onRelease()
            end
        end
    end)
    return start, function()
        return table.concat(log, ",")
    end
end
return {
    function()
        local start, trace = rig()
        local marker = start("A")
        return marker(17) == 8 and marker(2) == 0 and trace() == "A+8"
    end,
    function()
        local start, trace = rig()
        local stale, cancel = start("A")
        local marker = start("A")
        marker(2)
        cancel()
        return stale(2) == 0 and trace() == "A+2"
    end,
    function()
        local start, trace = rig()
        start("A")(7)
        local marker, cancel = start("B")
        marker(8)
        cancel()
        return trace() == "A+7,A-,B+8,B-"
    end,
    function()
        local start, trace = rig()
        for _ = 1, 100 do
            local marker, cancel = start("A")
            marker(1)
            cancel()
            cancel()
            assert(marker(1) == 0)
        end
        return trace() == string.rep("A+1,A-,", 99) .. "A+1,A-"
    end,
    function()
        local start, trace, stop
        start, trace = rig(function()
            if stop then
                return
            end
            local fire, cancel = start("C")
            stop = cancel
            fire(3)
        end)
        start("A")(1)
        local stale, cancel = start("B")
        assert(stale(4) == 0)
        cancel()
        stop()
        return trace() == "A+1,A-,C+3,C-"
    end,
    function()
        local start, trace = rig()
        local marker = start("A")
        for _, n in { 0, -1, 1.5, math.huge, 0 / 0, "1", false } do
            assert(marker(n) == 0)
        end
        return marker(2) == 2 and trace() == "A+2"
    end,
}
