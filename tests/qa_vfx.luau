-- Play Client. Supply a folder of the six sibling VFX templates in a disposable session.
-- Pass holdSeconds > 0 to inspect the peak of both studies before cleanup.
return function(folder, holdSeconds)
    local Track = require(folder.CueTrack)
    local acquire = require(folder.Shot)
    local Budget = require(folder.BurstBudget)
    local impact = require(folder.Impact)
    local cam = workspace.CurrentCamera
    local lighting = game:GetService("Lighting")
    local clock, mode, angle, pose, focus =
        lighting.ClockTime, cam.CameraType, cam.FieldOfView, cam.CFrame, cam.Focus
    local stage = Instance.new("Folder")
    stage.Name = "VFX_Review"
    stage.Parent = workspace
    local shot
    local renderers = {}
    local function exercise()
        local cf = cam.CFrame * CFrame.new(0, 0, -12)
        for _, module in { folder.Wake, folder.Brush } do
            for _, compact in { false, true } do
                local fx = require(module).new(stage, Budget, compact, {})
                table.insert(renderers, fx)
                for cycle = 1, 20 do
                    for owner = 1, 14 do
                        fx.emit(owner, "Slash", cf, 0, 1)
                    end
                    fx.step(0.08, compact)
                    assert(fx.stats().used > 0 and fx.stats().used <= fx.stats().cap)
                    fx.emit(1, "Cancel", cf, 0.11, 1)
                    fx.step(5, compact)
                    assert(fx.stats().used == 0 and fx.stats().active == 0)
                end
                fx.destroy()
                table.remove(renderers)
            end
        end
        local function block(size, color, material)
            local p = Instance.new("Part")
            p.Anchored = true
            p.CanTouch = false
            p.CanCollide = false
            p.CanQuery = false
            p.CastShadow = false
            p.Size = size
            p.Color = color
            p.Material = material or Enum.Material.SmoothPlastic
            p.Parent = stage
            return p
        end
        local dark = Color3.fromRGB(14, 26, 41)
        local mint = Color3.fromRGB(76, 240, 197)
        local warm = Color3.fromRGB(245, 181, 65)
        local origin = CFrame.new(0, 2500, 0)
        local back = block(Vector3.new(54, 32, 0.3), dark)
        back.CFrame = origin * CFrame.new(0, 0, -2)
        local socket = Instance.new("Attachment", back)
        local spark = Instance.new("ParticleEmitter")
        spark.Enabled = false
        spark.Lifetime = NumberRange.new(0.06)
        local budget = Budget(1, 4)
        local stop = assert(impact(budget, socket, spark, 8, 0.2))
        assert(not impact(budget, socket, spark, 2, 0.2))
        stop()
        stop()
        assert(budget.usage() == 0)
        assert(impact(budget, socket, spark, 1, 0.2))
        task.wait(0.2)
        assert(budget.usage() == 0)
        spark:Destroy()
        -- Optical inspection gate. The bar counts from bottom to top and latches a status light.
        local bars = {}
        for i = 1, 11 do
            local p = block(Vector3.new(0.13 + (i % 3) * 0.12, 2.65, 0.19), Color3.fromRGB(66, 98, 114))
            p.CFrame = origin * CFrame.new(-6 + i * 0.42, 0, 0)
            bars[i] = p
        end
        local sweep = block(Vector3.new(5, 0.09, 0.2), mint, Enum.Material.Neon)
        local signal = block(Vector3.new(0.42, 0.42, 0.42), warm, Enum.Material.Neon)
        signal.Shape = Enum.PartType.Ball
        signal.CFrame = origin * CFrame.new(-6, 1.86, 0)
        -- Botanical study. A brief gust separates pollen from a bent stem.
        local motes = {}
        for i = 1, 30 do
            local w = 0.033 + 0.088 * (i % 7) / 7
            local p = block(Vector3.new(w, w, w), Color3.fromRGB(219, 159, 68), Enum.Material.Neon)
            p.Shape = Enum.PartType.Ball
            motes[i] = p
        end
        for i = 1, 7 do
            local p = block(Vector3.new(0.07, 0.55, 0.07), Color3.fromRGB(89, 158, 91))
            p.CFrame = origin
                * CFrame.new(1 + 0.019 * i * i, -2.7 + i * 0.43, 0)
                * CFrame.Angles(0, 0, -i * 0.08)
        end
        shot = assert(acquire())
        assert(not acquire())
        local bud = origin * CFrame.new(2.02, 0.48, 0)
        for i = 1, 9 do
            local leaf = block(Vector3.new(0.09, 0.44, 0.075), Color3.fromRGB(224, 172, 99))
            leaf.CFrame = bud * CFrame.Angles(0, 0, i * math.pi * 2 / 9) * CFrame.new(0, 0.27, 0)
        end
        for _, side in { -1, 1 } do
            local blade = block(Vector3.new(0.18, 0.94, 0.14), Color3.fromRGB(79, 144, 101))
            blade.CFrame = origin
                * CFrame.new(1.22 + 0.34 * side, -1.28 + 0.2 * side, 0)
                * CFrame.Angles(0, 0, -side * 0.85)
        end
        local count = 0
        local track = Track.new(0, 2, { { at = 0.55, key = "latch" } }, function(key)
            assert(key == "latch")
            count += 1
            signal.Color = mint
        end, function(t, u)
            local axis = -1.31 + 2.62 * Track.phase(t, 0, 1.8)
            sweep.CFrame = origin * CFrame.new(-3.55, axis, 0.2)
            for i, p in bars do
                p.Color = if i <= u * 11 then Color3.fromRGB(75, 149, 149) else Color3.fromRGB(66, 98, 114)
            end
            for i, p in motes do
                local v = Track.phase(t, i * 0.013, 1.5 + i * 0.016)
                p.CFrame = origin
                    * CFrame.new(
                        2.02 + v * (5 + math.sin(i * 7)),
                        0.48 + v * (1.15 + 1.6 * math.sin(i * 1.13 + t)),
                        v * math.cos(i)
                    )
                p.Transparency = Track.phase(t, 1.22, 2)
            end
            assert(shot.draw(origin * CFrame.new(0, 0, 12), origin, 44 + u * 4, 15))
        end, shot.release)
        if holdSeconds and holdSeconds > 0 then
            local start = os.clock()
            while os.clock() - start < 0.94 do
                track.step(os.clock() - start)
                game:GetService("RunService").PreRender:Wait()
            end
        end
        for _, t in { 0, 0.2, 0.57, 0.57, 0.94 } do
            track.step(t)
        end
        assert(count == 1 and math.abs(cam.FieldOfView - 45.88) < 0.01)
        if holdSeconds and holdSeconds > 0 then
            task.wait(holdSeconds)
            local start = os.clock()
            while os.clock() - start < 0.99 do
                track.step(0.94 + os.clock() - start)
                game:GetService("RunService").PreRender:Wait()
            end
        end
        track.cancel()
        track.cancel()
        assert(not track.step(1))
        shot = assert(acquire())
        local fault = Track.new(0, 1, {}, function() end, function()
            shot.draw(origin, origin, 55, 4)
            error("intentional")
        end, shot.release)
        assert(not pcall(fault.step, 0))
        assert(
            math.abs(clock - lighting.ClockTime) < 0.001
                and cam.CameraType == mode
                and cam.FieldOfView == angle
        )
        assert(cam.CFrame:FuzzyEq(pose, 0.001) and cam.Focus:FuzzyEq(focus, 0.001))
    end
    local ok, msg = pcall(exercise)
    if shot then
        shot.release()
    end
    for _, renderer in renderers do
        renderer.destroy()
    end
    stage:Destroy()
    assert(ok, tostring(msg))
    return "PASS: 80 cycles, impact cancel/expiry, two studies, camera restore and fault"
end
