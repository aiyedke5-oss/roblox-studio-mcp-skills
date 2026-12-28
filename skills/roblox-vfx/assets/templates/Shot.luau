-- Client only. One lease per shared module. Only acquire through the game's camera owner.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local active
return function()
    assert(RunService:IsClient(), "Shots belong on the client")
    local cam = workspace.CurrentCamera
    if active or not cam then
        return nil
    end
    local old = { cam.CameraType, cam.CFrame, cam.Focus, cam.FieldOfView, Lighting.ClockTime }
    local lease = {}
    local changed, mode
    local lastClock
    local function release()
        if active ~= lease then
            return
        end
        active = nil
        if changed then
            changed:Disconnect()
        end
        if mode then
            mode:Disconnect()
        end
        if lastClock and Lighting.ClockTime == lastClock then
            Lighting.ClockTime = old[5]
        end
        if workspace.CurrentCamera == cam and cam.CameraType == Enum.CameraType.Scriptable then
            cam.CFrame = old[2]
            cam.Focus = old[3]
            cam.FieldOfView = old[4]
            cam.CameraType = old[1]
        end
    end
    local function owns()
        return active == lease
            and workspace.CurrentCamera == cam
            and cam.CameraType == Enum.CameraType.Scriptable
    end
    local function check()
        if not owns() then
            release()
        end
    end
    function lease.draw(pose, focus, fov, hour)
        if not owns() then
            release()
            return false
        end
        cam.CFrame = pose
        cam.Focus = focus
        cam.FieldOfView = fov
        if hour ~= nil and (lastClock == nil or Lighting.ClockTime == lastClock) then
            Lighting.ClockTime = hour
            lastClock = Lighting.ClockTime
        end
        return true
    end
    lease.release = release
    active = lease
    cam.CameraType = Enum.CameraType.Scriptable
    changed = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(check)
    mode = cam:GetPropertyChangedSignal("CameraType"):Connect(check)
    return lease
end
