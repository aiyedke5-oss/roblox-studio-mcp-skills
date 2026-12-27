local claim = require("./Answer")

local function fresh(session, amount)
    return { session = session, coins = 100, earned = { gale = amount }, receipts = {} }
end

local function store(mode)
    local users = { a = fresh("new", 27), b = fresh("old", 9) }
    local calls = 0
    local function update(user, transform)
        calls += 1
        local old = users[user]
        local nextValue = transform(old)
        if mode == "contended" then
            assert(old.coins == 100 and next(old.receipts) == nil)
            old.coins = 127
            old.receipts.gale = true
            nextValue = transform(old)
        end
        if nextValue == nil then
            return false
        end
        users[user] = nextValue
        if mode == "lost" then
            error("lost acknowledgement")
        end
        return true
    end
    return update, users, function()
        return calls
    end
end

local req = { chest = "gale" }
return {
    function()
        local update, p = store()
        local old = p.a
        return claim(update, "a", "new", req) == true
            and p.a.coins == 127
            and p.a.receipts.gale == true
            and old.coins == 100
            and next(old.receipts) == nil
            and p.a.earned.gale == 27
    end,
    function()
        local update, p = store()
        claim(update, "a", "new", req)
        return claim(update, "b", "old", req) == true
            and p.b.coins == 109
            and p.a.coins == 127
            and claim(update, "a", "new", req) == false
            and p.a.coins == 127
    end,
    function()
        local update, p, calls = store("lost")
        return claim(update, "a", "new", req) == false
            and calls() == 1
            and p.a.coins == 127
            and claim(update, "a", "new", req) == false
            and calls() == 2
            and p.a.coins == 127
    end,
    function()
        local update, p = store()
        return claim(update, "a", "old", req) == false
            and p.a.coins == 100
            and not p.a.receipts.gale
            and claim(update, "unknown", "new", req) == false
    end,
    function()
        local update, p = store()
        for _, invalid in
            {
                false,
                "gale",
                {},
                { chest = 3 },
                { chest = "missing" },
                { chest = "gale", owner = "b" },
                { chest = "gale", amount = 0 / 0 },
                { chest = "gale", extra = false },
            }
        do
            assert(claim(update, "a", "new", invalid) == false)
        end
        local long = string.rep("x", 33)
        p.a.earned[long] = 1
        p.a.earned[""] = 1
        return claim(update, "a", "new", { chest = long }) == false
            and claim(update, "a", "new", { chest = "" }) == false
            and p.a.coins == 100
            and p.b.coins == 100
            and next(p.a.receipts) == nil
            and next(p.b.receipts) == nil
    end,
    function()
        local update, p, calls = store("contended")
        return claim(update, "a", "new", req) == false
            and calls() == 1
            and p.a.coins == 127
            and p.a.receipts.gale
    end,
}
