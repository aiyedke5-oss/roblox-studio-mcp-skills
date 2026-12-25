--!strict
-- Instantiate per session and action. Supply server monotonic seconds.
return function(capacity: number, perSecond: number, started: number)
    assert(capacity >= 1 and capacity < math.huge and perSecond > 0 and perSecond < math.huge)
    assert(math.abs(started) < math.huge)
    local tokens, updated, readyAt = capacity, started, started
    local function take(now: number): boolean
        if not (now >= updated and now < math.huge) then
            return false
        end
        tokens = math.min(capacity, tokens + (now - updated) * perSecond)
        updated = now
        if tokens < 1 then
            return false
        end
        tokens -= 1
        return true
    end
    local function commitCooldown(now: number, duration: number): boolean
        if not (now >= readyAt and now >= updated and duration >= 0 and now + duration < math.huge) then
            return false
        end
        readyAt = now + duration
        return true
    end
    return { take = take, commitCooldown = commitCooldown }
end
