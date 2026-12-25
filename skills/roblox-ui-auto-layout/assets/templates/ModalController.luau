--!strict
-- Caller owns visibility, keyboard bindings and any existing game input context.
local gui = game:GetService("GuiService")
local input = game:GetService("UserInputService")
local cleanup = require(script.Parent.ConnectionCleanup)
return function(panel: GuiObject, first: GuiButton, back: () -> ())
    assert(first:IsDescendantOf(panel))
    local scope = cleanup(panel)
    local previous: GuiObject? = nil
    local open = false
    local oldGroup = panel.SelectionGroup
    local props =
        { "SelectionBehaviorUp", "SelectionBehaviorDown", "SelectionBehaviorLeft", "SelectionBehaviorRight" }
    local saved = {}
    local dynamic: any = panel
    for _, key in props do
        saved[key] = dynamic[key]
    end
    local function focus()
        if open and input.PreferredInput == Enum.PreferredInput.Gamepad then
            if not gui.SelectedObject or not gui.SelectedObject:IsDescendantOf(panel) then
                gui.SelectedObject = first
            end
        end
    end
    local function set(value: boolean)
        if value == open then
            return
        end
        open = value
        if open then
            previous = gui.SelectedObject
            panel.SelectionGroup = true
            for _, key in props do
                dynamic[key] = Enum.SelectionBehavior.Stop
            end
            focus()
        else
            panel.SelectionGroup = oldGroup
            for _, key in props do
                dynamic[key] = saved[key]
            end
            if gui.SelectedObject and gui.SelectedObject:IsDescendantOf(panel) then
                gui.SelectedObject = if previous
                        and previous.Parent
                        and previous.Selectable
                        and previous.Visible
                    then previous
                    else nil
            end
            previous = nil
        end
    end
    scope.watch(input:GetPropertyChangedSignal("PreferredInput"):Connect(focus))
    scope.watch(input.InputBegan:Connect(function(key, processed)
        if
            open
            and not processed
            and not input:GetFocusedTextBox()
            and (key.KeyCode == Enum.KeyCode.ButtonB or key.KeyCode == Enum.KeyCode.Backspace)
        then
            back()
        end
    end))
    scope.add(function()
        set(false)
    end)
    return set, scope.dispose
end
