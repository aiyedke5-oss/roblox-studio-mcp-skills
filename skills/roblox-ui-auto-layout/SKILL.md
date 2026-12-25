---
name: roblox-ui-auto-layout
description: Build or repair responsive Roblox ScreenGui layouts, scrolling inventories, HUDs and menus with native constraints, safe areas and multi-input navigation.
---

# Roblox UI auto layout

Author editable screens in StarterGui in Edit. Bind PlayerGui clones on the client. For clone lifetime, service choice or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

1. Identify the screen's core action and state. Compare the authored StarterGui tree with the live PlayerGui clone if available. Inspect existing palette, typography, components, insets, DisplayOrder, ZIndex, scrolling and layout owners before editing.
2. Use [layout decisions](references/layout.md) to assign one owner per axis. Pick list, grid or free placement from content. Preserve the requested style. Keep text legible on narrow screens and supply a scroll path for overflow.
3. For a responsive inventory use [FitGrid](assets/templates/FitGrid.luau) in a client ModuleScript. Bind once per screen lifetime. Connect state to server-confirmed inventory. Do not grant purchases in UI handlers.
4. In Studio target the intended file via `list_roblox_studios` and `get_studio_state`. Author in Edit, check the visible Client using `screen_capture` when available and measure resolved rectangles after layout. Offline, report predicted breakpoints separately from observed results.
5. Test phone, tablet, desktop, rotation, long translations, focus and remount. Report viewport, input, clipping, overlaps and actual action result. Do not treat a layout pass as proof of working touch or controller input. For API details see [sources](references/sources.md).

**Example** — When the last inventory row is hidden, check content height, padding, scrollbar gutter and canvas extent before reducing type size.
