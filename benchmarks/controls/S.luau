return function(width, height, left, right, top, bottom, count, scroll, selected)
    local cols = math.min(8, math.floor((width - left - right) / 72))
    if count == 0 then
        return cols, 0, 0, 0
    end
    local h = height - top - bottom - 56
    scroll = math.clamp(scroll, 0, math.max(0, math.ceil(count / cols) * 80 - h))
    if type(selected) == "number" and selected % 1 == 0 and selected >= 1 and selected <= count then
        local rowTop = math.floor((selected - 1) / cols) * 80
        scroll = math.clamp(scroll, rowTop + 80 - h, rowTop)
    end
    return cols,
        scroll,
        math.floor(scroll / 80) * cols + 1,
        math.min(count, math.ceil((scroll + h) / 80) * cols)
end
