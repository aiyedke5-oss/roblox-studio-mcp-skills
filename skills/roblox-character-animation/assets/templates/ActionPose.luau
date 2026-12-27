-- Additive presentation layer. Bind once per locally observed rig. No authority or damage markers.
local Run = game:GetService("RunService")
local A = CFrame.Angles
local slots = {
    RightShoulder = "arm",
    ["Right Shoulder"] = "arm",
    RightElbow = "elbow",
    LeftShoulder = "off",
    ["Left Shoulder"] = "off",
    Waist = "waist",
    RootJoint = "waist",
    Neck = "neck",
    RightHip = "right",
    ["Right Hip"] = "right",
    LeftHip = "left",
    ["Left Hip"] = "left",
}
local function sample(kind, t, chain)
    local wind, release, length = 0.14, 0.18, 0.47
    if kind == "Wave" then
        wind, release, length = 0.32, 0.26, 1.3
    elseif kind == "Dash" then
        wind, release, length = 0.07, 0.24, 0.5
    elseif kind == "Guard" then
        wind, release, length = 0.1, 0.72, 0.99
    elseif kind == "Recoil" then
        wind, release, length = 0.09, 0.02, 0.32
    elseif kind == "Parry" then
        wind, release, length = 0.055, 0.09, 0.32
    else
        assert(kind == "Slash")
    end
    local u = math.clamp(t / wind, 0, 1)
    local v = math.clamp((t - wind) / release, 0, 1)
    local w = math.clamp((t - wind - release) / (length - wind - release), 0, 1)
    local envelope = math.sin(u * math.pi * 0.5) * (1 - w * w * (3 - 2 * w))
    local sweep = 1 - 2 * v * v * (3 - 2 * v)
    local hand = if chain == 2 then -1 else 1
    local pitch, yaw, roll, arm, side, off, bend =
        0.16, -0.75 * sweep * hand, 0.18, 1.23 + 0.37 * sweep, sweep * hand * 1.26, 0.51, 0.32
    if kind == "Guard" then
        pitch, yaw, roll, arm, side, off, bend = -0.28, 0.42, 0.05, 1.28, -1.06, 1.12, 1.07
    elseif kind == "Recoil" then
        pitch, yaw, roll, arm, side, off, bend = 0.63, 0.23, -0.29, -0.56, 0.6, -0.4, 0.34
    elseif kind == "Parry" then
        pitch, yaw, roll, arm, side, off, bend = 0.18, -0.6, 0.24, 1.6, 0.95, 1.23, 0.62
    elseif kind == "Dash" then
        pitch, yaw, roll, arm, side, off, bend = -0.81, -0.37, 0.31, -0.82, 0.69, 1.51, 0.25
    elseif kind == "Wave" or chain == 3 then
        pitch, yaw, roll, arm, side, off, bend =
            0.51 * sweep, 0.27 * sweep, -0.08, 1.73 + 0.99 * sweep, -0.29, 1.3 + 0.71 * sweep, 0.7 - 0.6 * v
    end
    return {
        arm = A(arm, side * 0.61, side),
        off = A(off, -0.2, -0.52),
        waist = A(pitch, yaw, roll),
        neck = A(-pitch * 0.71, -yaw * 0.7, -roll * 0.54),
        elbow = A(bend, 0, 0),
        left = A(-pitch - 0.22, 0.12, -0.16),
        right = A(-pitch + 0.15, -0.12, 0.12),
    },
        envelope,
        t >= length
end
local function bind(rig, customSlots)
    local joints, links, prior = {}, {}, {}
    local current = nil
    local disposed = false
    local function add(j)
        if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then
            joints[j] = (customSlots and customSlots[j.Name]) or slots[j.Name]
        end
    end
    for _, j in rig:GetDescendants() do
        add(j)
    end
    local function remove()
        for j, p in prior do
            if j.Parent and j.Transform == p.result then
                j.Transform = p.base
            end
        end
        table.clear(prior)
    end
    local function stop()
        current = nil
        remove()
        for _, p in rig:GetDescendants() do
            if p:IsA("Trail") and p:FindFirstAncestor("Glaive") then
                p.Enabled = false
            end
        end
    end
    local function destroy()
        if disposed then
            return
        end
        disposed = true
        stop()
        for _, link in links do
            link:Disconnect()
        end
        table.clear(joints)
    end
    local function apply()
        local ticket = current
        if not ticket then
            return
        end
        local t = workspace:GetServerTimeNow() - ticket.start
        local pose, weight, ended = sample(ticket.kind, t, ticket.chain)
        if ended or not rig.Parent then
            stop()
            return
        end
        for j, slot in joints do
            if j.Parent and pose[slot] then
                local base = j.Transform
                local delta = CFrame.identity:Lerp(pose[slot], weight)
                if j:IsA("Motor6D") and (j.Name:find(" ") or j.Name == "RootJoint") then
                    local axis = j.C0.Rotation
                    delta = axis:Inverse() * delta * axis
                end
                j.Transform = base * delta
                prior[j] = { base = base, result = j.Transform }
            end
        end
        for _, trail in ticket.trails do
            if trail.Parent then
                trail.Enabled = t > 0.085 and t < 0.38
            end
        end
    end
    local latest = -math.huge
    local function play(kind, start, chain)
        if disposed or not (start >= latest) then
            return false
        end
        latest = start
        stop()
        if kind == "Cancel" then
            return true
        end
        local _, _, over = sample(kind, workspace:GetServerTimeNow() - start, chain)
        if over then
            return false
        end
        local trails = {}
        if kind == "Slash" or kind == "Dash" then
            for _, v in rig:GetDescendants() do
                if v:IsA("Trail") and v:FindFirstAncestor("Glaive") then
                    table.insert(trails, v)
                end
            end
        end
        current = { kind = kind, start = start, chain = chain, trails = trails }
        return true
    end
    links = {
        rig.DescendantAdded:Connect(add),
        rig.DescendantRemoving:Connect(function(j)
            joints[j] = nil
            prior[j] = nil
        end),
        Run.PreAnimation:Connect(remove),
        Run.PreSimulation:Connect(apply),
        rig.Destroying:Connect(destroy),
    }
    return { play = play, stop = stop, destroy = destroy }
end
return table.freeze({ bind = bind, sample = sample })
