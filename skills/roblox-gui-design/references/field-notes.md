# Three Studio builds and what transferred

Evidence from the 2026-12-28 session includes Edit hierarchies and script sources, PNG masters and exports, implementation commands, desktop client captures and input traces. These were local previews. No Figma transfer, physical phone run, live purchase, persistent reward, production profiling or publication was established. Values below describe these builds only.

## Shared construction

1. Connected to the open place with Studio MCP. Used execute_luau to inspect StarterGui, scripts and viewport, then construct native instances in Edit. No connected economy was found. Kept separate ScreenGuis with ResetOnSpawn false and sibling Z ordering. Records below use design units.
2. Small builder functions created named borderless frames or TextButtons, centered icons, stroked TextLabels and reusable plates. White faces carried vertical UIGradients. Dark outlines, thin light inset rims and translucent bottom strips separated levels. The repeated texture used a dark square and an offset pale top. Later panels added clipped diagonal bands. GothamBlack carried headlines, with GothamBold for longer update lines. These choices came from the references.
3. Centered the panel around a half anchor. A UIScale responded to changes in the GUI's AbsoluteSize using the smaller width and height fit with margins and a maximum zoom. Child scales supplied tactile feedback. The preview scripts used TweenService, Activated and pointer events. Hover enlarged controls, down compressed them, release or leave restored scale. Separate launchers reopened closed panels.
4. Generated transparent PNGs with image generation. Used local System.Drawing exports, a temporary loopback file server and Studio upload_image. Matched returned URIs by filename. Used screen_capture in Edit and Play, start_stop_play, user_mouse_input and client property reads. One click landed below the target. Corrected the coordinate mapping from the visible pointer and checked the resulting state. Never hard-code that run's inset.
5. Live Edit counts below include descendants, excluding the GUI root. They describe complexity, not frame cost. Redundant decoration, permanent repeat tweens, timed waits, hidden-screen work and separate preview controllers warrant review before shipping. Use the project's modal owner, input handling, cancellation and server model. The previews did not use the repository helper modules.

## Rebirth — compare before committing

**Structure.** RebirthGui → Window (760 × 524), Open and RebirthPreview. Two 284 × 70 stat rows per side shared labels and icon alignment. A narrow central arrow lane established direction. A consequence line preceded the 696 × 42 track and two 284 × 72 actions. The amount stayed legible at zero because it was outside the clipped fill.

**Experiments.** Early icons built from thin Frames and text marks read as glyphs. Button outlines needed UIStroke in Border mode. A six-item generated sheet improved the art but adjacent cells bled through. A proportional crop adjustment looked better in one capture yet the measured master was 1254 square and the assumed dimensions were wrong. Inspected alpha spans and exported individual files with clear margins. Replaced the ticket with golden fast-forward chevrons and the square launcher with a larger illustrated cycle on a transparent button. The final ten ImageLabels reference six images with zero crop sizes and Fit. Check moving edges and the launcher independently.

**Behavior.** A NumberValue drove amount and fill. Opening replayed the fill, a sweep crossed it, arrows drifted and result icons tilted. A short press compressed the target, a cycle spun, result cards pulsed in sequence and temporary confetti dispersed. A low balance shook the bar. A level check protected a delayed hint reset. The ordinary path advanced the level and reset sample cash. Skip preserved cash. Desktop runs observed the level change, updated next values, reset, retained cash, close and reopen. The cash refill was simulated. One test sampled a lower displayed amount during the reopening tween. Synchronize the reveal with the current model before resuming updates.

**Transfer.** Use aligned pairs for equipment, loadouts or research. Keep the cost and irreversible consequence beside the decision. Retain clarity if arrows and decoration are removed.

## Daily Rewards — rhythm and climax

**Structure.** DailyRewardsGui → Panel (1100 × 682), Open and Preview. Six 240 × 242 cards in two rows led to a 252 × 504 feature. Seven progress segments tracked the count. Each card grouped its own item, label, action and claimed overlay. Six new images plus an existing gem served nine image slots. Repeated cup art was deliberate.

**Experiments.** A second batch had a pale matte. Regenerated it with empty alpha beyond the contours. Exported the two three-item rows as separate icons. The first capture showed old action text through the claimed layer and a cramped chest gutter. Hid Action when Done became visible, narrowed the cards and shifted the chest. Verify every mutually exclusive state, even when a translucent layer seems sufficient.

**Behavior.** A Back entrance led into staggered scales and alternating rotation, roughly 56 ms between cards. Floating items, slow rotating rays, a traveling highlight and a pulsing available border supplied different rhythms. Locked input briefly tilted the action and changed its text. Claim detached a visual copy, flew it toward a segment, stamped a check with Elastic and filled the segment with Bounce. The final chest rocked, moved to center, expanded and emitted a larger burst. Debris retired transient objects. Single claim, collect all, replay and close/reopen produced 2 → 3 → 7 → 2 in the preview. No daily clock or grant was implemented.

**Transfer.** Establish reading order before choosing timing. Reserve spectacle for a real milestone. In a quiet screen a single change of emphasis may carry the same meaning. Never gate the authoritative count on an effect completing.

## Update Logs — replace content as one selection

**Structure.** UpdateLogGui → Panel (1120 × 666), Open, Controller and Surumler. A 245-wide archive and 824-wide detail page shared a 94-high header. A 184-high banner paired a short title and supporting line with a slightly protruding portrait. Rules separated feature rows and fixes. A dedicated boss portrait and two icon batches yielded seven files. Six distinct images were present on the initial page, with more art referenced by the data.

**Behavior.** Four records drove version, date, palette, category, feature, three illustrated rows and a fix. Selection repainted the active tab and page together. Back scaled the portrait, the page slid 29 units and the rows settled at increasing durations. Clipped rotating rays, a passing glint and a moving horn added emphasis. A text X replaced two overlapping bars. The controller restored the previous GUI's Enabled flag on close. The user rejected background dimming. Removed Shade, its tweens and visibility writes, then verified close and reopen. All four versions were visited in Play, with TextFits checks and selected-state reads.

**Transfer.** Bind an inspector to one record. Prefer named fields and stable keys over the prototype's positional arrays. Check long translations, rapid changes, missing art and empty archives. Keep ambient animation clear of reading areas.

## Production boundary

Rebirth contained 553 descendants including 480 Frames, Daily Rewards 1,356 including 1,191 Frames, and Update Logs 401 including 320 Frames. Treat those as reasons to inspect repetition before scaling. Avoid copying each screen's startup delays, global visibility assumptions or a fixed list of neighboring GUIs. Preserve the observed interactions with [production patterns](production.md) and [Play checks](quality.md).


## Applying the later helpers

These are migration checks for new work. The original previews used their own controllers.

| Observation | Reusable replacement | Regression to run |
|---|---|---|
| A neighboring sprite appeared inside an arrow | Prefer isolated exports or [map both atlas edges](assets.md) | Check the outer cells while scaled and rotated. |
| A reward crossed the panel toward a progress segment | Use [Effects.arc](modules.md) on a measured layer | Rotate the viewport mid-flight. Expect one visual completion and no extra grant. |
| A version switch changed several labels together | Use Selection.tabs for distinct pages, or a single renderer for shared detail | Switch twice quickly and verify the newest title, portrait and focus. |
| A new balance arrived while the display was moving | Reuse Motion.counter and dispose on unmount | Remount twice and check that one Reading value remains while mounted. |
