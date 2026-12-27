---
name: roblox-ui-auto-layout
description: Design and critique native Roblox screen composition, safe areas, responsive grids, scroll clipping, focus, accessibility and localization. Use for full-screen art direction, adaptive HUDs and layout repairs across devices.
---

# Design and verify native Roblox UI

## Pick the task

For a whole screen choose the layout here. For individual effects or classic simulator components consider roblox-gui-design if installed. Keep one controller for each input and tween target.

- **New screen or visual redesign** — use [art direction](references/visual-style/direction.md) before coding and [finish review](references/visual-style/review.md) on the result. Use the [style studies](references/visual-style/studies.md) for the relevant genre. For a reference-free task, derive the direction from the mechanic and skip visual examples.
- **Focused change** — keep the existing identity. Read only the relevant recipe for [composition and component choice](references/design.md), [layout and FitGrid](references/layout.md), [icons, texture and uploads](references/artwork.md), [interaction and motion](references/interaction.md) or [client modules](references/modules.md).
- **Large inventory** — if profiling shows a full grid is costly, use [WindowGrid](assets/templates/WindowGrid.luau) for [fixed-height recycled tiles](references/layout.md#virtual-inventory). Retain the exact press binding and reject stale activation on release.

## Work in this order

1. Identify the audience, decision, stakes and part of the world the player needs to see. Inspect existing assets, bindings and style ownership. For supplied screens, analyze each separately. Extract design relationships. Keep third-party inputs private unless cleared for redistribution.
2. For an original screen, compare two **structurally different** arrangements. Choose one by the player decision and narrowest usable size. Establish a signature silhouette, a focal object, a legible type hierarchy and a material system tied to this game. If the same layout would work unchanged after swapping names, revisit the composition. Use restrained details for quiet games.
3. Discover tools. With image generation available, make original studies and needed art, inspect the edges at display size and keep the editable UI separate. Reuse authorized art by ID. Obtain authority for uploads. Never publish or broaden access to unblock a preview.
4. In Studio call `list_roblox_studios`, verify the file and Edit via `get_studio_state`. Record paths, dependencies and a recovery point. If a mount name collides, verify ownership before updating. Never destroy by name alone. Author native named controls in a direct `StarterGui.ScreenGui`. Separate typography, icons, decorative layers and hit targets. Bind the `PlayerGui` clone once on the client. Match respawn and cleanup to its lifetime. For world UI, moving objects or duplicate mounts use [Explorer architecture](references/explorer-architecture.md).
5. Make every visible action work. Distinguish focus, hover, press, selected, pending, failure and success. Give the primary interaction a purposeful transition with a reduced-motion path. The server authorizes costs, rewards and ownership. Reconcile replies and reject stale state. Keep purely local previews free of economic effects.
6. Inspect actual Edit, first Play and settled Play frames, including a live resize, using [test procedures](references/testing.md). Fix the highest-impact defect and recapture the same state. Report aesthetic observations separately from measured behavior, any remaining trade-offs, unverified conditions and how to undo your changes. Without a render, describe the result as an unverified design.

Consult [sources](references/sources.md) for API checks. A concept image or successful compilation cannot establish rendered quality.
