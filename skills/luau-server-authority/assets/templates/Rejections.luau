--!strict
-- One counter per server-owned session and reason. Return only bounded log fields.
type Code = "shape" | "rate" | "denied"
return function(reason: Code, interval: number)
    assert(interval > 0 and interval < math.huge)
    local nextReport, count = 0, 0
    return function(now: number): (Code?, number)
        count = math.min(count + 1, 1000000)
        if now < nextReport then
            return nil, 0
        end
        nextReport = now + interval
        local total = count
        count = 0
        return reason, total
    end
end
