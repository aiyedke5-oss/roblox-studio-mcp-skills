--!strict
-- A shared per-client limit on overlapping bursts and requested live particles.
export type Budget = {
    reserve: (number) -> (number, (() -> ())?),
    usage: () -> (number, number),
}

local function positiveInteger(n: number): boolean
    return n > 0 and n < math.huge and n % 1 == 0
end

return function(maxBursts: number, maxParticles: number): Budget
    assert(positiveInteger(maxBursts) and positiveInteger(maxParticles))
    local bursts = 0
    local particles = 0
    local function reserve(wanted: number): (number, (() -> ())?)
        if not positiveInteger(wanted) or bursts == maxBursts or particles == maxParticles then
            return 0, nil
        end
        local granted = math.min(wanted, maxParticles - particles)
        bursts += 1
        particles += granted
        local released = false
        return granted,
            function()
                if not released then
                    released = true
                    bursts -= 1
                    particles -= granted
                end
            end
    end
    return {
        reserve = reserve,
        usage = function()
            return bursts, particles
        end,
    }
end
