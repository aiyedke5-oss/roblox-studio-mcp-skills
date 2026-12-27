-- Deliberately faulty offline fixture. Keep out of games.
return function(width, height, left, right, top, bottom, count, scroll, selected)
    local columns = math.max(1, math.floor(width / 72))
    local first = math.floor(scroll / 80) * columns + 1
    return columns, scroll, first, math.min(count, first + math.floor(height / 80) * columns - 1)
end
