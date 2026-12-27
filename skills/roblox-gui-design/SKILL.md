---
name: roblox-gui-design
description: Build classic simulator and Rebirth interfaces, tactile buttons, reward flights, animated counters and interruptible Roblox GUI transitions. Use for surface styling, motion and input feedback in Studio.
---

# Roblox GUI implementation

## Design from the game

Check the request, supplied references, actual game mechanics and surrounding UI. Honor explicit choices first. Keep the existing look and behavior on scoped fixes. Preserve a clear project art direction. A placeholder or the screen the user wants replaced is weak evidence of intent.

For **every new classic simulator GUI**, read the [classic simulator guide](references/classic.md) and view the available local examples there **before** choosing a layout or asking questions. This includes shops, inventories, pets, rewards, upgrades, settings and HUDs. Use this starting point for a bare Rebirth request. A quiet strategy game, paper journal or sci-fi console needs its own silhouette, typography and motion. Pick visual rules from the game first.

In this style use square corners, heavy dark borders, bright beveled studded faces, chunky white lettering with a dark outline and large illustrated icons. For Rebirth, line up each current value, a bold white arrow and its result. Put the reset consequence above the labeled progress bar and the real actions below it. Use the appropriate composition for each other task.

Apply [preferences](references/preferences.md) only to unresolved choices. Never ask for colors, a long prompt or reference images. Decide the composition before opening implementation guides. Never invent stats, paid skips, prices or extra actions to fill space.

## Implement directly in Studio

Use `list_roblox_studios` and `get_studio_state` to verify the place and Edit mode. Snapshot the target and preserve existing handlers. Build the first complete view as editable native Roblox UI. Generate a full-screen mockup only if requested. Use [Image Generation](references/assets.md) for original artwork. Keep controls, text, counters and bars live. Protect unrelated work. Maintain release quality even without a backend. Isolate missing services, exercise realistic state changes and disclose integration gaps.

Use [surface and layout techniques](references/quality.md) as needed. For classic screens start with `Surface.withStyle({ classic = true })` or match its settings in native UI. Connect [Luau helpers](references/modules.md) to real inputs and data changes using the selected [motion intensity](references/motion.md).

## Verify in Play

Review actual screenshots against the chosen visual direction, including the classic guide's acceptance checks when applicable. Exercise interactions and refine the weakest areas using the [Play checks](references/quality.md). Report observed results and unavailable checks honestly.

Check [source notes](references/sources.md) before targeting another build. Without Studio report a source proposal.
