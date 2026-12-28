---
name: roblox-vfx
description: Build and troubleshoot Roblox world-space VFX for combat cues, auras, explosions, ability telegraphs, beams, trails, particles, mesh rings, lights and local camera feedback. Use for mobile VFX tuning and effect cleanup.
---

# Stage a legible effect

## Timed 2D flipbooks

When VFX Studio is available and appropriate, use its texture browser in a blank local place. Select a disposable emitter, choose Textures → Flipbook, and use Replace. Record each selected texture ID, grid, frame order and actual sheet dimension. Verify the crop against a plain background and the shipped map. Respect asset permissions. Substitute approved sheets if access fails.

[Brush](assets/templates/Brush.luau) is a complete example. Call `local fx = Brush.new(workspace, BurstBudget, compact, clips)` with the required modules and an action dictionary whose events.Open values are centiseconds. Call `fx.emit(actorId, "Slash", cf, serverStamp, combo, root)` on an authorized cue, then `fx.step(workspace:GetServerTimeNow(), reducedMotion)` every rendered frame. Cancel by actor with kind Cancel. Call `fx.destroy()` on teardown.

The renderer uses one world attachment per camera-facing sprite. Compute the atlas cell directly from elapsed time so a late frame catches up. Test the 512-pixel and 1024-pixel sheets independently. Shape the swing with a short dark anticipation, a wider color band at Open and a tighter pale core 21 ms later. Let the spray outlive the sweep. Reverse the second attack and rotate the finisher. Inspect from behind the player as well as from the side. Test reduced motion, exhaustion and expiry. Keep a flat footprint for danger even when the sprite budget is exhausted. Set its elevation and radius from the arena contract before reuse.

1. Identify what the player must notice, when they can react, how long it matters and who should see it. Inspect art direction, units, attachments and existing effect ownership. Match the file with `list_roblox_studios` and verify `get_studio_state` before a live edit. Work on a named preview copy and keep original templates intact.
2. Sketch anticipation, contact and decay. Choose the simplest silhouette that communicates direction, range or result. Use [effect recipes](references/recipes.md) for placement, motion, texture and camera work. Preserve hazard readability at the lowest quality tier.
3. Resolve consequences on the server. Use an accepted event ID and a small allowlisted description to render locally on relevant clients. Avoid trusting a client marker, blindly relaying positions or spawning physical explosions for decoration.
4. Set budgets before multiplying effects. For a one-shot particle burst, pair [Impact](assets/templates/Impact.luau) with [BurstBudget](assets/templates/BurstBudget.luau). Follow [lifecycle and tests](references/lifecycle.md) for usage, reduced effects, cancellation and camera-safe teardown.
5. Inspect cold and warm Client captures at onset, peak and tail. Replay a crowded scene, cancel at each stage and check resource counts after expiry. Compare frame times on the same route. Report skipped devices, missing assets and anything inferred from code alone.

For a client-side combat cue drawn from reusable parts, follow the [Wake example](references/wake.md). It includes cancellation, distance limits, a compact tier and a teardown check. Use an existing effect owner if the project already provides one.

See [sources](references/sources.md) for engine semantics. Delegate rig playback to the animation controller and hit calculation to the combat system.
