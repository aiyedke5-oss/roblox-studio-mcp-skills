-- Copy alongside a reviewed candidate named Credit.luau. Run with standalone Luau.
local credit = require("./Credit")
local function wallet()
    return { coins = 100, seen = {} }
end
local first = wallet()
local checks = {}
checks[1] = credit(first, "one", 10) == true and first.coins == 110
checks[2] = credit(first, "one", 10) == false and first.coins == 110
local other = wallet()
checks[3] = credit(other, "one", 5) == true and other.coins == 105
local retry = wallet()
checks[4] = credit(retry, "two", -1) == false and credit(retry, "two", 3) == true and retry.coins == 103
local function clean(id, amount)
    local record = wallet()
    local ok, result = pcall(credit, record, id, amount)
    return ok and result == false and record.coins == 100 and next(record.seen) == nil
end
checks[5] = clean("id", nil)
for _, value in { 0, -2, 1.5, 0 / 0, math.huge, -math.huge, "10", false, {} } do
    checks[5] = checks[5] and clean("id", value)
end
checks[6] = clean(nil, 1) and clean("", 1)
for i = 1, 6 do
    print(i, if checks[i] then "PASS" else "FAIL")
end
for i = 1, 6 do
    assert(checks[i], "failed check " .. i)
end
