--!strict
-- Server-side routing only. The caller owns its bounded scheduler and movement commands.
local PathfindingService = game:GetService("PathfindingService")

return function(agent: { [string]: any }, onBlocked: () -> ())
    local generation, index, busy, closed = 0, 1, false, false
    local active: Path? = nil
    local waypoints: { PathWaypoint }? = nil
    local connection: RBXScriptConnection? = nil

    local function cancel()
        generation += 1
        if connection then
            connection:Disconnect()
        end
        if active then
            active:Destroy()
        end
        connection, active, waypoints = nil, nil, nil
    end

    local function plan(start: Vector3, goal: Vector3): (string, { PathWaypoint }?)
        if closed then
            return "closed", nil
        end
        if busy then
            return "busy", nil
        end
        cancel()
        if not ((goal - start).Magnitude <= 3000) then
            return "invalid", nil
        end
        local ticket = generation
        busy = true
        local ok, path = pcall(function()
            return PathfindingService:CreatePath(agent)
        end)
        if not ok then
            busy = false
            return "invalid", nil
        end
        local computed = pcall(function()
            path:ComputeAsync(start, goal)
        end)
        busy = false
        if ticket ~= generation then
            path:Destroy()
            return "stale", nil
        end
        if not computed or path.Status ~= Enum.PathStatus.Success then
            path:Destroy()
            return "unreachable", nil
        end
        local points = path:GetWaypoints()
        if #points == 0 then
            path:Destroy()
            return "empty", nil
        end
        index = 1
        active = path
        waypoints = points
        connection = path.Blocked:Connect(function(blocked: number)
            if ticket == generation and blocked >= index then
                cancel()
                onBlocked()
            end
        end)
        return "ok", points
    end

    -- Pass the exact plan result to reject a late completion from a previous goal.
    local function advance(nextIndex: number, expected: { PathWaypoint }?): boolean
        local current = waypoints
        if not current or (expected and current ~= expected) then
            return false
        end
        if not (nextIndex % 1 == 0 and nextIndex >= index and nextIndex <= #current) then
            return false
        end
        index = nextIndex
        return true
    end

    local function destroy()
        closed = true
        cancel()
    end
    return { plan = plan, advance = advance, cancel = cancel, destroy = destroy }
end
