-- This wrapper needs the embedded sources from assemble.py. Use a new, empty local file.
assert(game.PlaceId == 0 and game.GameId == 0 and game:GetService("RunService"):IsEdit(), "Local Edit only")
local shared = game:GetService("ReplicatedStorage")
local scripts = game:GetService("ServerScriptService")
local starter = game:GetService("StarterGui")
local controllers = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
assert(controllers, "No starter scripts container")
for _, root in { shared, scripts, starter, controllers } do
    assert(#root:GetChildren() == 0, "Use an empty file. Occupied: " .. root:GetFullName())
end
for _, n in workspace:GetChildren() do
    assert(n:IsA("Camera") or n:IsA("Terrain"), "Expected empty Workspace")
end
local map = Instance.new("Folder")
local ui = Instance.new("Folder")
local server = Instance.new("Folder")
local client = Instance.new("Folder")
local screen = Instance.new("ScreenGui")
map.Name = "SunfinBay"
ui.Name = "Sunfin"
server.Name = "SunfinServer"
client.Name = "SunfinClient"
screen.Name = "SunfinGui"
local function put(class: string, parent: Instance, name: string, source: string)
    local obj: any = Instance.new(class)
    obj.Name = name
    obj.Source = source
    assert(obj.Source == source, "Source mismatch")
    obj.Parent = parent
end
local lighting = game:GetService("Lighting")
local before = { lighting.ClockTime, lighting.OutdoorAmbient, lighting.Ambient, lighting.Brightness }
local orientation = starter.ScreenOrientation
local cam = workspace.CurrentCamera
local frame, fov = if cam then cam.CFrame else nil, if cam then cam.FieldOfView else nil
local function build()
    -- INSERT SOURCES
    local remote = Instance.new("RemoteEvent")
    remote.Name = "Request"
    remote.Parent = ui
    ui.Parent = shared
    Interface(screen, ui)
    Scene(map)
    server.Parent = scripts
    client.Parent = controllers
    map.Parent = workspace
    starter.ScreenOrientation = Enum.ScreenOrientation.Sensor
    screen.Parent = starter
end
local ok, message = pcall(build)
if not ok then
    for _, owned in { screen, client, server, ui, map } do
        owned:Destroy()
    end
    lighting.ClockTime, lighting.OutdoorAmbient, lighting.Ambient, lighting.Brightness = table.unpack(before)
    if cam and cam == workspace.CurrentCamera and frame and fov then
        cam.CFrame, cam.FieldOfView = frame, fov
    end
    starter.ScreenOrientation = orientation
    error(tostring(message))
end
return {
    objects = #map:GetDescendants(),
    interface = #screen:GetDescendants(),
    modules = #ui:GetChildren() - 1,
}
