# From a short request to a testable model

## Read the evidence

1. Establish what the asset does and how large it appears. A first-person tool, a character-selection portrait and dozens of scene props have different close views. For an original design pick a functional premise, a dominant shape, construction logic and one identifying feature. Try contrasting silhouettes cheaply, then develop the one that meets the brief.
2. Separate usable panels of a concept sheet. Keep the original. Ignore screenshot chrome and exclude shadows, smoke, captions, held objects and cropped zones when estimating body height. Identify landmarks visible in at least two views. Mark left and right from the subject's frame with one asymmetric feature. Check whether a panel is mirrored, posed or perspective-distorted.
3. Align each orthographic guide to a common baseline and scale. With image Y down, baseline pixel `b`, top `t` and chosen height `H`, map height to `H*(b-y)/(b-t)`. Subtract each panel's own centerline before mapping widths. Take depth from profile at matching heights. For a 600-pixel guide, a joint 240 pixels above ground is at 0.4 H. Do not infer focal depth from a foreshortened limb. If a single view is all you have, derive a plausible cross-section from anatomy or function and identify inferred surfaces.
4. Keep a short table of landmark, source view, normalized width/height/depth, confidence, modeled value and discrepancy. Prefer a dimensioned drawing for size, aligned orthographics for rest geometry, a close-up for seams and a hero view for pose. Reconcile contradictions explicitly. Change camera, pose and shape in separate passes. A reference sheet may show incompatible angles of a moving part.
5. Build guides in a separate non-export collection. Try a flat silhouette and a neutral shaded turn. Compare negative spaces between limbs, handles and body, wall openings, balance over supports and contact planes. If width matches and the oblique view feels thin, inspect profile depth before adding surface detail. Compare a fixed pose at all angles before additional presentation poses.

## Choose topology by function

| Subject | Block and refine | Stress test |
| --- | --- | --- |
| Human or humanoid | Mark skull, jaw, rib cage, pelvis and limb landmarks. Check gesture and load-bearing leg. For deformation, flow loops around eyes, mouth and joint folds, move poles off creases, support shoulders and separate clothing layers. | Neutral and extreme bends, head turn, grip, sitting and facial closure. Inspect volume loss and clipping under animation. |
| Animal or invented creature | Draw the spine, shoulder girdle, ribs, abdomen and pelvis in profile. Cross sections control width and height independently. Locate real knee and hock. Place wings, horns, scales or fur along growth direction with root support. | Check foot planting, jaw cavity, folded silhouette, wing travel, underside and tail clearance. Establish a plausible joint chain for invented anatomy. |
| Machine, vehicle or weapon | Establish chassis, wheelbase, grip, sockets and working axes. Cut real openings and reserve inner walls. Block full travel envelopes before cylinders, casing, fasteners or cables. | Full steer and suspension, actuator stroke, lid arc, tool fit, first-person clipping and independent hit proxy. |
| Building or environment | Set module pitch, floor height, wall thickness, corner ownership and snap origin. Author repeats once. Budget foliage coverage and rock silhouettes by route. | Rotate and join neighbors on grid, walk doors and stairs, inspect seams from the reverse and test sightlines. |
| Furniture, equipment or small prop | Match human scale, seat or support plane, thickness, joints and edge radius. Use profiles for vessels, sweeps for handles and trims for repeats. | Check all feet, hand clearance, contact shadow, drawer travel, stacked instances and inventory thumbnail. |

## Match the visual language

Choose the treatment from the supplied art, material examples and gameplay camera. Evaluate a small representative patch first.

- **Low-poly / faceted** — orient planes to describe changing curvature. Keep intentional breaks. Check the value pattern during rotation.
- **Voxel / stud** — align to pitch, maintain stepped silhouettes, merge hidden internal faces where safe, reserve dimensional studs for close edges. Compare real protrusions with a repeated map.
- **Stylized / cartoon** — choose primary, secondary and accent masses. Control exaggeration, value separation and edge rhythm. Test outlines, painted gradients and glow only where the style calls for them. Keep the base asset legible alone.
- **Anime** — align eye line and profile, group hair into directional locks, control face normals and graphic shadow boundaries. Test the actual engine lighting before relying on a toon shader.
- **Semi-realistic / realistic** — anchor to measured anatomy or manufactured dimensions. Use sculpt and retopology or measured hard-surface construction as appropriate. Match physically plausible edge width and roughness. Put broad color changes in albedo and fine relief into aligned maps. Compare neutral and grazing light at real scale. Eliminate painted highlights that fight the lighting.

## Allocate detail from evidence

First check the [rules](sources.md) for the exact route, including avatar category, importer, EditableMesh, texture and skinning restrictions. Record the constraint, scope, source and date. Treat per-mesh limits, working memory and a whole-scene performance target separately. Honor a user cap in its stated units. If ambiguous, track both source faces and evaluated triangles. An unconstrained model has no minimum count.

Estimate screen error. A width `W` covering `P` pixels makes a detail of width `d` approximately `P*d/W` pixels at the same depth. For perspective, recompute at the nearest intended distance. On a round rim, compare `r*(1-cos(pi/n))` at that scale with the allowed deviation. Increase sides only where silhouettes or specular breakup need them. Preserve flex loops, socket clearances and real cuts even when small.

Build a cost table for each variant. Record evaluated triangles per visible instance × peak visible copies, largest mesh, split vertices, skinned vertices, material primitives, unique images, texture sizes, transparent overlap, collision shapes and measured frame times. Triangle sums estimate work. Batching, culling, skinning, shadows and fill rate change actual cost. A 1000-triangle prop visible 80 times deserves a different trial from a unique 12000-triangle centerpiece.

Optimize the largest observed contributor first. Remove unseen interiors only after checking articulation and all views. Link repeating geometry, reuse maps and consolidate material slots where shading allows. Batch only pieces sharing motion, lifetime and visibility. Keep independently culled modules, skinned regions and moving mechanisms separable. Prefer meaningful boundaries to arbitrary splits. Recheck the exported structure after instancing or joining.

For distant LODs, duplicate the approved source, simplify profiles and internal layers, replace secondary relief with maps, then reduce density away from boundaries. Preserve origin, sockets, UV seams and required skin weights. Compare silhouettes and shading at the intended transition, during motion and on return. Start with automatic engine fidelity. Introduce explicit variants only with an actual switching plan and a measured benefit. Recheck draw calls, texture memory and frame-time distribution on the same route. See [Studio acceptance](studio.md).
