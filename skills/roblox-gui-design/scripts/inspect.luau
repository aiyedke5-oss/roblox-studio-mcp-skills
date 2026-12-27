-- Bundle is optional. This chunk only reads the visible Play client.
-- Set screenName to inspect a single interface, or leave nil for all enabled ScreenGuis.
local screenName = nil
local pg = game:GetService("Players").LocalPlayer.PlayerGui
local result = {}
local seen = {}
local function visit(obj, screen, record)
    if obj:IsA("GuiObject") then
        if not obj.Visible then
            return
        end
        record.visible += 1
        local name = obj:GetFullName():sub(#pg:GetFullName() + 2)
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            if obj.Text ~= "" and not obj.TextFits then
                table.insert(record.overflow, name)
            end
        end
        if
            (obj:IsA("ImageLabel") or obj:IsA("ImageButton"))
            and obj.Image ~= ""
            and obj.ImageTransparency < 1
            and not obj.IsLoaded
        then
            table.insert(record.unloaded, name)
        end
        if
            obj:IsA("GuiButton")
            and obj.Interactable
            and not obj:FindFirstAncestorWhichIsA("ScrollingFrame")
        then
            local pos = obj.AbsolutePosition - screen.AbsolutePosition
            local far = pos + obj.AbsoluteSize - screen.AbsoluteSize
            if pos.X < -1 or pos.Y < -1 or far.X > 1 or far.Y > 1 then
                table.insert(record.edgeButtons, name)
            end
        end
    end
    for _, child in ipairs(obj:GetChildren()) do
        visit(child, screen, record)
    end
end
for _, gui in ipairs(pg:GetChildren()) do
    if gui:IsA("ScreenGui") and gui.Enabled and (not screenName or gui.Name == screenName) then
        local record = {
            visible = 0,
            overflow = {},
            unloaded = {},
            edgeButtons = {},
            size = tostring(gui.AbsoluteSize),
        }
        local name = gui.Name
        seen[name] = (seen[name] or 0) + 1
        local key = name
        while result[key] do
            key ..= " [duplicate]"
        end
        record.instanceNumber = seen[name]
        result[key] = record
        visit(gui, gui, record)
    end
end
return game:GetService("HttpService"):JSONEncode(result)
