# Choreography for character, camera and sound

Choose a clock and a binding for each moving subject. Keep time in seconds. Log a row when a subject changes parent space, releases, contacts or becomes safe again. For a reversible door use progress from its controller. For a shot use elapsed time. For an attack use approved action times and the rig's visible pose. A looping fan has a continuous angle, a speed envelope and an exit, with no impact phase.

## Block the movement

Example for an original grappling catch. Times are art decisions for one take. Adjust them to the real move.

| Seconds | Rig and anchor | Read and sound |
| --- | --- | --- |
| 0–0.18 | Shoulder turns away, hook stays in grip | Slack cable sinks. A latch ticks once. |
| 0.18–0.42 | Release at muzzle, tip flies to approved point | Straighten slack from hand to tip. Pitch rises with speed. |
| 0.42 | Fix end to contact in the surface frame | A tiny hard flash and tight crack share the first contact frame. |
| 0.42–0.68 | Pull torso, hold the tip | Cable bows past straight and settles. Loose grit falls later. |
| 0.68–1.20 | Recover grip or hand off to persistent tether | Fade grit, release air tail. Keep the attachment if tethered. |

- Animate the anticipation against the main direction. Speed up the release. Offset secondary motion according to mass. Give the quietest frame room before the sharpest beat. Review at speed and at half speed.
- Bind one Attachment to a resolved grip, joint or authored muzzle. Test RightHand, Right Arm and the project's custom rigs by name. Read WorldCFrame after the pose is applied. At release, capture origin and validated direction once. At a moving hit store the local offset on the target. Preserve a world fallback if it disappears.
- For a curved flight use `p0:Lerp(p1,u) + up * (4 * height * u * (1-u))`. Both endpoints remain exact. Orient along finite differences, retaining the last direction when the tangent vanishes. Use `1-math.exp(-k*dt)` to damp a visual follower. For rapid motion sample crossed distance stations as in [Kor](studies.md). Break paths at teleports.
- Author rest, coil, release, contact and recovery in Blender if needed. Bake constraints to the destination skeleton, check scale, root, bone axes and frame rate after import. Check authored events in the destination animation editor. Keep the Animator and blend priorities in the existing character controller. Use a separate preview rig for staged poses.

Connect `animationTrack:GetMarkerReachedSignal("Release")` before playback. Route marker and scheduled fallback through the same once-per-action gate. On speed changes follow animation time for hand-bound sparks. The approved gameplay hit remains authoritative. If streaming or a blend hides the hand, retain the telegraph at the known world position. Stop, interrupt, death, respawn and unequip must disconnect both marker and stop handlers. Ignore old generations, including delayed events after a tool swap. Inspect one frame before, at and after contact from the attacking side and the observer side.

## One clock, one cleanup path

Place the [CueTrack](../assets/templates/CueTrack.luau) and [Shot](../assets/templates/Shot.luau) modules beside this example in a shared client folder. Call from the game's camera owner for an approved, unobstructed local preview only. Supply a Vector3 center, a non-yielding function for the local burst and a release function for its owned resources. Check the returned cancellation function on interruption. In gameplay omit the shot entirely and keep just the track.

```luau
local RunService = game:GetService("RunService")
local Track = require(script.Parent.CueTrack)
local acquire = require(script.Parent.Shot)

return function(center, burst, dispose)
    local shot = acquire()
    if not shot then
        return nil
    end
    local connection
    local track
    local function finish()
        if connection then
            connection:Disconnect()
        end
        shot.release()
        dispose()
    end
    track = Track.new(os.clock(), 1.2, {
        { at = 0.42, key = "catch", grace = 0.09 },
    }, function(key, late)
        burst(key, late)
    end, function(t, u)
        local move = Track.phase(t, 0, 0.68)
        local settle = Track.phase(t, 0.68, 1.2)
        local angle = -0.36 + 0.66 * move
        local radius = 14 - 3 * move + 2 * settle
        local eye = center + Vector3.new(math.sin(angle) * radius, 3 + u, math.cos(angle) * radius)
        local pose = CFrame.lookAt(eye, center)
        if not shot.draw(pose, CFrame.new(center), 56 - 7 * move + 5 * settle) then
            track.cancel()
        end
    end, finish)
    connection = RunService.PreRender:Connect(function()
        track.step(os.clock())
    end)
    return track.cancel
end
```

Use ordered cues in [0, duration). A skipped frame catches up once per beat unless its grace has passed. Expired tracks dispose without replaying. Equal, backward and future-start samples do nothing. Callbacks must finish without yielding. A callback failure runs cleanup before surfacing the error. Always call cancel on owner teardown, even during an empty delay. For a replicated start use the same server time domain for start and step. Avoid mixing server timestamps with os.clock.

## Give the camera a reason to move

Keep player control for combat feedback. Offer a reduced-motion route without camera moves, rapid flashes or changes to global appearance. For a requested cinematic establish geography wide, cut close on the grip, pull back against the expansion and hold through the tail. Keep a scale witness at the edge. Check walls, hats, sight lines, aspect ratios and the horizon at peak angular speed. Use [Nova](nova.md) for timed tangents and staged reflections.

Apply small seeded noise to the clean pose each frame with a fast attack and squared decay. Never accumulate offsets on the previous result. Ease toward a safe return framing before releasing the lease. Coordinate input, camera subject, controls and any fade with the game's camera system. Only one shared Shot module arbitrates its clients. Separate copies and unrelated camera scripts cannot detect each other's ownership. It restores the captured transform, focus, FOV and camera type only while still controlling the same Scriptable camera. If another owner takes over, let that owner restore its own pose. Treat a false draw as cancellation.

Prefer temporary local color grading under the active camera with an owned fade and destruction. Shot optionally accepts a fourth argument in hours for an isolated preview. It restores ClockTime only while its last value remains current. Omit this in a running day cycle. Never broadcast a personal grade or change the server's Lighting for a private shot.

## Sound follows contact

Review the [actual sound paths](studies.md) separately from these production suggestions. Check ownership, experience access, permitted distribution, credits and volume before use. Generate original effects or use cleared clips. Keep music optional and authorized. Deliver a dry gameplay pass separately from any edited showcase soundtrack.

Trim leading silence. Place the first transient on the visible contact, then audition before and after by one frame. On a machine, crossfade motor load with speed, leave space before the catch, layer a short latch with a quieter body resonance, then damp the tail on release. Avoid stacking identical impacts at full gain. Cap voices by listener distance and importance. Check occlusion, minimum and maximum distance, near-field clipping, mono playback and silent play.

Use the project's positional path for world events, for example an AudioPlayer wired to an AudioEmitter on the socket with a compatible AudioListener and output route already present. Keep UI confirmations on the local mix. Warm asynchronously before playback. Drop a late crack, seek a long loop only when supported and let an unavailable asset fail silently. Stop loops, disconnect wires and release owned voices on cancellation. Recheck sync in the encoded take against the first and last contact.
