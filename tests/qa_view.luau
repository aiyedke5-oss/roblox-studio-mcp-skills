-- Run on the local Tidebound Play client after the panel has settled.
local g = game.Players.LocalPlayer.PlayerGui.Tidebound
local seen, small, over, clip, outside, count = {}, {}, {}, {}, {}, 0
local lo = g.AbsolutePosition
local hi = lo + g.AbsoluteSize
for _, item in g:GetDescendants() do
    if not (item:IsA("TextLabel") or item:IsA("GuiButton")) then
        continue
    end
    local visible = true
    local node = item
    while node and node ~= g do
        if node:IsA("GuiObject") and not node.Visible then
            visible = false
            break
        end
        node = node.Parent
    end
    if visible then
        count += 1
        local a, b = item.AbsolutePosition, item.AbsolutePosition + item.AbsoluteSize
        if a.X < lo.X - 1 or a.Y < lo.Y - 1 or b.X > hi.X + 1 or b.Y > hi.Y + 1 then
            table.insert(outside, item.Name)
        end
        if item:IsA("TextLabel") and not item.TextFits then
            table.insert(clip, item.Text)
        end
        if item:IsA("GuiButton") then
            if math.min(item.AbsoluteSize.X, item.AbsoluteSize.Y) < 44 then
                table.insert(small, item.Name .. tostring(item.AbsoluteSize))
            end
            for _, it in seen do
                if a.X < it.b.X and b.X > it.a.X and a.Y < it.b.Y and b.Y > it.a.Y then
                    table.insert(over, it.name .. item.Name)
                end
            end
            table.insert(seen, { name = item.Name, a = a, b = b })
        end
    end
end
return game.HttpService:JSONEncode({
    visible = count,
    buttons = #seen,
    clip = clip,
    small = small,
    outside = outside,
    overlap = over,
    safe = { g.AbsoluteSize.X, g.AbsoluteSize.Y },
    viewport = { workspace.CurrentCamera.ViewportSize.X, workspace.CurrentCamera.ViewportSize.Y },
    open = g.Curtain.Visible,
})
