---
name: roblox-ui-auto-layout
description: Design, build or repair native Roblox Studio menus, HUDs, shops, inventories and settings. Use for game-specific visual direction, original icons, tiled studs, responsive layout, input, animation and screenshot-based UI review.
---

# Native Roblox UI

1. Define the screen's purpose, primary action, target players and visible success or error. Inspect the current art direction, safe area, hierarchy, layouts, styles and data owner. For a single button, read only the matching recipe below.
2. Check available tools. In Studio select the intended file with `list_roblox_studios` and confirm Edit via `get_studio_state`. Record names, parents, properties and references before changes. For relocation, duplicates or a read-only audit use [Explorer architecture](references/explorer-architecture.md).
3. Author an editable `ScreenGui` directly in `StarterGui`. Separate text, art, buttons and list templates. Keep world displays attached to their target. Bind one client controller to the live `PlayerGui` copy, match its respawn policy and clean up on unmount. Preview a narrow patch, preserve designer edits and restore only your own changes on failure.
4. Choose the smallest useful recipe. Prefer a lively, readable game-specific composition and keep play space clear. Generate needed original art when available. Check rights and obtain upload authority before sending images. Preserve existing styles and sharing settings.
5. Wire each visible action. Disable unavailable actions, handle pending, empty, error and success states, and reconcile purchases with server replies. The server owns price, balances, permissions, limits and grants. Ignore stale responses and refresh after uncertain outcomes.
6. Use [visual checks](references/testing.md) in Edit and Play. Verify persistence after Stop, input, focus and motion, the action outcome and resizing. Report observed evidence, unresolved asset or device checks and a recovery path. Label offline predictions explicitly.

| Request | Read as needed |
| --- | --- |
| Restyle a lobby or design a themed HUD | [Art direction and native parts](references/design.md) |
| Produce icons or a stud surface | [Artwork and upload](references/artwork.md) |
| Fit the last inventory row or a translated button | [Bounds, flow and grids](references/layout.md) |
| Fix a stuck press, panel reversal or gamepad trap | [Motion, input and accessibility](references/interaction.md) |
| Install a reusable component | [Module contracts](references/modules.md) |
| Confirm current behavior | [Creator Hub sources](references/sources.md) |

**Example** — For a cramped surf shop, keep the wallet and exit reachable, switch the product row to a stack, pin texture behind the labels and test buying twice on the last affordable item.
