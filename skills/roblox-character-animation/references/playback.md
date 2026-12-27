# Playback, blending and interruption

## Choose one driver

Place an Animator under the rig's Humanoid or a non-humanoid AnimationController. Load only after the rig is in Workspace. For replicated motion, create the Animator on the server and wait for that instance on clients. Under automatic authority, start a player's character motion on the owning client and NPC motion on the server. A private first-person viewmodel can have a local Animator. Avoid a second driver competing with an existing Animate script.

For locomotion, open the Animation Graph Editor when supported. Inspect the existing graph or stage an isolated graph using synchronized walk/run clips and a 1D blend on horizontal speed. Gate takeoff, flight and landing with grounded state and upward speed. Exit landing on completion or interrupt for a fresh jump. Check idle transitions at speeds just above and below rest. Use separate enter and exit thresholds if the graph chatters. Inspect weights and active nodes in Play.

Load the graph like an animation. Query `track:GetParameterDefaults()` once, verify names and types, then drive inputs with `track:SetParameter("Speed", horizontalSpeed)` using a matching parameter. A same-frame pulse can disappear when updates coalesce. Use persistent state for transitions. In Server Authority projects use the existing server and prediction scripts to set matching player inputs on each side. Keep NPC graph inputs on the server. Do not change the experience authority mode to fix a clip.

For existing clip controllers, cache long-lived tracks per Animator. Every `LoadAnimation` creates a new track. Use the owned handle or `GetTrackByAnimationId` where available. Priority evaluates per joint, from Action4 through Action3, Action2, Action, Movement, Idle and Core. Equal-priority weights blend proportionally. Higher priorities that consume a joint's entire weight suppress lower layers there. Author a reload on just the upper body so the running legs remain visible. Use short positive fades for starting and stopping, inspect the final pose under overlapping inputs, and release the old track only when its fade ends.

## Bind a one-shot marker

For an occasional action, require the two sibling modules via PlayCue. Supply an authorized Animation with a single named cue. The example's fade and hard cleanup deadline are in seconds. Choose a deadline longer than expected loading, playback and fade together. A load failure can throw synchronously or leave a clip silent. Handle both in the caller and report missed markers.

```luau
local play = require(script.Parent.PlayCue)
local function reload(animator: Animator, animation: Animation, showLatch: () -> (() -> ())?)
    local clear: (() -> ())? = nil
    local action = play(animator, animation, "Latch", function(value)
        if value == "closed" then
            clear = showLatch()
        end
    end, 0.08, 5)
    return function()
        action.cancel()
        local cleanup = clear
        clear = nil
        if cleanup then
            cleanup()
        end
    end
end
return reload
```

Give each equip its own returned cleanup function. Call it on Tool.Unequipped, interruption and before replacement. Disconnect that equip's listeners. A tool can move to the Backpack without its attachments being destroyed. Have `showLatch` start a self-expiring visual and return its early cancellation function or nil. Keep the callback short and non-yielding. Guard delayed follow-ups with the current action identity. Trigger gameplay from server-validated action state even if the marker never arrives.

PlayCue's `cancel()` rejects later markers immediately and requests fade-out. `active()` reports whether the action still accepts playback, without proving a frame rendered. `Ended` normally releases the track after fade. `destroy()` forces disposal on teardown. For repeating footsteps, bind each foot's marker once to the persistent track and disconnect both on replacement.

## Procedural motion and coordinated props

- **IK** — parent IKControl to Humanoid or AnimationController. Start disabled, set Type, ChainRoot, EndEffector and a separate Target. For a hand grip use upper arm → hand, a grip Attachment and a pole to guide the elbow. Check reach at both extremes and behind the shoulder. Fade Weight down before changing targets and set Enabled to false when done. Weight zero can leave smoothing or pole influence. Release on target removal.
- **Aim and recoil** — prefer IK for a persistent target. For a kinematic joint freshly posed by Animator, compose a bounded local offset with Transform in client PreSimulation after animation evaluation. Skip throttled frames. Use an explicit base for an unanimated joint to avoid accumulating offsets each tick. Disconnect and remove the owned offset on exit. Inspect angular limits and test a low frame rate. Send validated aim intent through the existing gameplay path.
- **First-person weapon** — keep camera-space arms in a local noncolliding model. Pivot it from the current camera after the camera update. Give the world rig its own third-person motion. Test camera replacement, respawn, aim cancellation and clipping near walls. Never resolve shots from the local muzzle pose.
- **Vehicle** — layer steering hands toward two wheel sockets. Derive a cosmetic wheel's roll from signed distance divided by wheel radius in studs. Keep physical steering and suspension under their simulation owner. Reset the distance baseline after teleport, and release grips, seat callbacks and view offsets on exit.
