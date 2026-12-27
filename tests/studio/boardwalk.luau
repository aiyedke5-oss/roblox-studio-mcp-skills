--!strict
-- Edit, isolated local fixture. Only this script's own model is removed.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
local deck = Instance.new("ProceduralModel")
deck.Name = "BoardwalkFixture"
local function check()
    local generator = game.ServerStorage.TestKit.Boardwalk:Clone()
    generator.Parent = deck
    deck.Size = Vector3.new(8, 1, 40)
    deck.Parent = workspace
    deck.Generator = generator
    local function count(expected: number)
        deck:WaitForGenerationAsync()
        local parts = 0
        local solid = 0
        for _, node in deck:GetDescendants() do
            if node:IsA("BasePart") then
                parts += 1
                if node.CanCollide then
                    solid += 1
                    assert(node.Name == "WalkSurface")
                end
            end
        end
        assert(
            parts == expected + 1 and solid == 1,
            tostring(parts) .. " parts " .. tostring(deck.GenerationError)
        )
    end
    count(20)
    deck:SetAttribute("PlankLength", 4)
    count(10)
    deck.Size = Vector3.new(8, 1, 24)
    count(6)
end
local ok, reason = pcall(check)
deck:Destroy()
assert(ok, tostring(reason))
return "WORLD06 PASS regeneration at 20, 10 and 6 planks and a single collider"
