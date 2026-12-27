--!strict
-- One server-owned agent on an unobstructed horizontal disk. No Instances or timers.
export type Settings = { radius: number, aggro: number, speed: number, stop: number, spacing: number? }
export type State = "Patrol" | "Chase" | "Return" | "Hold" | "Idle" | "Frozen"

local function valid(v: Vector3): boolean
    return typeof(v) == "Vector3" and v.Magnitude <= 1000000
end

local function new(home: Vector3, patrol: { Vector3 }, settings: Settings)
    local radius, aggro, speed, stop = settings.radius, settings.aggro, settings.speed, settings.stop
    assert(valid(home) and radius > 0 and radius <= 100000)
    assert(aggro > 0 and aggro <= 100000 and stop >= 0 and stop <= aggro)
    assert(speed > 0 and speed <= 10000 and #patrol <= 128)
    local spacing = settings.spacing or 0
    assert(spacing >= 0 and spacing <= math.min(stop, radius))
    local function planar(point: Vector3): Vector3
        return Vector3.new(point.X, home.Y, point.Z)
    end
    local route: { Vector3 } = {}
    for i = 1, #patrol do
        local p = patrol[i]
        assert(valid(p) and (planar(p) - home).Magnitude <= radius, "patrol outside leash")
        route[i] = planar(p)
    end
    local current, index, returning = home, 1, false
    local function step(
        _self: unknown,
        dt: number,
        targets: { Vector3 },
        frozen: boolean?
    ): (Vector3, State, number?)
        assert(dt >= 0 and dt < math.huge and #targets <= 256)
        if frozen then
            return current, "Frozen", nil
        end
        local stride = speed * math.min(dt, 0.25)
        local function advance(goal: Vector3, gap: number): boolean
            local delta = goal - current
            local distance = delta.Magnitude
            if distance <= gap then
                return true
            end
            local reached = distance - gap <= stride
            if reached and gap == 0 then
                current = goal
            else
                current += delta * (math.min(stride, distance - gap) / distance)
            end
            return reached
        end

        local nearest, best = nil :: number?, aggro
        for i = 1, #targets do
            local p = targets[i]
            if valid(p) then
                local target = planar(p)
                local d = (target - current).Magnitude
                if (target - home).Magnitude <= radius and (d < best or (not nearest and d == best)) then
                    nearest, best = i, d
                end
            end
        end
        if nearest then
            returning = true
            local target = planar(targets[nearest])
            -- Keep a large model clear of the avatar, including coincident centers.
            if best < spacing - 0.001 then
                local away = if best > 0.001 then current - target else Vector3.new(0, 0, -1)
                local goal = target + away * (spacing / away.Magnitude)
                if (goal - home).Magnitude > radius then
                    local inward = home - target
                    goal = target + inward * (spacing / inward.Magnitude)
                end
                local reached = advance(goal, 0)
                return current, if reached then "Hold" else "Chase", nearest
            end
            local held = advance(target, stop)
            return current, if held then "Hold" else "Chase", nearest
        end
        if returning then
            returning = not advance(home, 0)
            return current, "Return", nil
        end
        if #route == 0 then
            return current, "Idle", nil
        end
        if advance(route[index], 0) then
            index = index % #route + 1
        end
        return current, "Patrol", nil
    end
    return table.freeze({ step = step })
end

return table.freeze({ new = new })
