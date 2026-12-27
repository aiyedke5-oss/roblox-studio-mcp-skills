-- Local observer. Inputs carry no target or damage.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId == 0 and game.GameId == 0)
local me = game:GetService("Players").LocalPlayer
local wire = assert(game.ReplicatedStorage:WaitForChild("FightTrial", 35))
local original
local function observe(phase, health)
    local deadline = os.clock() + 12
    repeat
        local npc = workspace:FindFirstChild("TrialTarget")
        local body = npc and npc:FindFirstChild("HumanoidRootPart")
        local actor = npc and npc:FindFirstChildOfClass("Humanoid")
        local moved = body and body.Position.Z < -3
        if me.Character and body and actor and actor.Health == health and moved == (phase ~= "initial") then
            if phase == "initial" then
                original = me.Character
            end
            wire:FireServer(
                phase,
                actor.Health,
                body.Position.Z,
                original ~= nil and original ~= me.Character
            )
            return
        end
        task.wait(0.05)
    until os.clock() >= deadline
    wire:FireServer("missing")
end
wire.OnClientEvent:Connect(function(phase)
    if phase == "arm" then
        wire:FireServer("intent", 1)
    elseif phase == "strike" then
        for _ = 1, 2 do
            wire:FireServer("intent", 2)
        end
    elseif phase == "leave" then
        local service = game:GetService("StudioTestService")
        if not service:CanLeaveTest() then
            wire:FireServer("unsupported")
            return
        end
        service:LeaveTest()
    else
        observe(phase, if phase == "initial" then 100 else 72)
    end
end)
wire:FireServer("ready")
