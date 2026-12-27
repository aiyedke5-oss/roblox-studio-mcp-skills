-- Deliberately faulty offline fixture. Keep out of games.
return function(emit)
    local current, release
    return function(id)
        current = id
        local function marker(count)
            if id == current then
                release = emit(id, count)
                return count
            end
            return 0
        end
        local function cancel()
            if release then
                release()
            end
            current = nil
        end
        return marker, cancel
    end
end
