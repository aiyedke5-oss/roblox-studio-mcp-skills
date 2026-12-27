local inspect = require("./Answer")

local function plan()
    return {
        file = "test",
        nonce = "1",
        id = "op7",
        entries = {
            { key = "tower", before = "a", after = "b" },
            { key = "arch", before = "c", after = "d" },
            { key = "steps", before = "e", after = "f" },
        },
    }
end
local function copy(flags)
    local live = { file = "test", nonce = "1", values = {} }
    for i, entry in plan().entries do
        local done = flags:sub(i, i) == "1"
        live.values[entry.key] = if done
            then { digest = entry.after, stamp = "op7" }
            else { digest = entry.before }
    end
    return live
end
local function matches(expected, keys, snapshots)
    local status, pending = inspect(plan(), snapshots)
    return status == expected and table.concat(pending, ",") == keys
end
local function freeze(t)
    for _, v in t do
        if type(v) == "table" then
            freeze(v)
        end
    end
    return table.freeze(t)
end
return {
    function()
        local other = copy("000")
        other.nonce = "2"
        return matches("complete", "", { other, copy("111") })
    end,
    function()
        return matches("unchanged", "tower,arch,steps", { copy("000") })
    end,
    function()
        return matches("partial", "tower,steps", { copy("010") })
    end,
    function()
        local other = copy("000")
        other.file = "test2"
        return matches("unavailable", "", {})
            and matches("unavailable", "", { other })
            and matches("unavailable", "", { copy("111"), copy("111") })
    end,
    function()
        local changed = copy("100")
        for _, value in
            {
                { digest = "f" },
                { digest = "f", stamp = "op8" },
                { digest = "e", stamp = "op7" },
                {
                    digest = "g",
                },
            }
        do
            changed.values.steps = value
            assert(matches("conflict", "", { changed }))
        end
        changed.values.steps = nil
        return matches("conflict", "", { changed })
    end,
    function()
        return inspect(freeze(plan()), freeze({ copy("110") })) == "partial"
    end,
}
