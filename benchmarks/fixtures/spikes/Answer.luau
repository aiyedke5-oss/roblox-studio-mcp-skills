-- Deliberately faulty offline fixture. Keep out of games.
return function(before, after, budget, noise)
    table.sort(before.ms)
    table.sort(after.ms)
    local index = math.floor(#after.ms * 0.95)
    return { old95 = before.ms[index], new95 = after.ms[index], improved = before.ms[index] > after.ms[index] }
end
