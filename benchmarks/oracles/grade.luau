-- Individual checks have fresh fixtures. A failing check must not hide later checks.
local tests = require("./Checks")
for i, check in ipairs(tests) do
    local ok, passed = pcall(check)
    print(i, if ok and passed == true then "PASS" else "FAIL")
end
