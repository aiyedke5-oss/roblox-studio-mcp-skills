-- Installed in StarterPlayerScripts only by the local integration fixture.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId == 0 and game.GameId == 0)
local storage = game:GetService("ReplicatedStorage")
local wire = assert(storage:WaitForChild("TideProbe", 20))
local signal = assert(storage:WaitForChild("Tide", 20)):WaitForChild("Signal", 10)
local me = game:GetService("Players").LocalPlayer
local firstPosition, firstScreen, originalA, alias, base
local latest, replies, foreign, grants, receipts, moved = nil, 0, 0, 0, 0, false

signal.OnClientEvent:Connect(function(op, life, last, data, reason)
    if op ~= "State" then
        return
    end
    replies += 1
    latest = { life = life, last = last, data = data }
    if last ~= 0 and (not base or (last ~= base + 1 and last ~= base + 2)) then
        foreign += 1
    end
    if reason ~= "" then
        receipts += 1
        if last == base + 1 and data.coins == 15 then
            grants += 1
        end
    end
end)

local function untilReady(test, timeout)
    local deadline = os.clock() + timeout
    repeat
        if test() then
            return true
        end
        task.wait(0.1)
    until os.clock() >= deadline
    return false
end

local function view(expected)
    local gui = me:FindFirstChildOfClass("PlayerGui")
    local n = gui and gui:FindFirstChild("Tidebound")
    local gold = n and n:FindFirstChild("GoldAmount", true)
    if not n or not n.Enabled or not n.Controls.Enabled or not gold or tonumber(gold.Text) ~= expected then
        return nil
    end
    if gold.TextTransparency == 1 or gold.AbsoluteSize.X <= 0 or gold.AbsoluteSize.Y <= 0 then
        return nil
    end
    local ancestor = gold
    while ancestor and ancestor ~= n do
        if ancestor:IsA("GuiObject") and not ancestor.Visible then
            return nil
        end
        ancestor = ancestor.Parent
    end
    local copies = 0
    for _, child in gui:GetChildren() do
        if child.Name == "Tidebound" then
            copies += 1
        end
    end
    return if copies == 1 then n else nil
end

local function observe(stage, playerA)
    local expected = if stage == "initial" then 0 else 15
    local before = replies
    if stage == "initial" then
        if
            not untilReady(function()
                return me.Character
                    and me.Character:FindFirstChild("Glaive")
                    and playerA.Character
                    and view(0)
            end, 35)
        then
            return false
        end
        originalA, firstScreen = playerA.Character, view(0)
    elseif stage == "daily" then
        -- No input injection into Controls. The real client receives and renders its private State.
        signal:FireServer("Win", 1, base, "")
        for _, serial in { -7, base + 100.5, 2147483648 } do
            signal:FireServer("Daily", 1, serial, "")
        end
        signal:FireServer("Daily", 1, base + 1, "")
        signal:FireServer("Daily", 1, base + 1, "")
        signal:FireServer("Daily", 1, base + 2, "")
    else
        if
            not untilReady(function()
                return playerA.Character
                    and playerA.Character ~= originalA
                    and playerA.Character:FindFirstChild("Glaive")
            end, 14)
        then
            return false
        end
        before = replies
        if alias == "A" then
            signal:FireServer("Act", 1, base + 3, "Slash")
        end
    end

    local sent, nextReady, readyReply = false, 0, false
    local proxy
    local present = untilReady(function()
        proxy = workspace:FindFirstChild("Regent")
        if proxy then
            firstPosition = firstPosition or proxy.Position
            moved = moved or (proxy.Position - firstPosition).Magnitude > 0.5
        end
        if stage ~= "daily" then
            if sent and replies > before then
                readyReply = true
            elseif os.clock() > nextReady then
                signal:FireServer("Ready")
                sent = true
                nextReady = os.clock() + 1.2
            end
        elseif replies > before and latest and latest.last == base + 2 then
            readyReply = true
        end
        return readyReply
            and latest
            and moved
            and proxy
            and proxy:GetAttribute("Round") ~= nil
            and proxy:GetAttribute("Health") ~= nil
            and view(expected)
    end, 14)
    if not present then
        return false
    end
    local record = latest.data
    local screen = view(expected)
    wire:FireServer(stage, {
        life = latest.life,
        last = latest.last,
        revision = record.revision,
        coins = record.coins,
        wins = record.wins,
        gold = tonumber(screen:FindFirstChild("GoldAmount", true).Text),
        sameScreen = screen == firstScreen,
        grants = grants,
        receipts = receipts,
        foreign = foreign,
        moved = moved,
        health = proxy:GetAttribute("Health"),
        round = proxy:GetAttribute("Round"),
        reset = originalA ~= playerA.Character,
    })
    return true
end

wire.OnClientEvent:Connect(function(stage, value)
    if stage == "hello" then
        alias, base = value, if value == "A" then 100 else 200
        return
    end
    local ok, read = pcall(observe, stage, value)
    if not ok then
        wire:FireServer("error")
    elseif not read then
        wire:FireServer("missing")
    end
end)
untilReady(function()
    if alias then
        return true
    end
    wire:FireServer("hello")
    return false
end, 30)
