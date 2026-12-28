# Rendering and visual review

Apply the relevant rendering techniques. Always perform the Play review for the requested scope.

## Surfaces

- To create relief, separate the cast shadow, back edge, face and reflected light. Inset the face by the border width and shorten it by the intended depth. Keep each edge visible at the smallest scale. Reverse the light order for a recess. Animate the face independently of the hit target when simulating travel.
- UIGradient multiplies its parent color. Use a white base for literal stops. Position intermediate stops at changes in lighting. For a reflection, mask a separate layer with a NumberSequence so opacity changes leave the base intact. Check rounded seams and UIStroke overlap at actual size.
- For custom square studs, make a seamless orthographic tile. Sample the flat surface as a baseline. Convert positive luminance differences to white and negative differences to black, with alpha proportional to magnitude. This preserves the underlying color. With ScaleType.Tile set TileSize to (pitch × columns, pitch × rows). Check two repeats for seams and distortion.
- For the built-in Roblox stud sheet, short strips use the full texture with TileSize (2 × pitch, 32 × pitch) and zero ImageRectSize. Keep the strip within the first eight pitches. Cropped tiling can produce bands. For a square inset stretch three adjacent copies of the first 64 × 192 pixels across equal thirds to produce six rows and columns.

## Images and type

- For Image Generation output inspect the actual alpha channel on light and dark backgrounds. Keep soft edge pixels, detached details and padding. Check clarity at rendered size. Avoid enlarging a low-resolution crop. Choose filtering for the intended artwork.
- Import approved files with the target experience's Asset Manager or available Studio upload tool. Match responses by file, record the returned image URIs in the project and confirm access in Play. For atlases use S.atlas from the [surface helpers](modules.md). Scale and round each boundary on its own axis, then subtract edges to obtain the new size. Leave gutters and check the first and last cells. Verify IsLoaded and aspect ratio.
- Measure localized text after layout. Check TextFits, TextBounds, stroke clearance, wrapping and large values. Recompute scroll extent after reflow and inspect the last row. Keep dynamic content editable.

## Runtime

- Measure the safe parent after it has a nonzero AbsoluteSize. For uniform fitting use min(availableWidth/designWidth, availableHeight/designHeight). Reflow when scaling impairs reading or touch. Recalculate on size changes. Keep viewport scaling separate from press and window transforms.
- Convert a screen point to design units with (point − origin) × designSize / absoluteSize per axis. Recalculate or cancel active flights when bounds change.
- Reuse repeated controls, preload only critical images asynchronously and avoid rebuilding instances each frame. Stop hidden effects and disconnect listeners on teardown.

## Required Play review

1. **Save the first render.** Run the actual Studio Play client. Preserve baseline screenshots at desktop, portrait and short landscape sizes. Record viewport, state, data and scroll position for repeatable comparisons. Include relevant overlays, selections and secondary states. A scaled frame alone cannot verify hardware input.
2. **Judge the composition.** Inspect the whole screen at playing size. Compare with supplied references or a requested concept if available. Apply the [classic screenshot checks](classic.md#check-the-play-screenshot) only if that style was selected. Check first glance, relative scale, grouping, alignment, breathing room and whether the payoff and consequences are easy to understand. Rework the layout if necessary. Clean diagnostics alone cannot establish visual quality.
3. **Inspect each part.** Check panels, frames, labels, counters, small badges, icons, buttons, tooltips, bars and overlays against the required artwork. Look for accidental flatness, weak texture, low contrast, unfinished counters, inconsistent lighting, misalignment, occlusion and seams. Respect intentional simplicity and zero-stud preferences. Check focus, blocked input, loading and the last scroll row. Run [inspect.luau](../scripts/inspect.luau) for overflow, unloaded images and edge controls. Its results cannot establish aesthetic quality or detect occlusion.
4. **Prove each binding.** Trace each important interaction to the live control or data listener and its target instance. Trigger it through the actual UI or game event in Play. Observe the initial, moving and settled states using frame captures or sampled property values alongside visual review. Confirm the intended layer moves visibly, the action fires once and the final state matches the data. A module import, function definition or isolated helper call cannot prove integration. Record observed results per interaction. Mark inaccessible states unverified.
5. **Stress transitions.** Exercise hover, pointer travel, hold, drag out, release, tap, rapid input, selection, disabled and result states as applicable. Interrupt transitions, close mid-animation and reopen. Check for stuck transforms, stale callbacks and duplicated effects. Test reduced motion where available.
6. **Refine and compare.** For each weakness identify the affected component, visible problem and correction. Fix it, repeat the interaction and save a separate after capture under matching conditions. Compare the pair side by side for the intended improvement and regressions elsewhere. Iterate on remaining issues. Keep the evidence outside the skill. Report representative before and after pairs, actual changes, motion results and unverified cases. Never invent fixes or claim a comparison without both captures.

## Gamepad and reduced motion

Give each action a selectable GuiButton and use Activated. Start gamepad focus on the first enabled action, group modal navigation and restore a still-visible launcher on close. Test every directional edge, the last item after scrolling, cancellation and switching to touch mid-press. Use PreferredInput for prompts. Inspect focus separately from hover.

Read GuiService.ReducedMotionEnabled on entry and observe changes while open. Complete a counter or progress update at its target, skip flights and preserve confirmation text. Compare the final balance with the server reply. On disposal call every stop function, release focus and check for late callbacks. Scope inspect.luau to the requested ScreenGui. Duplicate names have separate records. Mark required image slots with `RequiredImage = true` as a boolean attribute. Review missingImages, partialRects and zeroButtons after layout settles. Set minTarget in a working copy to your project’s minimum rendered target size to populate smallButtons. Zero disables that advisory. Missing instances still need a separate inventory check.


## Reproduce an audit finding

Run [inspect.luau](../scripts/inspect.luau) against the enabled PlayerGui copy. Set screenName and minTarget in a disposable copy. Record the chosen threshold and viewport. Inspect once after layout settles and again after scrolling and changing state.

| Report | Next check |
|---|---|
| missingImages or unloaded | Compare the expected key, assigned URI, access and load state. An absent widget needs an inventory check. |
| partialRects | Inspect both axes. A zero pair can intentionally display the full image. Verify the crop visually. |
| zeroButtons or smallButtons | Confirm the actual hit area at rest and during transitions. Test neighboring targets with touch. |
| edgeButtons or overflow | Recheck safe insets and translations. Scrolling descendants skip the edge test, so manually reach the final action. |

The scan follows Visible flags. Clipped, transparent or covered controls may still appear in the report. Associate findings with the matching screen instance before changing layout.
