-- Deliberately faulty offline fixture. Keep out of games.
return function(size, canEnter)
    local route = {}
    for x = 1, size do
        if not canEnter(x, size / 2) then
            return nil
        end
        table.insert(route, { x, size / 2 })
    end
    return route
end
