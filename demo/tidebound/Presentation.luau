local T = script.Parent
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local Pose = require(T.ActionPose)
local Wake = require(T.Wake)
local Sweep = require(T.Sweep)
local Mesh = require(T.MeshPreview)
local Warden = require(T.Warden)
local Stats = require(T.FrameStats)
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
return function(screen, ui)
    local input = game:GetService("UserInputService")
    local budget = require(T.BurstBudget)
    local function small()
        return input.TouchEnabled or screen.AbsoluteSize.X < 750
    end
    local compact = small()
    local wake = Wake.new(workspace, budget, compact)
    local sample = Stats.new(600, 1000 / 60)
    local proxy, update, cleanup = nil, nil, nil
    local bound, ornaments = {}, {}
    local closed = false
    -- Canopies deliberately use CanQuery=false. Test against a sphere enclosing each leaf cluster.
    -- Only write on changes. Stream-out and teardown both restore the previous local transparency.
    local collection = game:GetService("CollectionService")
    local leaves = {}
    local function add(p)
        if p:IsA("BasePart") and not leaves[p] then
            leaves[p] =
                { old = p.LocalTransparencyModifier, radius = p.Size.Magnitude * 0.5 + 0.85, faded = false }
        end
    end
    local function remove(p)
        local leaf = leaves[p]
        if leaf and leaf.faded then
            p.LocalTransparencyModifier = leaf.old
        end
        leaves[p] = nil
    end
    local added = collection:GetInstanceAddedSignal("TideFoliage"):Connect(add)
    local removed = collection:GetInstanceRemovedSignal("TideFoliage"):Connect(remove)
    for _, p in collection:GetTagged("TideFoliage") do
        add(p)
    end
    local function visibility()
        local camera = workspace.CurrentCamera
        local char = Players.LocalPlayer.Character
        local head = char and char:FindFirstChild("Head")
        if not camera or not head then
            return
        end
        local eye = camera.CFrame.Position
        local dir = head.Position - eye
        local length2 = math.max(0.001, dir:Dot(dir))
        for p, leaf in leaves do
            local diff = p.Position - eye
            local d = diff - dir * math.clamp(diff:Dot(dir) / length2, 0, 1)
            local hidden = d:Dot(d) < leaf.radius * leaf.radius
            if hidden ~= leaf.faded then
                p.LocalTransparencyModifier = if hidden then 1 else leaf.old
                leaf.faded = hidden
            end
        end
    end
    local falls = {}
    local function bindFalls()
        local world = workspace:FindFirstChild("Tidebound")
        local water = world and world:FindFirstChild("Falls")
        if water and #falls == 0 then
            for _, p in water:GetChildren() do
                if p.Name == "Rivulet" then
                    table.insert(falls, { p = p, at = p.Position })
                end
            end
        end
    end
    local function detach(id)
        if bound[id] then
            bound[id].pose.destroy()
            bound[id] = nil
        end
    end
    local leaving = Players.PlayerRemoving:Connect(function(p)
        detach(p.UserId)
    end)
    local function cue(id, kind, cf, stamp, extra)
        local player = if id ~= 0 then Players:GetPlayerByUserId(id) else nil
        local char = player and player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and kind ~= "Light" then
            if not bound[id] or bound[id].char ~= char then
                detach(id)
                bound[id] = { char = char, pose = Pose.bind(char) }
            end
            bound[id].pose.play(kind, stamp, extra)
            if player == Players.LocalPlayer then
                ui.cue(kind, ({ Slash = 0.47, Dash = 2.1, Guard = 1.55, Wave = 2.8 })[kind] or 0)
            end
        end
        wake.emit(id, kind, cf, stamp, extra, root)
    end
    -- One procedural mesh, shared by the four upward-curving gate horns.
    task.spawn(function()
        local coast = workspace:WaitForChild("Tidebound", 12)
        if closed or not coast or coast:GetAttribute("Blockout") then
            return
        end
        local ok, p = pcall(
            Mesh.fromPlan,
            Sweep.build({
                { point = V(0, 0, 0), radius = 0.82 },
                { point = V(0.4, 1.55, 0), radius = 0.65 },
                { point = V(1.45, 2.63, 0), radius = 0.46 },
                { point = V(1.9, 3.7, 0.18), radius = 0.28 },
                { point = V(1.76, 4.92, 0.36), radius = 0.045 },
            }, 10)
        )
        if closed then
            if ok then
                p.destroy()
            end
            return
        end
        screen:SetAttribute("Horns", ok)
        if not ok then
            return
        end
        table.insert(ornaments, p.destroy)
        for _, x in { -39, 39 } do
            for _, s in { -1, 1 } do
                local part = p.part:Clone()
                part.Name = "TideHorn"
                part.CFrame = F(x, 14.12, 11 + 5.5 * s) * A(0, -s * math.pi / 2, 0)
                part.Color = Color3.fromHex("FFA825")
                part.Material = Enum.Material.Metal
                part.Parent = workspace
                table.insert(ornaments, function()
                    part:Destroy()
                end)
            end
        end
    end)
    -- Retain the entry heading so crossing the ray never reverses movement input.
    local held, heading, blend
    local function releaseCamera()
        if held and held.CameraType == Enum.CameraType.Scriptable then
            held.CameraType = Enum.CameraType.Custom
        end
        held = nil
    end
    local function arena(dt)
        local cam = workspace.CurrentCamera
        local player = Players.LocalPlayer
        local char = player.Character
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if held ~= cam then
            releaseCamera()
        end
        if
            not (cam and proxy and proxy.Parent and ui.inArena() and h and h.Health > 0 and root)
            or game:GetService("VRService").VREnabled
        then
            releaseCamera()
            return
        end
        if not held then
            if cam.CameraType ~= Enum.CameraType.Custom or cam.CameraSubject ~= h then
                return
            end
            local back = -cam.CFrame.LookVector * V(1, 0, 1)
            heading = if back.Magnitude > 0.05 then back.Unit else V(0, 0, 1)
            held = cam
            blend = 0
            cam.CameraType = Enum.CameraType.Scriptable
        elseif cam.CameraType ~= Enum.CameraType.Scriptable then
            releaseCamera()
            return
        end
        local delta = (proxy.Position - root.Position) * V(1, 0, 1)
        local focus = root.Position + delta * math.min(0.43, 6 / math.max(1, delta.Magnitude))
        local portrait = cam.ViewportSize.X < cam.ViewportSize.Y
        local reach = (if portrait then 29 else 18) + math.clamp(delta.Magnitude - 13, 0, 10) * 0.65
        local goal = CFrame.lookAt(focus + (heading + V(0, 0.94, 0)) * reach * 0.74, focus)
        blend = math.min(blend + dt * 2.4, 1)
        local rate = if Gui.ReducedMotionEnabled then 1 else 1 - math.exp(-dt * (4 + blend * 16))
        cam.CFrame = cam.CFrame:Lerp(goal, rate)
        cam.Focus = F(focus)
    end
    local timer, tickTime, leafTime = 0, 0, 0
    local drawing = Run.RenderStepped:Connect(function(dt)
        sample.push(dt * 1000)
        tickTime += dt
        timer += dt
        local time = workspace:GetServerTimeNow()
        arena(dt)
        wake.step(time, Gui.ReducedMotionEnabled)
        leafTime += dt
        if leafTime >= 0.045 then
            leafTime = 0
            visibility()
            if not Gui.ReducedMotionEnabled then
                for i = #falls, 1, -1 do
                    local v = falls[i]
                    if not v.p.Parent then
                        table.remove(falls, i)
                    elseif (workspace.CurrentCamera.CFrame.Position - v.at).Magnitude < 110 then
                        v.p.Position = V(v.at.X, 21 - ((time * 19 + i * 7) % 21), v.at.Z)
                    end
                end
            end
        end
        if update and proxy.Parent and tickTime >= (if compact then 1 / 30 else 1 / 90) then
            tickTime = 0
            if (workspace.CurrentCamera.CFrame.Position - proxy.Position).Magnitude < 185 then
                update(time % 10000)
            end
        end
        if timer > 0.09 then
            timer = 0
            -- Only change tiers between cues. Keep the warning ring through a resize.
            if compact ~= small() and wake.stats().active == 0 then
                compact = small()
                wake.destroy()
                wake = Wake.new(workspace, budget, compact)
            end
            bindFalls()
            if not proxy or not proxy.Parent then
                if cleanup then
                    cleanup()
                    cleanup = nil
                    update = nil
                end
                proxy = workspace:FindFirstChild("Regent")
                if proxy then
                    update, cleanup = Warden(proxy)
                end
            end
            local c = Players.LocalPlayer.Character
            ui.step(
                c and c:FindFirstChild("HumanoidRootPart"),
                c and c:FindFirstChildOfClass("Humanoid"),
                proxy
            )
        end
    end)
    local monitor = Instance.new("BindableFunction")
    monitor.Name = "Metrics"
    monitor.OnInvoke = function(reset)
        local r = { frames = sample.report(), effects = wake.stats(), compact = compact }
        if reset == true then
            sample.reset()
        end
        return r
    end
    monitor.Parent = screen
    local function destroy()
        closed = true
        drawing:Disconnect()
        releaseCamera()
        added:Disconnect()
        removed:Disconnect()
        for p in leaves do
            remove(p)
        end
        leaving:Disconnect()
        for id in bound do
            detach(id)
        end
        for i = #ornaments, 1, -1 do
            ornaments[i]()
        end
        if cleanup then
            cleanup()
        end
        wake.destroy()
        monitor:Destroy()
    end
    return cue, destroy
end
