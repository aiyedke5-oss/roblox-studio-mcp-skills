local T = game:GetService("ReplicatedStorage"):WaitForChild("Tide")
local screen = script.Parent
local signal = T:WaitForChild("Signal")
local starter = game:GetService("StarterGui")
local input = game:GetService("UserInputService")
for _, kind in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack } do
    starter:SetCoreGuiEnabled(kind, false)
end
local ui = require(T:WaitForChild("Interface"))(screen, function(...)
    signal:FireServer(...)
end)
local cue, destroy = require(T:WaitForChild("Presentation"))(screen, ui)
local heard = false
local listen = signal.OnClientEvent:Connect(function(tag, ...)
    if tag == "State" then
        heard = true
        ui.sync(...)
    elseif tag == "Cue" then
        cue(...)
    end
end)
local map = Instance.new("InputContext")
map.Name = "Adventure"
map.Parent = screen
local keys = {
    Pack = { "B", "ButtonY" },
    Slash = { "F", "ButtonR2" },
    Guard = { "Q", "ButtonL2" },
    Dash = { "E", "ButtonR1" },
    Wave = { "R", "ButtonX" },
    Back = { "ButtonB" },
}
for name, codes in keys do
    local a = Instance.new("InputAction")
    a.Name = name
    a.Parent = map
    for _, code in codes do
        local b = Instance.new("InputBinding")
        b.KeyCode = Enum.KeyCode[code]
        b.Name = code
        b.Parent = a
    end
    a.Pressed:Connect(function()
        if input:GetFocusedTextBox() then
            return
        end
        if name == "Pack" or (name == "Back" and ui.isOpen()) then
            ui.toggle()
        elseif name ~= "Back" then
            ui.act(name)
        end
    end)
end
screen.Destroying:Once(function()
    listen:Disconnect()
    destroy()
    ui.destroy()
end)
repeat
    signal:FireServer("Ready")
    task.wait(1)
until heard or not screen.Parent
