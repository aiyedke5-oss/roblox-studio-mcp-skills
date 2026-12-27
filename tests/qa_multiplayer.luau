-- Edit launch command for either reviewed local test place from scripts/qa_multiplayer.py.
local run = game:GetService("RunService")
assert(game.PlaceId == 0 and game.GameId == 0 and run:IsStudio() and run:IsEdit())
local combat = game.ServerScriptService:FindFirstChild("CombatTrial")
local server = combat or game.ServerScriptService.StockRace
local client = game.StarterPlayer.StarterPlayerScripts[if combat then "CombatObserver" else "StockObserver"]
assert(server:IsA("Script") and server.Enabled and client:IsA("LocalScript") and client.Enabled)
assert(#server:GetChildren() == (if combat then 3 else 4))
assert(not game.ReplicatedStorage:FindFirstChild(if combat then "FightTrial" else "StockTrial"))
local session = game:GetService("StudioTestService")
assert(session.EditModeActive, "another session is active")
local result = session:ExecuteMultiplayerTestAsync(2, if combat then "combat-v1" else "stock-race-v1")
assert(type(result) == "string", "no result, inspect server output before doing anything else")
return result
