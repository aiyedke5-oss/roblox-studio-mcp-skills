# Motion ownership and timing

Treat the timing tables as optional recipes in seconds. They combine example choreography and helper defaults. Unless specified, easing is Quad Out. These values describe independent effects. Use the ones that fit the interaction. [Motion](../assets/templates/Motion.luau) handles tween ownership and input. [Effects](../assets/templates/Effects.luau) handles transient visuals.

## Choose motion by intent

Map each action to its visible consequence. Pair press and release with relevant feedback such as an independent icon tilt, selection change, animated value, progress update, success reveal or rejection. Use the state change to guide attention. Keep confirmations authoritative and maintain the final state when interrupted. Use the [module contracts](modules.md) to distinguish built-in behavior from sequences you must compose.

- Off or system reduced motion — render final values, visibility and state cues immediately. Skip decorative loops, delays and pointer motion. For a user-selected off mode bypass optional tween calls and keep input handling active.
- Minimal — shorten travel and use direct state feedback. Omit pointer tracking, long staggers and bursts.
- Balanced — use the measured press response plus relevant component feedback. Stagger visible groups only. Keep numerical changes synchronized.
- Lively — selectively add pointer micro-motion, overlapping entrances or a brief success accent. Reserve the strongest response for the main event. Avoid stacking competing motion on the same target.

## Interruption rules

| Event | What to do |
|---|---|
| A new target arrives | Reuse the mounted counter updater. Motion.to replaces its target’s prior tween. Keep the accepted value in the model. |
| A button disappears mid-press | Motion.bind resets on the button’s own Visible or Interactable change. Unbind on ancestor teardown and invalidate delayed hints. |
| A list reflows during entrance | Stop the old stagger before measuring again. Use separate instances for entrance, press and fit. |
| A flight cannot run | Effects.arc calls arrival immediately for zero duration, unmeasured bounds or reduced motion. Resize during flight also settles it. Explicit stop cancels without arrival. |
| A notice is hidden | Effects.notice returns to its captured scale. Stop before changing the resting scale. If mounted with reduced motion on, rebind when animation becomes appropriate. |

For a preference change mid-tween, cancel outstanding decorative work and repaint from the latest snapshot. Checking the preference at start alone cannot stop an existing tween.

## Pointer and window

| Moment | Selection controls | Claims and navigation |
|---|---|---|
| MouseEnter / Leave | Base 1 → 1.048 → 1 over .15 Back. Outline transparency 1 → .08 over .12. Portrait and cast target 120/−5°, resting 114/0° or selected 106/0°, .19 Back. | Day 1.034, entry 1.035, dock and close 1.096, .19 Quad. Item scale 1.072 Back, tilt +6° in .16. Action 1.026 in .14. |
| Press / release | .913 in .072 Quad. Portrait 101/+3° in .08. Release to current hover or rest over .24 Back. Cross +12° in .15, action symbol −14° in .18. | Day .944, other .902 over .077. Icon .94, action .955. Release .19 Back. Dock starts −7°, hover adds 10°, hold subtracts 8°. |
| Open | Scale .73 → 1 in .385 Back, center Y .56 → .5 in .32 Quad. Cards .66 → 1 in .29 Back after .024 × (column+row) with zero-based indices. | .69 → 1 in .39 Back, Y .566 → .5 in .32 Cubic. Child .69 → 1 in .31 Back after .045+.026i, i starts at 1. Incoming page X 76 → 6 in .32 Quart. |
| Close | 1 → .61 in .178 Back In, Y .5 → .565 in .18 Quad In, hide on completed position tween. Dock .2 → clamp(shortSide/720,.7,1) in .30 Back. | 1 → .66 in .165 Back In, Y .5 → .56 in .17 Quad Out. Hide after .18. |
| Tooltip | Wait .26, scale .8 → 1 in .15 Back. Skip touch and busy. | Wait .33, Y +7 → 0 in .16 and .76 → 1 in .22 Back. Tap hint stays 1.45. |

MouseEnter and gamepad focus can independently confer hover. On InputBegan accept left mouse, touch or ButtonA, retain the exact input and watch its UserInputState until End or Cancel. Releasing outside restores the appearance. Only Activated invokes the action. Track press, hover and selected state independently. Invalidate delayed hints on exit, focus loss, press and close. Use each instance for one motion channel. On cancellation invalidate the old callback before Cancel(), check Completed status and current token. Keep final state functional with reduced motion. The helpers check GuiService.ReducedMotionEnabled.

## Selection, value changes and merging

- Select by UID. Tick .12 → 1 in .27 Back. Manual travel .32, lift 95, final size 54. Auto-pick .32+.04×slot with lift 72. The destination fades to transparency .54 in .06 and back to 0 in .08 with .72 → 1 in .22. On arrival emit four sparks at radius 51 only if the slot still owns that UID. The slot refresh itself starts at .35 with .32 Back. Invalidate the keyed flight on deselect and the whole sequence on clear.
- Arc uses PreRender with normalized time u and t=TweenService:GetValue(u,Sine,InOut). Use a quadratic Bézier through midpoint raised by lift. Size interpolates from 92 for a selection or 72 for a merge, plus 19 sin(πt). Tilt is 18 sin(πu) degrees. Fade begins at u=.78. Use current layout coordinates for endpoints, disconnect on cancel, reflow or arrival.
- On a new result the hero scales .44 → 1 in .39 Back. The power plate .86 → 1 in .27 Back and its NumberValue changes from current reading (zero on first preview) to calculated target over .47 Cubic Out. Round only the label. Cancel on target change. Only a completed increase pulses bolt 1.25 → 1 in .24 and plate 1.075 → 1 in .22. Count changes rise to 1.16 in .092 then 1 in .225 Back.
- Keep the calm illustration behind the subject. Blend the original intense layer with opacity .075/.125/.188/.265 for 0–3 selections over .27 Sine. Tween the base tint over .28 Sine. Light only the first n sparks at opacity .2+n×.089 over .22. On win jump to opacity .83 then return to .265 in .70.
- Enter busy before sending the server request. Ramp surge to transparency .53 in .64 Sine In. Hero scale .69 in .23 Quad In. Three .44 arcs, lifts 66/24/66, final size 23, launches .075 apart. Shrink slots to .01 in .16. Wait .33 after the loop and shrink hero to .05 in .20 Quad In. Wait .19 and reconcile with the reply. The measured flow waited up to 7 seconds for a reply before resyncing. Avoid resubmitting a mutation on timeout.
- On accepted result, first card .35 → 1 in .48 Back, new tag .32 → 1 in .43 Back. Ring 40 → 372 in .45, line 14 → 1 and transparency 0 → 1. Scatter 27 sprites at radius 192 with .35–.77 lifetimes. Controls .9 → 1 or .81 → .916 in .29 Back.
- At rest use t in seconds. Hero y offset 4.6 sin(2.3t), angle 2.6 sin(1.9t). Busy 1.8 sin(37t) and 7 cos(32t). Header −9+3.5 sin(1.68t). A diagonal cut sweeps X −1.15 → 1.15 in .78 Sine InOut every 4.7, or 1.9 with full selection. Gate work on visibility.

## Reward, notification and version

- Mark collected only on a positive reply. Check .05 → 1 in .38 Back. Counter pulses 1 → 1.15 → 1 (.096 Quad + .26 Back). Prize .18 → 1 in .37 Back, Y .54 → .5 and −7° → 0° in .305 Cubic. Reward image .32 → 1 in .46 and −26° → 0° in .43 Back. Emit 26 sprites, alternating 260/330 radius, portrait multiplier .77. Travel .38+.055×(j modulo 4) Quart, fade .39 Quad In. At 1.35 fly to the destination center and shrink to .05 over .28. Clear particles, pulse count to 1.18. Guard every delayed stage with a prize generation number.
- The primary icon floats by 4 sin(2.6t), the ready icon by 2.5 sin(3.9t). Notice scale is the resting scale multiplied by 1+.108×max(0,cos(3.6t))^6. The other dock uses sine. Stop after viewing or claiming.
- For a new selection, destroy any prior outgoing clone. Preserve its scroll displacement by subtracting CanvasPosition.Y / (Viewport.Scale × Motion.Scale) from local y. Reset incoming scroll, update the data, and slide pages a signed width+38 in .36 Cubic Out. Stagger headings from signed 42 to zero for .325 after .05+.032j. Same selection scrolls to zero in .245. Version badge peaks at 1.13. Ensure rapid reversals leave the newest page and no stale callbacks.
