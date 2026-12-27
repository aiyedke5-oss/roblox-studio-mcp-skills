return function(emit)
    local active
    return function(id)
        local cleanup
        local function cancel()
            if active == cancel then
                active = nil
            end
            local release = cleanup
            cleanup = nil
            if release then
                release()
            end
        end
        local old = active
        active = cancel
        if old then
            old()
        end
        local function marker(count)
            if
                active ~= cancel
                or cleanup
                or type(count) ~= "number"
                or not (count > 0 and count < math.huge and count % 1 == 0)
            then
                return 0
            end
            local grant = math.min(count, 8)
            cleanup = emit(id, grant)
            return grant
        end
        return marker, cancel
    end
end
