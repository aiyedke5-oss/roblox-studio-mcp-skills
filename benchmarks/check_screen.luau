--!strict
-- Read-only probe. Run on Client after transitions settle. Review screenshots separately.
local player = assert(game:GetService("Players").LocalPlayer)
local pg = assert(player:FindFirstChildOfClass("PlayerGui"))
local screen = assert(pg:FindFirstChild("MothpostGui") or pg:FindFirstChild("DriftGui"))
assert(screen:IsA("ScreenGui") and screen.Enabled)
local rootMin = screen.AbsolutePosition
local rootMax = rootMin + screen.AbsoluteSize
local warnings: { string } = {}
local controls: { [string]: { number } } = {}
local missing: { [string]: boolean } = {}
local faint: { string } = {}
local images, labels = 0, 0

local function visible(n: GuiObject, owner: ScreenGui): boolean
    local cur: Instance? = n
    while cur and cur ~= owner do
        if cur:IsA("GuiObject") and not cur.Visible then
            return false
        end
        if cur:IsA("CanvasGroup") and cur.GroupTransparency >= 1 then
            return false
        end
        cur = cur.Parent
    end
    return owner.Enabled
end

local function scan(owner: ScreenGui)
    for _, n in owner:GetDescendants() do
        if not n:IsA("GuiObject") or not visible(n, owner) then
            continue
        end
        if n:IsA("ImageLabel") or n:IsA("ImageButton") then
            if n.Image ~= "" then
                images += 1
                if n.ImageTransparency >= 0.98 then
                    table.insert(faint, n:GetFullName():sub(#pg:GetFullName() + 2))
                end
                if not n.IsLoaded then
                    missing[n.Image] = true
                end
            end
        end
        if n:IsA("TextLabel") or n:IsA("TextButton") or n:IsA("TextBox") then
            if n.Text ~= "" then
                labels += 1
                if not n.TextFits then
                    table.insert(warnings, n.Name .. " overflow")
                end
            end
        end
        if n:IsA("GuiButton") and n.Interactable and n.Active then
            local p, sz = n.AbsolutePosition, n.AbsoluteSize
            local edge = p + sz
            if
                p.X < rootMin.X - 1
                or p.Y < rootMin.Y - 1
                or edge.X > rootMax.X + 1
                or edge.Y > rootMax.Y + 1
            then
                table.insert(warnings, n.Name .. " beyond safe bounds")
            end
            if math.min(sz.X, sz.Y) < 43.99 then
                table.insert(warnings, n.Name .. " under 44")
            end
            for name, b in controls do
                if
                    math.min(b[1] + b[3], edge.X) > math.max(b[1], p.X) + 1
                    and math.min(b[2] + b[4], edge.Y) > math.max(b[2], p.Y) + 1
                then
                    table.insert(warnings, n.Name .. " over " .. name)
                end
            end
            if controls[n.Name] then
                table.insert(warnings, n.Name .. " duplicate")
            end
            controls[n.Name] = { p.X, p.Y, sz.X, sz.Y }
        end
    end
end

scan(screen)
local bg = pg:FindFirstChild("Scenery")
if bg and bg:IsA("ScreenGui") then
    scan(bg)
end
return {
    root = tostring(screen.AbsoluteSize),
    altitude = screen:GetAttribute("Altitude"),
    sampled = screen:GetAttribute("Sampled"),
    round = screen:GetAttribute("Round"),
    selected = screen:GetAttribute("Selected"),
    sent = screen:GetAttribute("Sent"),
    controls = controls,
    images = images,
    labels = labels,
    missing = missing,
    nearlyTransparent = faint,
    warnings = warnings,
    descendants = #screen:GetDescendants(),
}
