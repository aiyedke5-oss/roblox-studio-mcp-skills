# Art direction and editable parts

Start with an in-game frame. Identify one decision the player must make in a second. Sketch its silhouette, amount of visible world and position of the primary action. Reuse the game's typography and motifs. Without a brief, favor bright surfaces, rich colored ink and a distinct action color. Reserve a dark theme for an explicit request. Avoid generic neon consoles, heavy shadows and full-screen covers for small tasks.

| Game | Hierarchy and motif | Protect |
| --- | --- | --- |
| Simulator or tycoon | Warm cream card, turquoise stud header, chunky title, illustrated currency and one lime purchase action | Play area and upgrade cost |
| RPG | Illustrated portrait, restrained ornamental frame, ability silhouettes, slot grid, rarity name plus color | Item comparisons and equip state |
| Racing | High-contrast numerals, arc or short speed bar, lap and split time on the perimeter | Road and next apex |
| Team PvP | Health, team emblem and compact ability cooldowns with numbers, collapsible score | Aim and incoming cues |

For a full design, choose the layout using [art direction](visual-style/direction.md) and translate materials with [editable layers](visual-style/construction.md). Use the [eight studies](visual-style/studies.md) only when examples are appropriate.

## Construct a component

- Use a `ScreenGui` for screen space. Give it an intentional `DisplayOrder`. Use `Frame` for bounds, `TextLabel` for copy, `TextBox` for input, `TextButton` or `ImageButton` for actions, and `ImageLabel` for non-interactive art. Keep names and prices editable. Build one template per repeated card and bind by stable item key. Recycle offscreen cells for long lists.
- Choose `UIListLayout` for flow and `UIGridLayout` for repeated slots inside a `ScrollingFrame`. Reserve `UIPadding` on the container. Use a single `UIStroke` for edge contrast, a measured `UICorner` for related surfaces and optional `UIGradient` for material depth. Inspect small corners and disabled states after scaling.
- Use a bounded `CanvasGroup` when the whole composition must fade as one. It clips descendants and uses render memory. Preview one selected 3D item with a `ViewportFrame`, camera and clean mesh clone. Release it when hidden. Prefer a static icon in every cell.
- Mount `BillboardGui` above a world target, `SurfaceGui` on a face. For interactive displays, keep the player copy in PlayerGui with `Adornee` set to the world object. Handle streamed-out targets. Avoid world-space HUD copies for each player.

## Token ownership

Inventory existing styles first. In Style Editor inspect the linked sheet, derivations, selectors, priorities, local overrides and tokens before editing. Preserve `ReplicatedStorage.Design` and any `BaseStyleSheet`. Use a single `StyleLink` for the tree, `StyleRule` for matching descendants and token attributes on the token `StyleSheet`. Check a test component in isolation and verify inheritance. In the tested Studio build `StyleToken` was not a creatable class. Never create it by guessing.

For a self-contained alternative use [Theme](../assets/templates/Theme.luau) as a ModuleScript. Bind roles for primary, secondary, accent, surface, text, muted, success, warning and error. Pick spacing, radius, stroke, font roles, size steps and durations once. Test normal, selected and disabled text against the actual textured surface. Give each property one writer. For instance a rule owns a button's fill, layout owns its slot and motion owns the scale of its inner face. Keep a visible focus cue even with zero motion.
