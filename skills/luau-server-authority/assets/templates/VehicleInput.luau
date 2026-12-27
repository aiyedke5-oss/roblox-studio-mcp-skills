--!strict
-- Create once per verified driver session. The remote handler owns identity and rate checks.
local function axis(value: unknown): boolean
    return type(value) == "number" and value >= -1 and value <= 1
end

return function(wheelRadius: number, maxSpeed: number, maxSteer: number, timeout: number)
    assert(wheelRadius > 0 and wheelRadius < math.huge and maxSpeed > 0 and maxSpeed < math.huge)
    assert(maxSteer > 0 and maxSteer <= 180 and timeout > 0 and timeout < math.huge)
    local omega = maxSpeed / wheelRadius
    assert(omega < math.huge)
    local closed = false
    local sequence, acceptedAt, drive, turn = 0, -math.huge, 0, 0

    local function submit(now: number, numberInSession: unknown, throttle: unknown, steer: unknown): boolean
        if closed or not (now >= acceptedAt and math.abs(now) < math.huge) then
            return false
        end
        if
            type(numberInSession) ~= "number"
            or not (numberInSession > sequence and numberInSession <= 2147483647 and numberInSession % 1 == 0)
            or not axis(throttle)
            or not axis(steer)
        then
            return false
        end
        sequence, acceptedAt = numberInSession, now
        drive, turn = (throttle :: number) * omega, (steer :: number) * maxSteer
        return true
    end

    local function sample(now: number): (number, number)
        if closed or not (now >= acceptedAt and now - acceptedAt < timeout) then
            return 0, 0
        end
        return drive, turn -- motor radians per second, servo degrees
    end

    local function close()
        closed = true
    end
    return { submit = submit, sample = sample, close = close }
end
