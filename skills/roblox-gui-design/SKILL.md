---
name: roblox-gui-design
description: Design, build and refine editable Roblox Studio GUIs across genres. Use for HUDs, menus, Figma handoffs, custom icons, interactive components, Rebirth, rewards, animated state changes and visual QA in Play.
---

# Roblox GUI design and implementation

## Establish the brief

Identify the player's decision, when it happens, what must remain visible and how success or failure is communicated. Use the user's instructions, references, game, audience and existing conventions to choose visual rules. Preserve unaffected behavior on scoped changes. A feature name alone implies no particular style.

With Studio MCP, verify the place and mode with `list_roblox_studios` and `get_studio_state`. Inspect the target hierarchy, scripts, assets, adjacent screens, data owners and active input paths. Capture the starting state. Distinguish the editable source from runtime clones. Keep unrelated work intact.

## Make the smallest complete interaction

1. Decide what reads first, which elements repeat, how content reflows and which states change. Follow [production patterns](references/production.md) for reference analysis, Figma transfer, binding and Luau examples. Resolve [open questions](references/preferences.md) only when necessary.
2. Work directly in native Studio UI when that is the shortest route. Use [artwork guidance](references/assets.md) for bespoke illustration, image generation and import. Use the [classic palette and geometry](references/classic.md) only when that direction fits. Other treatments are equally valid.
3. Build a representative interaction through to its result before multiplying cards or pages. Keep controls, labels, values and feedback live. Bind once to the project's accepted state. Isolate any preview data and disclose missing integration. Never invent production costs, grants or resets.
4. Match [motion](references/motion.md) to attention and urgency. Adapt only the [helpers](references/modules.md) needed. The [three Studio case studies](references/field-notes.md) explain experiments, corrections and transfer limits when troubleshooting similar issues.

## Finish in Play

Use the [render and interaction checks](references/quality.md). Compare real desktop and mobile client captures with the brief, test transitions and restore paths, fix weak visuals as well as bugs and repeat under matching conditions. Report evidence, remaining gaps and what changed. If Studio is unavailable distinguish a source proposal from a verified implementation. Consult [source notes](references/sources.md) for version-sensitive behavior.
