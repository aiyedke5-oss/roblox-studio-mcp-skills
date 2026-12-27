--!strict
-- Use a vetted, childless template and a client-local socket already in the world.
local RunService = game:GetService("RunService")
local newBudget = require(script.Parent.BurstBudget)

return function(
    budget: newBudget.Budget,
    socket: Attachment,
    template: ParticleEmitter,
    wanted: number,
    tailLimit: number
): (() -> ())?
    assert(RunService:IsClient(), "Local effects only")
    assert(template.Archivable and #template:GetChildren() == 0)
    assert(tailLimit > 0 and tailLimit < math.huge)
    local parent = socket.Parent
    if not parent or not parent:IsA("BasePart") or not socket:IsDescendantOf(workspace) then
        return nil
    end
    if template.TimeScale <= 0 or template.Lifetime.Max / template.TimeScale > tailLimit then
        return nil
    end
    local count, release = budget.reserve(wanted)
    if not release then
        return nil
    end
    local free = release
    local emitter: ParticleEmitter? = nil
    local timeout: thread? = nil
    local removed: RBXScriptConnection? = nil
    local finished = false
    local function cleanup()
        if finished then
            return
        end
        finished = true
        free()
        if removed then
            removed:Disconnect()
        end
        if timeout then
            task.cancel(timeout)
            timeout = nil
        end
        if emitter then
            emitter:Destroy()
        end
    end
    local ok, message = pcall(function()
        local clone = template:Clone()
        emitter = clone
        clone.Enabled = false
        clone.Rate = 0
        clone.Parent = socket
        removed = socket.Destroying:Connect(cleanup)
        timeout = task.delay(clone.Lifetime.Max / clone.TimeScale, function()
            timeout = nil
            cleanup()
        end)
        clone:Emit(count)
    end)
    if not ok then
        cleanup()
        error(tostring(message))
    end
    return cleanup
end
