# Nova • directing a full shot

Use this when the brief calls for authored motion, layered depth or a cinematic transformation. This is a working study of the original implementation. The target contact sheet at 10.97–14.43 seconds came from the supplied reference. The Roblox reconstruction is a separate take. Compare the two at the same phases. Neither a passing technical fixture nor a single attractive still establishes this quality.

## Rebuild from source

From this skill folder with Python and NumPy installed, run:

```sh
python scripts/nova.py /path/to/new/NovaStudy.rbxmx
```

Use an existing output directory and a fresh file outside the managed skill. Optional `zstandard` reduces model size. Without it the generator packs raw Base64 RGBA. No downloads, publishing or account changes. Insert the local model into StarterPack of an isolated test place. In Play equip NovaStudy, click once and unequip to interrupt. Allow a clear local stage at Y 4600. Preview with a standard avatar and the default camera. Do not deploy this high-detail, exclusive-camera study directly into a live ability.

- [Baker](../scripts/nova.py) extracts the numerical texture work from the Blender scripts, including the original noise function. The original packed preview used vertically reversed rows in Blender. Keep Studio bytes top-first. Seed 731 reproduces the study. Changing the seed varies the grain and clusters. Change the path and timing too for a different identity.
- [Runtime](../assets/studies/Nova.luau) carries the actual camera keys, actor and dummy motion, two disks, star pool, reflections, explosion and cleanup. [Controller](../assets/studies/Preview.client.luau) starts and interrupts it locally. The port uses explicit chunk counts, handles the raw path and guards camera replacement. It intentionally ships without third-party texture IDs or a music track.
- Optional repeated argument `--texture SLOT=ID` replaces a generic built-in sprite with an approved numeric texture. Slots are Glow (soft radial), Star (pin flare), Cinder (fine streak), Mist (broken cloud), Vortex and Corona (thin rings). Check load permission first. The original used selected library textures. Expect especially different sparks and impact rings with fallback sprites. The detailed sky, disk, core and dust have their own generated maps.
- A missing EditableImage or exhausted memory can leave generic sprites. Inspect Output and the actual image before approval. Prefer cleared hosted textures for a production build with constrained memory. The chunky model is a local demonstration of transport. Check feature access on the intended published experience separately.

## Build it in passes, testing each one

**1. Compose the empty stage.** Start behind the actor on a checker floor and use distant test silhouettes for scale. Fade daylight into a narrow warm line with an almost black upper field. Pin the horizon to the camera's horizontal direction. A broad dark area around the source lets one warm pixel command attention. Lock a neutral exposure before choosing the maximum glow. Verify the missing-light version still communicates where to look.

**2. Give the stars somewhere to go.** In `heavens` the backdrop is a translucent field. A smaller independent population accelerates toward one moving seed at staggered times. A blue plume describes the direction before the last points vanish. Keep an empty hold. Ease the seed onto the tracked hand, switch to the hand transform for the catch and a world target for the throw. Clear stale trails on release so large near-camera particles cannot obscure the cut. Watch in profile as well as from behind.

**3. Paint structure into the arm.** In `galaxy`, for centered coordinates in [-1,1], compute radius r, polar angle θ and
`a = 2.52 * log((r + 0.086) / 0.87) + 0.23`.
Warp the noise coordinates using `r*cos(θ-a)` and `r*sin(θ-a)`. Build the ridge from narrow and broad Gaussian bands on `2*sin((θ-a)/2)` so the angle wraps without a seam. Break the ridge with low-frequency dust and higher-frequency grain. Taper the center and outer alpha, keep the warm inside and shift to cold violet-blue outside. Deposit 20,500 seeded samples with a mixture of narrow and wide angular spread. Stretch some along the local tangent and add a few larger halos. This is baked detail in a 1024² map. Inspect the alpha on a light plane. Eliminate the square border before adding bloom.

**4. Animate more than the image.** See `flow`, `wheel` and `buildDisk`. Let S(a,b) be the smoothstep of elapsed seconds in that interval. Reproduce the choreography with these original values:

- Height = `5.3 + 16.2*S(10.91,12.05) - 12*S(13.72,14.52)`. Radius = `(1.82 + 5.33*S(10.02,10.69) + 55*S(10.97,12.24)) * (1 - 0.993*S(13.71,14.49))`.
- Roll about 0.20 rad, tilt about −1.34 rad on the camera-facing basis. The near side sweeps down toward the horizon. Outer spin = `-0.64 - 2.11*(t-11.02) - 3.2*S(13.32,14.58)` radians. Rotate the warm inner copy at 1.39 times that angle plus 1.8 rad and reduce its relative diameter from 60% to 43%.
- Place twelve thin, irregular fog patches along the curve. Preserve space between them. Reuse 620 tiny non-interactive strokes with fixed random parameters. Per stroke, angle = `theta + spin + (t-12.63)*(drift - 0.32/r + 0.49)`. Align length to the tangent. Increase streak length into collapse. Update all transforms with `BulkMoveTo`. A single rotating textured card loses this relative motion and depth.
- Bring the dark core toward the camera by `min(0.39*distance,1.26*core + 0.39*radius)`. Correct the apparent diameter by `1-offset/distance`. Keep the central occluder black while the rim takes the highlight. Test with bloom muted and a bright foreground pass.

**5. Sell the material.** Mirror selected panels across stage Y=0. Reflect position and local X, negate reflected local Y to preserve handedness, then invert the sampled image Y. Attenuate the second copy, add horizontal broken dark streaks on the plane and mirror simplified silhouettes under the feet. The result is staged reflection, not screen-space reflection. Check the cut line with a low camera. Never let a reflected target read as another enemy.

**6. Direct the audience's eye.** Sample the camera keys with time-weighted cubic tangents. At 10.79 s the eye is near (0,2.93,−34) at 52°. Race backward above the character to (0.59,8.01,12.44) at 11.54 s. Land at (0,4.61,28.31) at 12.32 s with 36° vertical FOV before aspect adjustment. Let silhouettes pass between viewer and disk. Test tall accessories. Temporarily suppress the staged actor during the crossing, keep the original player untouched. Offset the hero left for the implosion. Energy builds in the bright foreground while the dark center holds still.

**7. Give collapse a different rhythm.** Five targets lift, orbit, converge and scatter as local proxies. At 14.2 s remove the disk into a tight blue-white focus. At 14.71 and 15.54 s fire two distinct impulses. Pair a fast horizontal ground flash with radial streaks, slower warm ejecta and larger, dimmer blue breakup. Pull the camera out to sell scale. Leave air between clouds as one star returns, then fade the horizon toward dawn. Check that the second impulse is visible without clipping the entire screen.

## Failure history and adaptation

The first white recording persisted outside the effect. Restoring the minimized window fixed capture. A later recording had moving points but no disk because `lookAt` plus the panel's face correction turned the images away. Fix the basis before changing brightness. The early core washed out, so the final pass separated core depth, reduced glow and changed the angle. The avatar's horns briefly hid it. Raising the retreat path fixed that in motion.

For another genre, keep the relationships and replace the subject. A turbine can use concentric vanes, slipping dust and a fixed housing instead of a spiral galaxy. Preserve relative rates, a quiet center, motivated light and depth crossings. A healing pulse can borrow contraction before release while retaining the player's camera. Remove the extra stage, mirrored panels and cinematic rig unless the new brief actually needs them.
