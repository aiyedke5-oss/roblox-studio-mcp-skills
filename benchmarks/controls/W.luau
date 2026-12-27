return function(before, after, budget, noise)
    if
        before.route ~= after.route
        or before.quality ~= after.quality
        or before.seed ~= after.seed
        or #before.ms ~= #after.ms
    then
        return nil
    end
    local function stats(ms)
        local n = #ms - 2
        if n < 20 then
            return nil
        end
        local sorted = {}
        local late = 0
        for i, value in ms do
            if type(value) ~= "number" or not (value > 0 and value < math.huge) then
                return nil
            end
            if i <= 2 then
                continue
            end
            if value > budget then
                late += 1
            end
            table.insert(sorted, value)
        end
        table.sort(sorted)
        return sorted[math.ceil(n * 0.95)], sorted[math.ceil(n * 0.99)], late
    end
    local a, b = stats(before.ms)
    local c, d, late = stats(after.ms)
    if not a or not c then
        return nil
    end
    return { old95 = a, new95 = c, new99 = d, late = late, improved = a - c > noise and d <= b }
end
