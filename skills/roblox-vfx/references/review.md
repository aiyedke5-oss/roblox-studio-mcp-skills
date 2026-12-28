# Review the finished effect in motion

## Require an art pass

1. Write down what must be readable, by whom, at which distance, at which instant. Keep a crop of the reference or storyboard for matching. See [direction](direction.md).
2. Build the main motion in the intended environment. A utility test can prove timing or disposal. Keep it out of the artwork. For a high-detail brief, continue through custom shape, surface, depth, subject interaction and a designed exit.
3. Run Play in the intended Roblox Studio place or an isolated copy. Capture a cold start and a repeat with the normal game camera. Record the tested variant, seed, avatar, graphics setting and viewpoint. Use a second angle for depth. For a shot also review the transitions into and out of player control.
4. Watch at speed, then compare matched crops at idle, anticipation, fastest change, contact ± one frame, peak, decay and restored idle. For a loop compare the seam and several cycles. Compare subject size in frame, silhouette, timing intervals, bright area, motion direction and visible depth. Separate editor overlays, added audio and cuts from live behavior.
5. Name the weakest moment and the cause you suspect. Mute one layer at a time. Test one correction in the same framing. If the first pass looks good, stress the hardest angle, highest overlap or weakest tier and refine the weakest read. Keep the better take and note any regression.
6. Replay after corrections and inspect the new images. Accept only when the main action, art direction, environmental response and tail read at the intended scale. For a screen cue, substitute interaction, hierarchy and legibility for world contact. If Studio or capture is unavailable, specify the missing check. A file export, script success or screenshot of Explorer provides no visual approval.

| Observed defect | Isolate and repair | Verify |
| --- | --- | --- |
| Bars, rings or balls read as construction geometry | Hide glow and detail. Reshape the outline, vary thickness with speed, break symmetry at the source. For deliberate hard surfaces give repeated parts mechanical function. | Thumbnail and side view |
| Busy sparks obscure cause | Hide secondaries. Orient them to drag, a tangent, wind or a contact normal. Restore only those that explain motion. | Direction survives at distance |
| Bright white patch swallows the subject | Mute post effects. Narrow highlights, separate dark and bright planes, lower concurrent alpha coverage. | Bright and dark map, low graphics |
| Rectangular fog, seams, popping sprites | Inspect raw alpha, padding, frame order and UV edges on contrasting surfaces. Test edge-on and behind. | Zoom through playback and atlas boundaries |
| Sliding or floating hits | Inspect release space and first impact against the rig and surface normal. Rebuild a stable tangent basis. | Slopes, gaps, moving platform and low frame rate |
| Flash obscures input or turn | Keep the reticle clear, localize highlights and suppress kick. | First person, touch and reduced motion |
| Abrupt cutoff or ghost trail | Stop emission, preserve the approved tail, then dispose. Clear old state on a true interrupt. | Rapid reuse, cancellation, lost target and empty scene |

**Example record** from [Nova](nova.md). During retreat the avatar hid the dark center. The next take elevated the camera path. Inspect center visibility during the crossing as well as at peak. An attractive peak alone would miss the defect.

## Treat gameplay and load as part of quality

Use the [ownership and burst contract](lifecycle.md). Validate actor, state, cooldown, rate, range, line of sight and hit shape on the server. Reject invalid or non-finite inputs. Keep damage, timing and outcome there. Derive a bounded visual payload from that result. Compare the rendered warning against a debug overlay of the actual approved footprint and contact tick. Remove the overlay before recording. Never let reduced quality erase a danger boundary.

- **Two clients and a server.** Start with a predicted cast, accept once, duplicate its message, then reject a second cast. Confirm one outcome, correct local cancellation, shared world positions and independent cameras. Check late join, old packets, streamed-out sockets, unequal latency, leave and respawn. A simulated pair of clocks only verifies timing logic.
- **Interruptions.** Cancel at load, release, apex and tail. Double cancel. Remove the tool, anchor or camera. Throw inside a callback. Check returns of connections, delayed work, lighting, FOV, avatar visibility, audio and reservations. Trigger again immediately. Use a generation token to prevent stale callbacks modifying recycled objects.
- **Stress.** Profile an idle baseline, one cold cast, warmed repeats, plausible synchronized peak and a sustained loop on representative devices. Reuse the same camera path. Record frame time distribution including long frames, render and script cost, memory trend, live instances, active lights, moving transforms and pool occupancy. Compare after the longest tail and after several cycles. Separate retained pool capacity from growth. Use Studio's profiler for investigation and actual target hardware for performance claims.

## Spend on the part that carries the idea

Set budgets from measured headroom, expected simultaneous viewers and the project's frame target. Estimate continuous population as rate × mean lifetime. For bursts sum overlapping tails. Measure screen coverage of transparent layers, projected mesh detail, texture residency including atlases and copies, and active light radii. A close fog plane may dominate hundreds of distant sparks. Disable each expensive family independently and compare frame times.

| Tier | Preserve | Scale first |
| --- | --- | --- |
| Low or distant | Key silhouette, warning duration, hit position, directional contrast | Baked motion, fewer small tails, simpler meshes, no decorative lights or reflection copies |
| Medium | Contact response and short local secondary motion | Shorter transparent tails, fewer atlas frames and concurrent lights |
| High or close | Extra depth, environmental response and detailed trajectories when measured headroom allows | Bound overlap, projected size and visible work even here |

Keep reduced motion and low intensity independent of device tier. Use distance hysteresis and stop offscreen cosmetic updates while advancing logical age. Resume persistent states at current time. For repeated shapes use bounded pools such as [Wake](wake.md), reset mutable properties on return and keep one active update loop per owner. Drop expendable detail when capacity runs out. For rare effects measure before pooling. A reserved particle count cannot certify GPU cost.

## Handoff

Provide trigger and cancellation instructions, dependencies, assets and rights, camera scope, tested rigs, profiles, actual evidence and unresolved risks. Log each comparison as **time • observed issue • change • replay outcome**. Distinguish offline assertions, live client observations, real multi-client tests and device measurements. Check encoded dimensions, frame count, cadence, first and last frame and audio sync. Label stepped, slowed, scaled or interpolated footage. Export frame rate alone cannot establish game performance.
