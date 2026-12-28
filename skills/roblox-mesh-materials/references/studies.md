# Four production studies

These observations come from the four builders, intermediate images, saved Blender scenes, contact logs and exported files. Distinguish a visible change between drafts from a diagnosed cause. No proprietary model data or reference images are needed to use the techniques.

## What was measured

The primary pose was re-evaluated with [mesh review](blender.md) in Blender 5.2. The source totals exclude presentation helpers. The GLB counts below use the unwelded Blender import. A primitive is a glTF subdivision, often by material, and can differ from an editable object.

| Asset | Mesh objects | Source vertices | Source faces | Evaluated and GLB triangles | Largest object in triangles | Imported vertices | GLB primitives |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Pumpkin King | 48 | 11965 | 20610 | 20610 | 2160 | 38656 | 52 |
| Mimic Chest | 31 | 12577 | 22754 | 22754 | 4200 | 44690 | 35 |
| Storm Griffin | 31 | 12001 | 21670 | 21670 | 2288 | 47936 | 43 |
| Steam Colossus | 27 | 8182 | 5800 | 14568 | 1620 | 26168 | 29 |

All four matched source bounds and triangle counts on static re-import. The source checks found no non-manifold or inconsistently wound edges, zero-area triangles or collapsed active UV triangles in the main pose. They did not establish absence of intersections. The newly generated triangle-edge views show denser areas around repeated coins, layered feathers, bent fingers and round joints. Inspect these areas before reducing the broad defining planes.

The first three builds triangulated through BMesh after assigning loop UVs and recalculating normals. They enforced an asset-specific requested range of 20000–25000 total triangles. The last kept editable faces, counted loop triangles and dropped the range. None of these totals establishes an engine budget. Face-corner UV islands and flat normals explain why vertex counts can grow without adding triangles. Compare per-part counts, material splits and peak on-screen copies.

## Production decisions and corrections

### Pumpkin King — shape before ornament

- The large leaning pose and upright turnaround differ. Rigid local frames for crown, chest, waist and scythe, plus segment transforms for individual fingers, allowed a gripping hand in battle and an open study hand. Spans use endpoint distance and a guide frame. A flat inspection pose alone would miss the hand-to-shaft relationship.
- A broad pumpkin core supports narrower fluted ribs. A sampled depth function interpolates the shell under the face. Nested extrusions at increasing depths place dark sockets, amber borders and hot eyes over the curvature. Segmented brim boards, angled crown sections and a lower lining give the folded hat thickness.
- Rotated and staggered straw strips create two collar layers. Fifteen flared panels use torn outlines. Inset patches and individual angled stitches break repetition. The blade follows a serrated profile with distinct steel and cutting-edge bands.
- The first image had faint boundaries and a hand overlapping the leg. Later renders separate the talons and strengthen the outer line. Inspect negative space before increasing contrast. At contact tolerance 0.00018 scene units the battle pose grouped 830 shells together. The standing pose split into 699 and 131, the latter belonging to the separate scythe. Verify the intended pose before joining anything.

### Mimic Chest — retain the moving datum

- Evaluate tapered sections at normalized heights. The front and rear lip heights differ. Use the same sections for timber courses, rails and braces so trim tracks the hull. Build the vault from an end profile and individual staves. Parent the hoops, brow, eyes and upper teeth to the hinge. The hinge has a fixed open angle in the study. Closing clearance was not established.
- Build the mouth as a cavity with a throat, alternating tooth lengths and finite tips. A center path carries width and thickness of the tongue through the bend. The front lock uses a beveled perimeter and inset dark shape. Large cuts use layered geometry. Seeded coin stacks and rotated gem rings give depth without obscuring the face.
- One draft was almost white. A later shaded view showed an unwanted line crossing the backdrop. The final stage uses a shadow catcher, collection filters and alpha compositing over a flat background. Separate lighting and line passes when diagnosing similar failures. The central contact group had 560 shells and eight smaller groups were scattered treasure. The main coin object alone cost 4200 triangles. Evaluate simpler stack profiles at distance.

### Storm Griffin — separate anatomy and plumage

- Cross sections along the spine establish shoulders, waist and hindquarters. A bent hock, grounded toe arcs and a hooked beak with a separate palate and mandible sell the stance before plumage. Root the wings at shoulder pivots. Stage head, wing and tail orientations independently.
- Define each feather in a shaft frame. Six points form a folded section. Four stations change width, thickness and bend toward a finite tip. Arrange long primaries, gap fillers and shorter coverts over a supporting plane. The two largest coverts objects cost 2288 triangles each.
- The early view lost the tip of the tail under the wing. Later poses expose the tuft and open the spacing between primaries. Lightning uses a tapered ribbon with bounded miter joins and a narrower core. Its depth varies across the folded vanes. Inspect profile and opposing sides to catch floating strips. Three sampled poses each produced one group of 583 shells.

### Steam Colossus — put cost where it changes form

- Build the optical housing, panel borders and sloping guards from local profiles. Alternate radii through four angular stations per gear tooth. Loop a lathed profile through the inner wall for a true bore. Use common frames around the rotary drum. Split the pincer jaws at their mechanical pivots.
- Trim bends before sweeping octagonal pipes. Keep large joint fasteners in relief. Use procedural tiles for rows of square rivets, hazard bands, machining marks and radial lens color. Compare actual screen coverage of a bolt before building dozens.
- Early framing put the muzzle over a knee and hid the barrel length. Change arm angles, check claw clearance and reframe the primary camera. Three poses each yielded one group of 458 shells. The final shot adds noise-driven volume meshes for two stacks and two steam outlets. Exclude the effect collection and studio receiver from model counts.

## Shared process and its limits

The builders accumulated local vertices, faces and paint keys per object, scaled design coordinates by 0.01 and used named collections and parent empties. A tiny deterministic offset was present per added solid. Avoid copying that offset into precision kits. Resolve duplicate faces, seams and contact geometry explicitly. Separate draft and final render settings kept iteration cheap. Area lights, orthographic cameras, Cycles, Freestyle line filters and compositor glow were artistic choices for these sheets.

Each model used one packed 2048² PNG and three Principled materials with different emission settings. The builders populated 76, 58, 54 and 69 cells respectively in a 16 by 16 grid. These sparse source atlases leave room for tighter packing or a smaller delivery variant. The surface detail was synthesized directly, with no high-to-low bake. See [materials](materials.md).

Each GLB was exported from selected objects at one pose, without cameras, lights, skins or animation clips. The old verification scripts reopened sources and used merged GLB imports. Unwelded inspection and the triangle-edge renders above were added during this review. No Studio import, physical mobile profiling, skeletal deformation, measured LOD gain or shipping readiness follows from these results.
