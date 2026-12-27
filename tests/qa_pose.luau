-- Play client. Tap F once within three seconds, with no movement or other actions.
local char = game.Players.LocalPlayer.Character
local joint = assert(char:FindFirstChild("RightShoulder", true))
local trail = assert(char:FindFirstChild("Glaive"):FindFirstChildWhichIsA("Trail", true))
local start = os.clock()
local base = joint.Transform
local first, last, peak, n = nil, nil, 0, 0
repeat
    game:GetService("RunService").PostSimulation:Wait()
    local dt = os.clock() - start
    if trail.Enabled then
        first = first or dt
        last = dt
        n += 1
        local _, angle = base:ToObjectSpace(joint.Transform):ToAxisAngle()
        peak = math.max(peak, math.abs(angle))
    end
until (first and os.clock() - start - first > 0.9) or os.clock() - start > 4
assert(first and last and n > 1 and peak > 0.15 and not trail.Enabled)
return game.HttpService:JSONEncode({
    joint = joint.ClassName,
    peakRadiansFromIdle = peak,
    litSamples = n,
    span = last - first,
    finished = not trail.Enabled,
})
