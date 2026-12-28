-- A local Blender pose player. All times are absolute centiseconds in the source.
local run = game:GetService("RunService")
local I = CFrame.identity
local clips, slots
local function load(data)
    local decoded = game:GetService("HttpService"):JSONDecode(data)
    slots = decoded.slots
    clips = decoded.clips
    for _, clip in clips do
        local dataBuffer = game:GetService("EncodingService"):Base64Decode(buffer.fromstring(clip.blob))
        local cursor = 0
        local function value()
            cursor += 2
            return buffer.readi16(dataBuffer, cursor - 2) / 30000
        end
        clip.keys = {}
        for i in clip.frames do
            local row = {}
            local pos = CFrame.new(value(), value(), value())
            for _, name in slots do
                row[name] = CFrame.new(0, 0, 0, value(), value(), value(), value())
            end
            row.Root = pos * row.Root
            clip.keys[i] = row
        end
        assert(cursor == buffer.len(dataBuffer))
    end
end
local function interp(out, pose, a)
    for n, v in pose do
        out[n] = out[n]:Lerp(v, a)
    end
    return out
end
local function sample(name, t)
    local c = clips[name]
    local i = math.clamp(math.floor(t / 2) + 1, 1, #c.frames - 1)
    while i + 1 < #c.frames and t > c.frames[i + 1] do
        i += 1
    end
    return interp(
        table.clone(c.keys[i]),
        c.keys[i + 1],
        math.clamp((t - c.frames[i]) / (c.frames[i + 1] - c.frames[i]), 0, 1)
    )
end
local r6 = {
    RootJoint = "Root",
    ["Right Shoulder"] = "RightShoulder",
    ["Left Shoulder"] = "LeftShoulder",
    ["Right Hip"] = "RightHip",
    ["Left Hip"] = "LeftHip",
}
local function remap(pose, classic)
    if not classic then
        return
    end
    local upper = I:Lerp(pose.Waist, 0.68)
    pose.Root *= upper
    for _, side in { "Left", "Right" } do
        local a = side .. "Shoulder"
        pose[a] = upper:Inverse() * pose.Waist * pose[a] * I:Lerp(pose[side .. "Elbow"], 0.36)
        pose[side .. "Hip"] = upper:Inverse() * pose[side .. "Hip"] * I:Lerp(pose[side .. "Knee"], 0.38)
    end
end
local function collect(rig, map)
    local list = {}
    for _, j in rig:GetDescendants() do
        if j:IsA("AnimationConstraint") or j:IsA("Motor6D") then
            local key = (map and map[j.Name]) or r6[j.Name] or j.Name
            if table.find(slots, key) then
                local origin
                if j:IsA("Motor6D") then
                    origin = j.C0
                elseif j.Attachment0 then
                    origin = j.Attachment0.CFrame
                end
                if origin then
                    list[j] = { key = key, axis = origin.Rotation }
                end
            end
        end
    end
    return list
end
local function localFrame(info, pose)
    return info.axis:Inverse() * pose[info.key] * info.axis
end
-- Studio interchange, named poses and real keyframe markers for Animator preview.
local function sequence(rig, name, map)
    local seq = Instance.new("KeyframeSequence")
    seq.Name = name
    seq.Priority = Enum.AnimationPriority.Action
    local clip = clips[name]
    local list = collect(rig, map)
    local classic = rig:FindFirstChild("Torso") ~= nil
    for i, t in clip.frames do
        local frame = Instance.new("Keyframe")
        frame.Time = t / 100
        local poses = {}
        local function get(p)
            if not poses[p] then
                local obj = Instance.new("Pose")
                obj.Name = p.Name
                poses[p] = obj
            end
            return poses[p]
        end
        local row = table.clone(clip.keys[i])
        remap(row, classic)
        for j, info in list do
            local a, b
            if j:IsA("Motor6D") then
                a, b = j.Part0, j.Part1
            else
                a, b = j.Attachment0.Parent, j.Attachment1.Parent
            end
            local child = get(b)
            child.CFrame = localFrame(info, row)
            child.Parent = get(a)
        end
        for _, p in poses do
            if not p.Parent then
                p.Parent = frame
            end
        end
        for label, at in clip.events do
            if at == t then
                local mark = Instance.new("KeyframeMarker")
                mark.Name = label
                frame:AddMarker(mark)
            end
        end
        seq:AddKeyframe(frame)
    end
    return seq
end
local function bind(rig, map, marker)
    local joints = collect(rig, map)
    local classic = rig:FindFirstChild("Torso") ~= nil
    local dirty = false
    local function watch(x)
        if x:IsA("AnimationConstraint") or x:IsA("Motor6D") then
            dirty = true
        end
    end
    local added = rig.DescendantAdded:Connect(watch)
    local removed = rig.DescendantRemoving:Connect(watch)
    local prior = {}
    local function restore()
        for j, old in prior do
            if j.Parent and j.Transform == old.applied then
                j.Transform = old.base
            end
        end
        table.clear(prior)
    end
    local pre = run.PreAnimation:Connect(restore)
    local active, last, phase, speed, dir, weight = nil, -math.huge, 0, 0, Vector3.new(0, 0, -1), 0
    local function play(kind, stamp, combo)
        if stamp < last then
            return
        end
        last = stamp

        active = nil
        local name = if kind == "Slash" then "Slash" .. math.clamp(combo or 1, 1, 3) else kind
        if clips[name] then
            active = { name = name, stamp = stamp, prev = -1 }
        end
    end
    local step = run.PreSimulation:Connect(function(dt)
        restore()
        if dirty then
            joints = collect(rig, map)
            dirty = false
        end
        local root = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart
        local h = rig:FindFirstChildOfClass("Humanoid")
        if not root or not rig.Parent or (h and h.Health <= 0) then
            return
        end
        local animator = rig:FindFirstChildWhichIsA("Animator", true)
        if animator and animator.EvaluationThrottled then
            return
        end
        local now = workspace:GetServerTimeNow()
        local v = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity) * Vector3.new(1, 0, 1)
        local dtSafe = math.min(0.08, dt)
        local approach = 1 - math.exp(-dtSafe * 20)
        speed += (math.min(v.Magnitude, 30) - speed) * approach
        if v.Magnitude > 0.35 then
            dir = dir:Lerp(v.Unit, approach)
        end
        local ground = not h or (h.FloorMaterial ~= Enum.Material.Air and not h.Sit and not h.PlatformStand)
        weight += ((if ground or active then 1 else 0) - weight) * approach
        if weight < 0.002 and not active then
            return
        end
        local side = math.abs(dir.X) / (math.abs(dir.X) + math.abs(dir.Z) + 0.001)
        local fast = math.clamp((speed - 5) / 6, 0, 1)
        local walk = if dir.Z < 0 then 3.5 + fast * 3.7 else 5.6
        phase = (phase + dtSafe * math.min(v.Magnitude, 30) * 60 / (walk + (5.4 - walk) * side)) % 60
        local row = sample("Idle", (now % 2.4) * 100)
        local moving = math.clamp(speed / 4, 0, 1)
        if moving > 0.001 then
            local gait = if dir.Z > 0
                then sample("Back", phase)
                else interp(sample("Walk", phase), sample("Run", phase), fast)
            interp(gait, sample(if dir.X > 0 then "East" else "West", phase), side)
            interp(row, gait, moving)
        end
        if active then
            local t = (now - active.stamp) * 100
            local events = clips[active.name].events
            if t >= events.End then
                active = nil
            elseif t >= 0 then
                for label, at in events do
                    if active.prev < at and t >= at and marker then
                        marker(active.name, label, active.stamp + at * 0.01)
                    end
                end
                active.prev = t
                local mix = math.clamp(math.min(t / 4, (events.End - t) / 9), 0, 1)
                local combat = sample(active.name, t)
                for n, p in combat do
                    local legs = n == "Root" or n:find("Hip") or n:find("Knee") or n:find("Ankle")
                    row[n] = row[n]:Lerp(
                        p,
                        mix * (if legs and active.name ~= "Dash" then 1 - moving * 0.84 else 1)
                    )
                end
            end
        end
        remap(row, classic)
        for joint, info in joints do
            if joint.Parent then
                local base = joint.Transform
                joint.Transform = base:Lerp(localFrame(info, row), weight)
                prior[joint] = { base = base, applied = joint.Transform }
            end
        end
    end)
    return {
        play = play,
        destroy = function()
            step:Disconnect()
            pre:Disconnect()
            added:Disconnect()
            removed:Disconnect()
            restore()
        end,
    }
end
return function(data)
    load(data)
    return { bind = bind, sequence = sequence, clips = clips }
end
