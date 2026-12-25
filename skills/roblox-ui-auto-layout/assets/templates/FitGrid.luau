--!strict
-- LocalScript calls this once per scroller and owns the returned disconnect function.
return function(scroll: ScrollingFrame, grid: UIGridLayout): () -> ()
    assert(grid.Parent == scroll)
    local minimum, gap, height = 130, 8, 84
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.fromOffset(0, 0)
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    grid.FillDirection = Enum.FillDirection.Horizontal
    grid.CellPadding = UDim2.fromOffset(gap, gap)
    local function fit()
        local width = math.floor(scroll.AbsoluteSize.X - scroll.ScrollBarThickness)
        if width <= 0 then
            return
        end
        local columns = math.max(1, math.floor((width + gap) / (minimum + gap)))
        local cell = math.floor((width - gap * (columns - 1)) / columns)
        grid.FillDirectionMaxCells = columns
        grid.CellSize = UDim2.fromOffset(cell, height)
    end
    local resize = scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    local gutter = scroll:GetPropertyChangedSignal("ScrollBarThickness"):Connect(fit)
    fit()
    return function()
        resize:Disconnect()
        gutter:Disconnect()
    end
end
