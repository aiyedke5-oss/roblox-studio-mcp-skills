--!strict
-- Dedicated, nonlooping clip. The caller owns the Animation. Only this function owns the track.
local newGate = require(script.Parent.CueGate)

return function(
    animator: Animator,
    clip: Animation,
    marker: string,
    onCue: (string) -> (),
    fade: number,
    deadline: number
)
    assert(animator:IsDescendantOf(workspace), "Load inside Workspace")
    assert(marker ~= "" and fade > 0 and deadline > fade and deadline < math.huge)
    local track = animator:LoadAnimation(clip)
    local connections: { RBXScriptConnection } = {}
    local timeout: thread? = nil
    local gate = newGate(onCue, function()
        track:Stop(fade)
    end, function()
        for _, connection in connections do
            connection:Disconnect()
        end
        if timeout then
            task.cancel(timeout)
            timeout = nil
        end
        -- Forced teardown can precede Ended, e.g. when the rig leaves Workspace.
        if track.IsPlaying then
            track:Stop(fade)
        end
        track:Destroy()
    end)

    local ok, message = pcall(function()
        track.Looped = false
        track.Priority = Enum.AnimationPriority.Action
        table.insert(connections, track:GetMarkerReachedSignal(marker):Connect(gate.marker))
        table.insert(connections, track.Ended:Connect(gate.finish))
        table.insert(connections, animator.Destroying:Connect(gate.finish))
        timeout = task.delay(deadline, function()
            timeout = nil
            gate.finish()
        end)
        track:Play(fade)
    end)
    if not ok then
        gate.finish()
        error(tostring(message))
    end
    return { cancel = gate.cancel, destroy = gate.finish, active = gate.active }
end
