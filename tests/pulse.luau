--!strict
local pulse = require("../skills/roblox-combat-hitbox/assets/templates/Pulse")
assert(pulse.crosses(0, 3, 0, 0))
assert(pulse.crosses(6, 24, 12, 4.5)) -- large frame
assert(pulse.crosses(6, 24, 26, 0))
assert(not pulse.crosses(24, 27, 12, 1)) -- moved into a spent region
assert(not pulse.crosses(24, 27, 26, 4.51))
assert(not pulse.crosses(24, 27, 30, 0))
assert(not pulse.crosses(52, 52, 51, 0))
assert(not pulse.crosses(0, 3, -1, 0))
assert(not pulse.crosses(0, 3, 0 / 0, 0))
assert(not pulse.crosses(8, 7, 7, 0))
print("Pulse sweep boundaries passed")
