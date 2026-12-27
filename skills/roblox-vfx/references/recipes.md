# Pick a visual language

Use the game's existing danger, success and team signals. Make shape and motion readable without color. Reserve the highest contrast for the actionable beat. Preview against a bright floor, dark wall and another player's silhouette before adding detail.

## Select an emitter or surface

| Desired read | Construction | Failure check |
| --- | --- | --- |
| Short point impact | Put a disabled ParticleEmitter on an Attachment. Orient its emission axis along the contact normal. Call `Emit(count)` once. Use Speed and SpreadAngle for direction, Drag for slowdown and Transparency over lifetime for decay. | A BasePart parent spreads the emission origin. Confirm the Attachment's local axis and test a sloped wall. |
| Continuous aura | Attach a low-rate loop to a stable root socket. Use LockedToPart for motes that must follow the owner. Leave shed dust in world space. | Run, turn and teleport. Stop spawning before clearing old particles. Keep stacks from spawning duplicate loops. |
| Continuous connection | Attach a Beam between two world sockets. Tune Width0, Width1, CurveSize0, CurveSize1 and the attachment axes. Choose FaceCamera when the ribbon must remain visible edge-on. | Place both ends and the beam in Workspace. Use at least one fewer segment than the largest color or transparency keypoint count. Increase only if the curve visibly facets. |
| Moving blade or wheel | Put a Trail between two separated local attachments spanning the blade or tire. Tune Lifetime and MinLength. Use a taper and fade toward its oldest end. | A stationary pair sweeps no area. Disable and call `Clear()` before teleport, unequip or reuse. |
| Shock ring | Pivot a reviewed, anchored MeshPart to the contact surface. Align the ring's authored up axis with the normal and offset slightly to avoid flicker. Tween planar Size and Transparency. | Turn off CanCollide, CanTouch, CanQuery and CastShadow. Keep the pivot centered. Check walls and ceilings. |
| Brief light | Put a PointLight on the socket. Start at low range and decay Brightness rapidly. Keep Shadows off unless measured and essential. | Evaluate at night and in a crowded frame. A bright sprite can suggest glow even with the light omitted. |

## Compose a complete action

- **Charged strike** — show the threatened arc on the floor throughout the server-defined windup. Narrow a beam toward the hand as charge builds. Enable the trail only in the swing window. On a confirmed hit, align a short directional spray to the supplied normal. On a miss, let the trail decay without a hit flash. On interruption, remove the telegraph and extinguish the charge together.
- **Explosion** — start a sharp central shape and an expanding ground ring at confirmed contact. Send a few fast streaks outward. Let slower dust trail behind and open a clear center before the next decision. Use an anchored visual proxy or emitter. A gameplay Explosion can affect physics. Keep damage radius and visibility independent of random particle lifetimes.
- **Status aura** — key one loop by actor and status. On refresh update its expiry and intensity. Ignore older revisions. On stream-in reconstruct only currently active statuses. On dispel, death or stream-out stop local emission and retire the socket. A missing effect must never extend the status.
- **First-person feedback** — feed a short, clamped impulse to the existing local camera modifier stack. Decay by elapsed seconds from the unshaken frame, and cap the combined magnitude. Skip for reduced motion, incompatible cameras and distant bystanders. Remove only the owned modifier on replacement or teardown. Never overwrite a newly installed camera with an old snapshot.

## Texture and motion pass

Generate an original alpha PNG or use a cleared texture. A small white shape with controlled soft edges tints well. Examine transparent fringes on both light and dark backgrounds. For a flipbook, place each phase at a consistent pivot, pad each tile against mip bleed, match grid and layout, and test the final frame. Use one-shot playback for expanding smoke. Prefer a still on constrained devices. Confirm asset permission and render readiness before blaming the emitter.

For procedural waves, derive a normalized age from elapsed time divided by intended duration, clamped to 0–1. Grow radius quickly with `1 - (1 - age)^2` and increase transparency through decay. For TweenService, isolate each property's owner. Cancel conflicting tweens and check the callback's playback state before starting another phase. A canceled tween also fires Completed. Invalidate delayed work before releasing the visual.
