---
name: roblox-vfx
description: Design, build, debug and visually review Roblox VFX from a brief, original concept, image or video. Use for world and HUD feedback, environmental loops, weather, weapons, powers, vehicles, portals, telegraphs, particles, beams, trails, flipbooks, mesh effects, animated cues, local cinematics, sound sync, mobile tuning and cleanup. Includes optional Blender and VFX Studio workflows.
---

# Direct a readable effect

1. **Find the job.** Identify the viewer, subject, scale, camera, action or mood, timing constraint and failure cost. Inspect the game’s art, controllers and existing sockets. Pick a plausible direction when the brief allows it. Ask only for decisions that would change the work materially. Use [direction and reference analysis](references/direction.md), including the no-reference path.
2. **Choose the smallest convincing build.** Block the primary form in motion at actual gameplay distance. Add layers only for depth, contact, rhythm or meaning. See [assets and engine choices](references/authoring.md) and [effect recipes](references/recipes.md). Blender and VFX Studio are optional. If connected, identify the right place with `list_roblox_studios` and inspect `get_studio_state` before edits. Isolate experiments in a named preview. Protect existing content and use cleared assets.
3. **Make time and ownership explicit.** Decide between normal gameplay, a persistent environment and an opt-in shot. Follow [motion, camera and sound](references/choreography.md) and [lifecycle](references/lifecycle.md). Keep consequences on the server. Reuse the project’s controllers. Never take another viewer’s camera for a cosmetic cue.
4. **Prove the result.** Run the [visual review and performance loop](references/review.md) in Studio, inspect time samples, fix the weakest read and replay. If access is missing, build and test what is available and mark the missing visual pass. Deliver the usable assets, trigger, cancellation path, measured evidence and remaining limits.

## Set the visual bar

For a showcase, study [Nova from source](references/nova.md) before locking the composition. It includes a runnable reconstruction, original texture math, staging, depth, shot timing and fixes from real takes. Match the level of craft to the brief. Invent a signature shape and movement for this subject. Keep technical test scenes separate from the artwork. A passing script or a placeholder animation cannot satisfy a request for a finished effect.

## Pick a starting point

- One-shot emitters with shared reservations → [Impact](assets/templates/Impact.luau) and [BurstBudget](assets/templates/BurstBudget.luau).
- Atlas playback → [Brush](assets/templates/Brush.luau) and its [sheet contract](references/authoring.md).
- Pooled strokes → [Wake](assets/templates/Wake.luau) and [teardown example](references/wake.md).
- Independent timed events and continuous motion → [CueTrack](assets/templates/CueTrack.luau). Exclusive client shot → [Shot](assets/templates/Shot.luau).
- For specific production tradeoffs see [four examined builds](references/studies.md). Choose the current project's language independently. Check [engine sources](references/sources.md) against the current tools.
