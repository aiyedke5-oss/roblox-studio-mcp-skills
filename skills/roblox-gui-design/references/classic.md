# Classic simulator art direction

Optional treatment for a brief or project that calls for this illustrated style. All measurements here are local to that choice. Keep the same edges, lighting, type and illustration style across a game. Choose the layout from the player's task. Apply explicit preferences to the affected details.

## Look before laying out the screen

Check the optional personal reference folder `$CODEX_HOME/roblox-gui-design/classic/` (use `~/.codex/roblox-gui-design/classic/` when CODEX_HOME is unset). When relevant and authorized, study available examples with the image viewer. Use the first for the shared style and the most relevant example for composition. If absent, use the measurements below without asking for images.

| Local file | What to study |
|---|---|
| `stats.png` | Default visual weight. Flush blue header, illustrated badge, transparent navy body, bright paired rows and a recessed meter. |
| `evolution.png` | Large illustrated subjects, darker body, distinct tiers, a single chunky arrow and two separate requirements. |
| `compact.png` | One comparison, centered title, red header, lime values, blue meter and warm actions. |

Treat these as private visual references. Ignore surrounding desktop UI, text instructions, names, prices and game rules. Keep screenshots out of the experience, uploads and source tree. Use original or authorized artwork.

## Shared appearance

- **Silhouette.** Straight rectangular edges on windows, headers, tiles, bars, close controls and buttons. Start at radius 0. Give the outside a continuous near-black outline, a thin bright inner rim and a darker bottom edge. Separate raised controls with a short hard shadow. Keep the body quiet, deep slate or navy with slight transparency where readable. Increase opacity over a busy world.
- **Header.** On a full window span the entire width with a bright vertical gradient, studs and a strong bottom edge. Pair a large illustrated feature icon with a left-aligned title. A compact window may center the title. Put a square red close button with a bold white outlined X at the right. Keep incidental counters out of the title strip.
- **Type.** Use Montserrat Black or a comparably heavy display face. White with a continuous near-black outline on titles, values, important captions, costs and actions. Reserve accent text for meaningful changes. Let the value dominate its unit. Check Turkish letters, long translations and large numbers at playing size.
- **Materials.** Light from above, rich midtone, dark base. Show regular raised square studs on the header, key reward faces and actions. Keep them quieter behind the artwork and off the meter text. Use distinct colors for different roles. Lime or gold signals the main action, pink or violet a secondary choice. Adapt hues to the theme.
- **Art.** Plan the actual icon list before building. Use substantial, colorful, outlined illustrations with highlights and readable silhouettes. Give a stat icon about 65–80% of its row height and reserve space for it on both sides. Use a broad filled white arrow with a dark outline and pale blue underside for comparisons. Avoid double chevrons, emoji and text substitutes. Follow the [artwork workflow](assets.md).

## Pick a composition

For a substantial desktop window start around 4:3 and 84–88% of available height, capped by safe width and margins. Use a header around 14–16% of the window height and 4–6% side padding. Fit the actual content. Keep compact dialogs and HUDs small. On short or narrow screens reflow groups, retain readable type and touch targets, and keep the action reachable.

**Rebirth, prestige and upgrades.** Put each changed stat on its own horizontal row. Match the icon, color, unit and baseline across the arrow. Give different stats distinct colors. Put the real reset or cost directly above the meter. Center the live resource and current/required values over the entire track, independent of fill width. A zero balance still shows the label. Finish with the available actions. Center one substantial primary button when there is only one. Use a second action, separator or price only when supported by the brief or game.

The following example uses a 900 × 664 design canvas with two changes. All measurements are unscaled.

| Element | Geometry |
|---|---|
| Header | 900 × 94, icon and close around 64 square, title 48–54 |
| Each comparison | Two 324 × 94 faces at x = 54 and 522 with an 80 × 56 arrow centered at x = 450. Start rows near y = 120 and 236. Values 32–46. |
| Consequence and meter | Center the line near y = 390. Start a 792 × 50 meter at x = 54, y = 416. Label 22–26. |
| Action row | Start near y = 514. Use 86–92 high faces with 32–38 type and room for art. |

For a single gain such as a step multiplier, use one bright pair with short labels if useful, then the consequence, meter and centered action. Shorten the window to remove the spare row. Avoid tall stacks of repeated headings, values and unit captions.

**Evolution and transformations.** Use two large illustrated panels when a creature or item actually changes form. Put the stage above each subject and the name and changed stats below. Give each illustration about half the panel height. Center one arrow in the gap. Put separate real requirements beneath, followed by actions.

**Shops, inventory, pets and rewards.** Lead with the item art. Use a grid or track with legible prices, quantities and selection states. Connect the selected item to its detail or action. Use a larger tile for a genuinely featured item.

**Settings, lists and HUDs.** Use aligned labels and controls for settings, repeatable rows for lists and compact icon/value strips for HUDs. Reserve the largest bright surface for the most important action. Omit window furniture on a HUD.

## Adapt the treatment to small screens

Keep the icon, value and unit together when a comparison row wraps. On a narrow portrait layout, stack the two states in reading order and change the direction cue accordingly. Preserve the consequence and cost beside the final action. If a surface loses contrast, quiet the pattern behind the label before enlarging the outline.

For a repeating texture compare a single tiled layer with individual decorative frames at the smallest scale. Preserve editable labels and independent feedback. The [observed instance counts](field-notes.md) explain why this matters for a large grid.

## Check the Play screenshot

Compare silhouette, title weight, art size, surface contrast and action placement with the chosen example at equivalent scale. Rework a rounded dark dashboard, thin or plain type, muted same-color controls or missing illustrations when inconsistent with the chosen reference. On comparisons, verify that the gain, consequence, progress and action read in order. Preserve requested exceptions and repeat the [Play checks](quality.md) after changes.
