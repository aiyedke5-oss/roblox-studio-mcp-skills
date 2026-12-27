--!strict
-- Server-only sample. The box extends along local -Z. Inputs are game-owned, never a remote payload.
return function(
    attacker: Model,
    frame: CFrame,
    size: Vector3,
    registered: { [BasePart]: Humanoid },
    seen: { [Humanoid]: boolean },
    eligible: (Humanoid) -> boolean
): { Humanoid }
    local results: { Humanoid } = {}
    local source = attacker:FindFirstChildOfClass("Humanoid")
    if not source or not (source.Health > 0) or not attacker:IsDescendantOf(workspace) then
        return results
    end
    assert(size.X > 0 and size.Y > 0 and size.Z > 0 and size.Magnitude < math.huge)
    local box = frame * CFrame.new(0, 0, -size.Z / 2)
    local params = OverlapParams.new()
    params.ExcludeInstances = { attacker }
    local rays = RaycastParams.new()
    rays.ExcludeInstances = { attacker }
    for _, part in workspace:GetPartBoundsInBox(box, size, params) do
        local target = registered[part]
        if not target or seen[target] or target == source or not (target.Health > 0) then
            continue
        end
        local rig = target.Parent
        if not rig or not rig:IsA("Model") or part.Parent ~= rig or not rig:IsDescendantOf(workspace) then
            continue
        end
        local point = box:PointToObjectSpace(part.Position)
        if
            math.abs(point.X) > size.X / 2
            or math.abs(point.Y) > size.Y / 2
            or math.abs(point.Z) > size.Z / 2
        then
            continue
        end
        local delta = part.Position - frame.Position
        if delta.Magnitude > size.Z or delta.Magnitude < 0.001 then
            continue
        end
        local hit = workspace:Raycast(frame.Position, delta, rays)
        -- A shield or accessory may share the rig. Only this sampled hurtbox proves visibility.
        if hit and hit.Instance == part and eligible(target) == true then
            seen[target] = true
            table.insert(results, target)
        end
    end
    return results
end
