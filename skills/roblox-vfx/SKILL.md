---
name: roblox-vfx
description: Build and troubleshoot Roblox world-space VFX for combat cues, auras, explosions, ability telegraphs, beams, trails, particles, mesh rings, lights and local camera feedback. Use for mobile VFX tuning and effect cleanup.
---

# Stage a legible effect

1. Identify what the player must notice, when they can react, how long it matters and who should see it. Inspect art direction, units, attachments and existing effect ownership. Match the file with `list_roblox_studios` and verify `get_studio_state` before a live edit. Work on a named preview copy and keep original templates intact.
2. Sketch anticipation, contact and decay. Choose the simplest silhouette that communicates direction, range or result. Use [effect recipes](references/recipes.md) for placement, motion, texture and camera work. Preserve hazard readability at the lowest quality tier.
3. Resolve consequences on the server. Use an accepted event ID and a small allowlisted description to render locally on relevant clients. Avoid trusting a client marker, blindly relaying positions or spawning physical explosions for decoration.
4. Set budgets before multiplying effects. For a one-shot particle burst, pair [Impact](assets/templates/Impact.luau) with [BurstBudget](assets/templates/BurstBudget.luau). Follow [lifecycle and tests](references/lifecycle.md) for usage, reduced effects, cancellation and camera-safe teardown.
5. Inspect cold and warm Client captures at onset, peak and tail. Replay a crowded scene, cancel at each stage and check resource counts after expiry. Compare frame times on the same route. Report skipped devices, missing assets and anything inferred from code alone.

For a client-side combat cue drawn from reusable parts, follow the [Wake example](references/wake.md). It includes cancellation, distance limits, a compact tier and a teardown check. Use an existing effect owner if the project already provides one.

See [sources](references/sources.md) for engine semantics. Delegate rig playback to the animation controller and hit calculation to the combat system.
