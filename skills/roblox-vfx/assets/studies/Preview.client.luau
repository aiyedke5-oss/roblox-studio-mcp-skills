local tool = script.Parent
local m = tool:WaitForChild("VFX")
local Film = require(m)
local active
local function stop()
    if active then
        active:Destroy()
        active = nil
    end
end
tool.Unequipped:Connect(stop)
tool.Destroying:Connect(stop)
tool.Activated:Connect(function()
    if active and not active.done then
        return
    end
    local ch = tool.Parent
    if not ch:FindFirstChild("HumanoidRootPart") then
        return
    end
    local built, scene = pcall(Film.new, ch)
    if not built then
        warn(scene)
        return
    end
    active = scene
    local ok, err = pcall(active.Play, active, tool:GetAttribute("AudioAsset"))
    if not ok then
        stop()
        warn(err)
    end
end)
game:GetService("ContentProvider"):PreloadAsync(m:GetChildren())
