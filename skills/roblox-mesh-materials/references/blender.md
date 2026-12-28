# Blender production and review

## Work without losing edits

Check the installed executable and Blender version. Inspect the open file and unsaved work if operating interactively. Save a separate working copy. Run reviewed scripts in disposable background processes. Use absolute paths or run these examples from this skill directory with fresh output folders. Check exit codes, files and content after each stage. Blender 5.2 was used for the examples. Do not reset a user's working session.

For repeated or measurable forms, keep dimensions and control points in object-local coordinates, seed variations and generate deterministic meshes with bpy. For organic transitions, face planes, retopology, weights and UV seam decisions, use interactive modeling or a hybrid workflow. Preserve hand edits outside the generated collection. Compare the actual evaluated result after modifiers. If you only wrote a script, say what remains to run.

### Construct sections

[sections.py](../scripts/sections.py) is an adaptable library derived from the production builders. It has no scene reset. To try it in an existing Blender script, place the skill's scripts directory on the module path for this process. Disable bytecode writes there. Supply a destination collection and an optional parent whose local frame defines the pivot.

```python
from math import pi
from sections import Batch, ellipse

def collar(collection, pivot, sides=16):
    body = Batch()
    # Travel up the outer wall, across the lip and down the bore.
    profile = [(0, .50), (.06, .55), (.24, .55), (.30, .50), (.30, .31), (0, .31)]
    rows = [ellipse(z, r, r, sides, offset=pi/sides) for z, r in profile]
    body.loft(rows, loop=True)
    return body.build("Bearing", collection, parent=pivot)
```

- List corresponding points in the same cyclic order, with consistent phase and handedness. For R aligned rings of S points, a capped loft has `R*S` vertices, `(R-1)*S+2` faces and `2*R*S-4` triangles. A closed profile with a bore has `R*S` quads. Avoid duplicating the first ring. Use a small finite last section or a single apex fan for a point.
- Taper widths and depths independently. Shape a bevel using inset end rings and full-width neighboring rings. Limit the offsets by the smallest adjacent feature. For smooth manufactured radii use an appropriate Bevel modifier with deliberate edge selection, controlled normals and a highlight test. A bevel around every hidden edge can dominate cost. Smooth shading cannot correct a broken profile.
- For beams orient local Z from base to tip. Normalize the cross product of the guide and Z for X, then form Y from Z cross X. Reject zero-length spans and choose a less parallel guide when needed. Transport the frame along [curves](sweep.md). Trim corners on both incident segments before sweeping a conduit. Check the inside rail for folding.
- `Batch.loft` offsets face indices across solids. A constant tag or `tag(band, side)` selects a repeat tile, with optional end labels. `build` uses direct mesh construction, checks for automatic repairs, recalculates normals on closed shells and rejects broken edges or zero-area triangles. It keeps separate shells inside an object. A shared object does not weld geometry. Inspect self-intersections, coplanar overlaps, non-planar caps, mirror transforms and internal faces separately. Fix contact surfaces explicitly.
- Separate asset root, functional collections, left/right joints and stable part names from guides, proxy collisions, render stage and FX. Put the origin at the rotating shaft, wrist, hinge or kit corner. For a new local pivot compute `local = parent_world.inverted() @ child_world`. Recheck the world result and parent inverse. Keep transform scales intentional before rigging. Test mirrored winding and normals.
- For deforming work keep a rest copy, retopologize, bind to the target skeleton and normalize weights within the current target limits. Inspect weight bleed and bend silhouettes with a short test clip. Check the exported bind pose and playback. For rigid parts use local transforms, with separate links where relative motion matters. Keyed display poses on empties are only pose studies.

## Run two independent examples

[section_study.py](../scripts/section_study.py) builds a chamfered modular opening with a seeded repeat atlas or a smooth hollow vessel with a uniform material. They are small construction tests. A color-only vessel has no UV set and needs an unwrap for mapped delivery.

```sh
blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P scripts/section_study.py -- portal portal-src
blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P scripts/section_study.py -- vessel vessel-src
blender -b --factory-startup --disable-autoexec portal-src/study.blend --python-exit-code 1 -P scripts/mesh_review.py -- --root Asset --out portal-review --frames 1 --glb portal-src/study.glb --wire --contacts 0.00001
```

Repeat the last command for `vessel-src` with a new review directory. On Windows, invoke the quoted Blender executable with PowerShell's call operator. Each command must succeed before using its result.

## Visual review loop

Freeze a reference pose. Set orthographic front, profile and back cameras using one target and matched scale. Add a perspective or three-quarter camera at the gameplay distance and a crop of the hardest feature. Keep a margin around extremities. A camera looking from negative Y can use `(target-location).to_track_quat('-Z','Y')` for its rotation. Keep camera and pose changes separately labeled.

Render cheap drafts before high samples. Check silhouette, neutral clay, textured view and the intended lighting. Rotate a grazing light across bevels. Inspect the actual viewport wire overlay and face orientation, isolating joints and hidden walls. Compare checked UVs, bare materials and the final presentation. Try a thumbnail and the closest intended crop. If only a presentation pose works, repair the rest asset. Separate studio, volume and shadow geometry from line sets and export selection. If a render washes out, inspect the image, color management, compositor inputs and alpha before repainting. If an edge crosses the background, isolate the receiver and examine outline inclusion.

Record `view / observed defect / change / same-view result / other views rechecked`. Fix silhouette and penetration first, then shading and small accents. Run the same comparisons after every substantive correction. Stop when the requested views, motion tests and delivery constraints pass, or report a specific remaining limitation.

## Inspect a saved deliverable

[mesh_review.py](../scripts/mesh_review.py) opens no network connection. Run it on trusted local files in a new background process. The optional GLB step resets that process after source inspection. The tool writes to a new folder and never saves over the source.

- Specify an exact `--root` name, repeat `--exclude` for entire helper collections and list `--frames` separated by spaces. Without filters it considers every mesh object in the scene, including hidden objects. Verify the names against the export list. Evaluate the intended view layer. Convert curves, realize procedural instances or measure them separately in a disposable export copy. Render-only modifiers can differ from viewport evaluation.
- `review.json` contains world bounds, pivots, materials by triangle, scene image inventory and per-object counts. Totals sum objects even for shared data. Edges count open, non-manifold or inconsistently wound uses. Zero-area triangles and collapsed active UVs are flags, not exhaustive near-degeneracy or overlap tests. Check signed volumes per closed shell, thresholds at the chosen scale, vertex fans and UV stretch manually. Review open sheets according to intent.
- `--contacts epsilon` uses scene units. Flood faces by shared vertex index per mesh, compute bounding spheres, prune pairs along X, intersect triangle BVHs and union candidate contacts. Compare group membership across poses. Tiny isolated details may float. A deliberate gap, an enclosed volume or touching surfaces can mislead this test. Overlap does not establish a physical joint or acceptable penetration. Start on individual assemblies for dense scenes.
- `--wire` writes a triangle-edge PNG through the active camera using temporary evaluated copies. The temporary orthographic camera fits the current pose while retaining the source angle. Perspective framing stays fixed. This exposes tessellation diagonals. Use Edit Mode for original quad flow, back faces and occluded topology.
- `--glb` compares the first requested source pose to a fresh static import. A mismatch in triangle total, bounds or loss of UV coverage on a fully mapped source exits nonzero after writing the report. Inspect material assignments, packed texture content, landmark orientation, hierarchy, pivot and deformation separately. Split vertex and open-edge counts on an unwelded import can reflect intentional seams. A zero exit alone cannot establish asset quality. See [delivery checks](import.md).
