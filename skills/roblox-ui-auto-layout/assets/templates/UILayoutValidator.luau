--!strict
-- Inspect a settled, visible, unrotated screen. Scrolling content requires an endpoint check.
return function(screen: ScreenGui, minimum: number)
    local warnings: { string } = {}
    local buttons: { GuiButton } = {}
    local function flag(n: Instance, reason: string)
        table.insert(warnings, n:GetFullName() .. " " .. reason)
    end
    local function visible(n: GuiObject): boolean
        local current: Instance? = n
        while current and current ~= screen do
            if current:IsA("GuiObject") and not current.Visible then
                return false
            end
            current = current.Parent
        end
        return screen.Enabled
    end
    local counts = { buttons = 0, images = 0, unloaded = 0, labels = 0 }
    local start = screen.AbsolutePosition
    local limit = start + screen.AbsoluteSize
    for _, n in screen:GetDescendants() do
        if not n:IsA("GuiObject") or not visible(n) then
            continue
        end
        if n:IsA("TextLabel") or n:IsA("TextButton") or n:IsA("TextBox") then
            counts.labels += 1
            if n.Text ~= "" and not n.TextFits then
                flag(n, "text overflow")
            end
        end
        if n:IsA("ImageButton") or n:IsA("ImageLabel") then
            counts.images += 1
            if not n.IsLoaded then
                counts.unloaded += 1
                flag(n, "image not ready")
            end
        end
        if not n:IsA("GuiButton") then
            continue
        end
        local p = n.AbsolutePosition
        local size = n.AbsoluteSize
        local edge = p + size
        if math.min(size.X, size.Y) < minimum then
            flag(n, "small target")
        end
        if
            not n:FindFirstAncestorOfClass("ScrollingFrame")
            and (p.X < start.X - 1 or p.Y < start.Y - 1 or edge.X > limit.X + 1 or edge.Y > limit.Y + 1)
        then
            flag(n, "outside safe screen")
        end
        for _, other in buttons do
            local o = other.AbsolutePosition
            local far = o + other.AbsoluteSize
            if
                math.min(edge.X, far.X) > math.max(p.X, o.X) + 1
                and math.min(edge.Y, far.Y) > math.max(p.Y, o.Y) + 1
            then
                flag(n, "overlaps " .. other:GetFullName())
            end
        end
        table.insert(buttons, n)
        counts.buttons += 1
    end
    return { counts = counts, warnings = warnings }
end
