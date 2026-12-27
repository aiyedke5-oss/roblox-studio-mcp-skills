-- Disposable Studio fixture. The observer never selects the charged account.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId == 0 and game.GameId == 0)
local wire = assert(game.ReplicatedStorage:WaitForChild("StockTrial", 30))
local alias, coins, owned
local revision, receipts, foreign, late = 0, 0, 0, 0
local observer
observer = wire.OnClientEvent:Connect(function(kind, recipient, seq, amount, item)
    if kind == "open" and alias == nil then
        alias = recipient
        wire:FireServer("buy", { itemId = "Lens", sequence = 1, price = 1 })
        for _ = 1, 2 do
            wire:FireServer("buy", { itemId = "Lens", sequence = 1 })
        end
    elseif recipient ~= alias then
        foreign += 1
    elseif kind == "balance" then
        receipts += 1
        if seq > revision then
            revision, coins, owned = seq, amount, item
        else
            late += 1
        end
    elseif kind == "report" then
        observer:Disconnect()
        print("StockTrial client", alias, coins, owned, revision, receipts, foreign, late)
        wire:FireServer("observed", {
            coins = coins,
            owned = owned,
            revision = revision,
            receipts = receipts,
            foreign = foreign,
            late = late,
        })
    end
end)
wire:FireServer("ready")
