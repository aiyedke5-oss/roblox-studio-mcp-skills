--!strict
-- Step from a single presentation loop. Callbacks must not yield.
export type Beat = { at: number, key: string, grace: number? }
local function finite(x: number): boolean
    return math.abs(x) < math.huge
end

local function phase(age: number, first: number, last: number): number
    assert(finite(age) and finite(first) and finite(last) and first < last)
    local u = math.clamp((age - first) / (last - first), 0, 1)
    return u * u * (3 - 2 * u)
end

local function new(
    start: number,
    duration: number,
    beats: { Beat },
    onBeat: (string, number) -> (),
    paint: (number, number) -> (),
    release: () -> ()
)
    assert(finite(start) and finite(duration) and duration > 0)
    local rows: { Beat } = {}
    local last = -1
    for _, beat in ipairs(beats) do
        assert(beat.at >= 0 and beat.at >= last and beat.at < duration and beat.key ~= "")
        local grace = beat.grace
        assert(grace == nil or (finite(grace) and grace >= 0))
        table.insert(rows, table.clone(beat))
        last = beat.at
    end
    local cursor, previous = 1, -1
    local done, busy = false, false
    local function cancel()
        if done then
            return
        end
        done = true
        release()
    end
    local function sample(age: number)
        if age >= duration then
            cancel()
            return
        end
        previous = age
        while not done and cursor <= #rows and rows[cursor].at <= age do
            local beat = rows[cursor]
            cursor += 1
            local delay = age - beat.at
            local grace = beat.grace
            if grace == nil or delay <= grace then
                onBeat(beat.key, delay)
            end
        end
        if not done then
            paint(age, age / duration)
        end
    end
    local function step(now: number): boolean
        if done then
            return false
        end
        local age = now - start
        if not finite(age) then
            cancel()
            error("Invalid cue time")
        end
        if busy or age < 0 or age <= previous then
            return true
        end
        busy = true
        local ok, message = pcall(sample, age)
        busy = false
        if not ok then
            cancel()
            error(tostring(message), 0)
        end
        return not done
    end
    return { step = step, cancel = cancel }
end
return { new = new, phase = phase }
