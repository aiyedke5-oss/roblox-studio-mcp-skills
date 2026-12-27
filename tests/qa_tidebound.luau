-- Run in Edit on the reviewed, newly built integration fixture only.
local run = game:GetService("RunService")
local studio = game:GetService("StudioTestService")
assert(run:IsStudio() and run:IsEdit() and studio.EditModeActive)
assert(game.PlaceId == 0 and game.GameId == 0)
assert(game.ServerScriptService.TideCheck.Enabled and game.ServerScriptService.Tide.ExpeditionServer.Enabled)
assert(
    game.ReplicatedStorage.TideProbe:IsA("RemoteEvent")
        and game.ReplicatedStorage.Tide.Signal:IsA("RemoteEvent")
)
assert(game.StarterPlayer.StarterPlayerScripts.TideObserver.Enabled)
assert(game.StarterGui.Tidebound.Controls.Enabled and not game.StarterGui.Tidebound.ResetOnSpawn)
local result = studio:ExecuteMultiplayerTestAsync(2, "tidebound-integration-v1")
assert(type(result) == "string", "inspect server Output and session state before restarting")
return result
