return function(size, canEnter)
    local function cell(x, z)
        return x + (z - 1) * size
    end
    local function pos(id)
        return (id - 1) % size + 1, math.ceil(id / size)
    end
    local origin, goal = cell(1, size / 2), cell(size, size / 2)
    if not canEnter(1, size / 2) then
        return nil
    end
    local queue, head, previous = { origin }, 1, { [origin] = 0 }
    local dirs = { { 1, 0 }, { 0, 1 }, { 0, -1 }, { -1, 0 } }
    while head <= #queue do
        local id = queue[head]
        head += 1
        if id == goal then
            local route = {}
            while id ~= 0 do
                table.insert(route, { pos(id) })
                id = previous[id]
            end
            for i = 1, math.floor(#route / 2) do
                local j = #route + 1 - i
                route[i], route[j] = route[j], route[i]
            end
            return route
        end
        local x, z = pos(id)
        for _, delta in dirs do
            local a, b = x + delta[1], z + delta[2]
            if a < 1 or b < 1 or a > size or b > size then
                continue
            end
            local nextId = cell(a, b)
            if not previous[nextId] and canEnter(a, b) then
                previous[nextId] = id
                table.insert(queue, nextId)
            end
        end
    end
    return nil
end
