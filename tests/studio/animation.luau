--!strict
-- Run on Client in an unpublished, disposable Studio Play session.
local run = game:GetService("RunService")
assert(game.PlaceId == 0 and run:IsStudio() and run:IsClient())
local kit = game:GetService("ReplicatedStorage").TestKit
local play = require(kit.PlayCue)
local budget = require(kit.BurstBudget)(1, 5)
local impact = require(kit.Impact)
local rig = Instance.new("Model")
rig.Name = "LocalCueFixture"
local sequence = Instance.new("KeyframeSequence")
local template = Instance.new("ParticleEmitter")

local function test()
    local root = Instance.new("Part")
    root.Name = "Root"
    root.Anchored = true
    root.CanCollide = false
    root.Size = Vector3.one
    root.CFrame = assert(workspace.CurrentCamera).CFrame * CFrame.new(0, 0, -10)
    root.Parent = rig
    rig.PrimaryPart = root
    local tip = root:Clone()
    tip.Name = "Tip"
    tip.Anchored = false
    tip.Parent = rig
    local motor = Instance.new("Motor6D")
    motor.Part0 = root
    motor.Part1 = tip
    motor.C0 = CFrame.new(0, 1, 0)
    motor.Parent = root
    local socket = Instance.new("Attachment")
    socket.Parent = tip
    local controller = Instance.new("AnimationController")
    controller.Parent = rig
    local animator = Instance.new("Animator")
    animator.Parent = controller
    rig.Parent = workspace

    local function frame(t: number, x: number)
        local key = Instance.new("Keyframe")
        key.Time = t
        local base = Instance.new("Pose")
        base.Name = root.Name
        key:AddPose(base)
        local child = Instance.new("Pose")
        child.Name = tip.Name
        child.CFrame = CFrame.new(x, 0, 0)
        base:AddSubPose(child)
        sequence:AddKeyframe(key)
        return key
    end
    frame(0, 0)
    local mark = Instance.new("KeyframeMarker")
    mark.Name = "Contact"
    mark.Value = "spark"
    frame(0.2, 1):AddMarker(mark)
    frame(0.55, 0)
    local clip = Instance.new("Animation")
    clip.AnimationId = game:GetService("AnimationClipProvider"):RegisterAnimationClip(sequence)
    clip.Parent = rig

    template.Lifetime = NumberRange.new(0.15)
    template.TimeScale = 0
    assert(impact(budget, socket, template, 3, 1) == nil)
    template.TimeScale = 1
    local cancel = assert(impact(budget, socket, template, 7, 1))
    local clone = assert(socket:FindFirstChildOfClass("ParticleEmitter"))
    assert(not clone.Enabled and clone.Rate == 0 and impact(budget, socket, template, 1, 1) == nil)
    cancel()
    cancel()
    assert(clone.Parent == nil and budget.usage() == 0)
    local markers = 0
    local emitted = false
    local function cue(value: string)
        markers += 1
        emitted = value == "spark" and impact(budget, socket, template, 5, 1) ~= nil
    end
    local action = play(animator, clip, "Contact", cue, 0.05, 4)
    local peak = 0
    local start = os.clock()
    repeat
        run.Heartbeat:Wait()
        peak = math.max(peak, motor.Transform.Position.Magnitude)
    until not action.active() or os.clock() - start > 3
    assert(not action.active() and markers == 1 and emitted and peak > 0.1, "clip, marker or pose")
    local nextAction = play(animator, clip, "Contact", cue, 0.05, 4)
    nextAction.cancel()
    nextAction.cancel()
    task.wait(0.6)
    assert(markers == 1 and not nextAction.active(), "late cue")
    assert(#animator:GetPlayingAnimationTracks() == 0, "fading track survived")
    assert(#socket:GetChildren() == 0 and budget.usage() == 0, "burst leaked")

    -- Force teardown during a reload. The replacement must retain its own cue.
    local old = play(animator, clip, "Contact", cue, 0.05, 4)
    old.destroy()
    task.wait(0.15)
    assert(#animator:GetPlayingAnimationTracks() == 0, "forced teardown left a playing track")
    template.Lifetime = NumberRange.new(3)
    local replacement = play(animator, clip, "Contact", function(value)
        markers += 1
        emitted = value == "spark" and impact(budget, socket, template, 5, 4) ~= nil
    end, 0.05, 4)
    old.cancel()
    local deadline = os.clock() + 2
    repeat
        run.Heartbeat:Wait()
    until budget.usage() == 1 or os.clock() > deadline
    assert(emitted and markers == 2 and budget.usage() == 1, "replacement cue")
    replacement.cancel()
    socket:Destroy()
    task.wait(0.2)
    assert(budget.usage() == 0 and #animator:GetPlayingAnimationTracks() == 0, "unequip leaked")
end
local ok, err = pcall(test)
rig:Destroy()
sequence:Destroy()
template:Destroy()
assert(ok, tostring(err))
return "ANIM01 clip, pose, cue and burst cleanup PASS. ANIM02 replacement and socket teardown PASS"
