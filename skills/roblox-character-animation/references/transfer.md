# Test an animated FBX transfer

Use [blender_wing.py](../scripts/blender_wing.py) to generate an original, skinned fin and verify one action locally. The script needs Blender 5.2, an empty background session and a fresh output path. It resets the temporary Blender scene during re-import. Keep generated binaries outside the installed skill. From the repository root, in a folder with no existing `Wing.fbx`, run the following command. For a standalone installation substitute the actual path to the script.

```sh
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python skills/roblox-character-animation/scripts/blender_wing.py -- Wing.fbx
```

## Construction and controls

The swept cross-section uses eight points per ring. Thirteen stations control the chord, camber, sweep and thickness. Closed end caps give the wing volume. The three-bone chain has an unweighted Root at the origin, a Spar starting 0.14 m out and a Fan starting 1.18 m out. Across the hinge, normalized distance `t` clamped to 0–1 drives the outer weight `t²(3 − 2t)`. The remaining weight belongs to the inner spar. Compare the extremes before increasing the influence width. A pinched hinge often needs more nearby edge loops.

The Spar drives the main stroke. A second harmonic changes the downstroke timing. The Fan lags by 0.68 radians, about 108 ms in this one-second cycle. Small local pitch and sweep changes keep the tip following the hinge. Each pose is keyed at 30 fps, including the duplicate loop boundary. The [FBX exporter](https://docs.blender.org/api/5.2/bpy.ops.export_scene.html) bakes the selected rig and mesh, skips leaf bones, disables simplification and excludes unrelated actions and NLA strips. See Roblox's [export settings](https://create.roblox.com/docs/art/modeling/export-requirements) and [rigging requirements](https://create.roblox.com/docs/art/modeling/specifications).

## Local observations

Windows, Blender 5.2.0 LTS, build `fbe6228777e7`, FBX 7400. Import with `anim_offset=1` failed the time assertion by shifting the exported keys to 2–32. Import with zero offset passed two runs. The script verifies the restored skeleton, normalized influences, moving hinge, fixed root, closed loop and evaluated geometry in fresh Blender data. The final run also checked a single action, a retained color layer, manifold edges and positive signed volume.

| Measurement | Observed |
| --- | --- |
| Time range | Frames 1–31, 30 fps, 1 second |
| Geometry | 208 triangles, 106 vertices, 24 dual-weight vertices |
| Fan hinge Z in Blender at frames 1, 16 and 31 | +0.5511, −0.5511 and +0.5511 meters |
| Largest world-space vertex error over all sampled frames | 0.000001135 m or less, within a 0.0001 m tolerance |

The comparison matches points by proximity with multiplicity, so a vertex reorder is acceptable. It does not measure interpolation between samples, exact color fidelity, collision or Studio deformation. The script writes the FBX only after success. A failing command exits nonzero. Use a fresh filename to retest.

## Separate Studio check

**NOT RUN by the Blender test.** With an authorized local place, use [File → Import](https://create.roblox.com/docs/studio/importer). Disable **Upload to Roblox** before importing, enable **Keep Zero Influence Bones** to retain Root, select **Custom** rig type and verify units, up axis and warnings. Do not proceed if uploads are required or if the allowed scope requires a completely offline session. The [plugin rig importer](https://create.roblox.com/docs/reference/engine/classes/Plugin#ImportFbxRigAsync) uploads mesh components.

Inspect the one MeshPart, the three named bones, rest transforms and colors. Use the [Animation Editor](https://create.roblox.com/docs/animation/editor) on the matching rig. Choose Import → From File for the clip when needed. Scrub the first, midpoint and last poses. Check the direction and magnitude of the hinge displacement after unit and axis conversion. Play several loops and inspect the silhouette at the seam. Save only to the local test session within scope. Record separate results for mesh import, motion playback and cleanup. Publishing, asset access and multiplayer replication need independent approval and evidence.
