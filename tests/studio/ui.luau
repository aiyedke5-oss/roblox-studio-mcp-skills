--!strict
-- Play Client command. One run per viewport. Remove the named fixture after capture.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsClient())
local player = game:GetService("Players").LocalPlayer
local gui = player:FindFirstChildOfClass("PlayerGui")
assert(gui and not gui:FindFirstChild("InventoryFixture"))
local fit = require(game.ReplicatedStorage.TestKit.FitGrid)
local screen = Instance.new("ScreenGui")
screen.Name = "InventoryFixture"
screen.ResetOnSpawn = false
screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
local scroll = Instance.new("ScrollingFrame")
scroll.AnchorPoint = Vector2.new(0.5, 0.5)
scroll.Position = UDim2.fromScale(0.5, 0.48)
scroll.Size = UDim2.fromScale(0.76, 0.60)
scroll.ScrollBarThickness = 8
scroll.BackgroundColor3 = Color3.fromRGB(244, 239, 224)
scroll.Parent = screen
local grid = Instance.new("UIGridLayout")
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = scroll
local tiles: { TextButton } = {}
for i = 1, 48 do
    local button = Instance.new("TextButton")
    button.Name = "Slot" .. i
    button.LayoutOrder = i
    button.Text = if i == 1 then "Lighthouse keeper's brass lantern" else "Supply " .. i
    button.TextWrapped = true
    button.TextSize = 16
    button.Font = Enum.Font.GothamMedium
    button.TextColor3 = Color3.fromRGB(255, 255, 245)
    button.BackgroundColor3 = if i == 1 then Color3.fromRGB(137, 60, 36) else Color3.fromRGB(26, 82, 84)
    button.Parent = scroll
    table.insert(tiles, button)
end
screen.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = scroll
local disconnect = fit(scroll, grid, scale)
local function check()
    task.wait(0.45)
    local width = scroll.AbsoluteSize.X
    local columns = grid.AbsoluteCellCount.X
    assert(columns > 0 and tiles[1].AbsoluteSize.X >= 100 and tiles[1].AbsoluteSize.Y >= 44, "target size")
    for i, button in tiles do
        assert(button.TextFits, "text overflow")
        local pos = button.AbsolutePosition - scroll.AbsolutePosition
        assert(pos.X >= -1 and pos.X + button.AbsoluteSize.X <= width + 1, "horizontal clip")
        if i > columns then
            local above = tiles[i - columns]
            assert(button.AbsolutePosition.Y >= above.AbsolutePosition.Y + above.AbsoluteSize.Y, "overlap")
        end
    end
    scroll.CanvasPosition =
        Vector2.new(0, math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y))
    task.wait(0.2)
    local last = tiles[#tiles]
    local bottom = last.AbsolutePosition.Y + last.AbsoluteSize.Y
    assert(
        bottom <= scroll.AbsolutePosition.Y + scroll.AbsoluteWindowSize.Y + 1
            and bottom > scroll.AbsolutePosition.Y,
        "last row"
    )
    scroll.CanvasPosition = Vector2.zero
    for _, factor in { 0.8, 1.15, 1 } do
        scale.Scale = factor
        task.wait(0.18)
        assert(grid.AbsoluteCellCount.X == columns, "double-scaled column count")
        local lastTile = tiles[columns]
        local edge = lastTile.AbsolutePosition.X + lastTile.AbsoluteSize.X - scroll.AbsolutePosition.X
        assert(edge <= scroll.AbsoluteSize.X + 1 and edge >= scroll.AbsoluteSize.X - 24, "scaled grid edge")
    end
    return {
        viewport = tostring(workspace.CurrentCamera.ViewportSize),
        columns = columns,
        cell = tostring(tiles[1].AbsoluteSize),
        rows = grid.AbsoluteCellCount.Y,
    }
end
local ok, result = pcall(check)
disconnect()
if not ok then
    screen:Destroy()
    error(tostring(result))
end
return result
