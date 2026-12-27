# From silhouette to mesh

## Plan topology

Sketch the outline in two orthographic views and compare the projected size at target camera distances. Spend edge loops on silhouettes, joints and reflective bevels. Bake fine grooves and pores. In the editable source use quads where useful, then control the final triangulation before baking a normal map. Resolve zero-area triangles, duplicate faces, cracks and inverted normals. A closed solid should have two oppositely directed face uses per edge. Check self-intersections and non-manifold vertex fans separately.

| Target | Shape decisions | Acceptance test |
| --- | --- | --- |
| Organic character | Block major masses, sculpt on a copy, retopologize around flexing joints and openings. Preserve loops for bends and normalize weights. Check asset-specific rig and cage rules. | Flex elbows and shoulders. Verify silhouette, collapsing joints, clothing intersections and bind pose. |
| Vehicle | Separate chassis, wheels, suspension and steering. Center each axle pivot. Bake panel lines and retain wheel arches. | Check wheel clearance at full lock and travel, driver sightline and separate physical chassis. |
| Weapon prop | Preserve grip datum and moving mechanisms. Shift surface engraving to maps. Use a separate high-detail view model where needed. | Test equipped grip, clipping and local effects. Keep hit detection independent of cosmetic geometry. |
| Modular building | Snap dimensions and pivots to the kit grid. Build real openings and bevel only visible edges. Reuse trim UVs. | Rotate adjacent modules through a corner. Walk the doorway and inspect seams from both sides. |
| Environment | Cluster rock planes or leaf masses by silhouette. Vary instances before duplicating unique assets. | Check repetition, alpha overdraw and distant shapes from the actual route. |

## Exercise a closed profile

Use two sibling ModuleScripts, `Lathe` and `MeshPreview`, under `ServerStorage.TestKit` in a disposable unpublished Edit file. This example only inspects the candidate. Keep its handle in a scoped owner while displaying it, and destroy it after the last consumer releases it.

```luau
local Preview = require(game.ServerStorage.TestKit.MeshPreview)
local urn = Preview.create({
    { y = -2, radius = 0.7 },
    { y = -1, radius = 1.4 },
    { y = 1.5, radius = 0.6 },
    { y = 2, radius = 0.9 },
}, 16)
local ok, reason = pcall(function()
    assert(#urn.mesh:GetVertices() == 66)
    assert(#urn.mesh:GetFaces() == 128)
    assert(urn.part.Parent == nil and not urn.part.CanCollide)
end)
urn.destroy()
assert(ok, tostring(reason))
```

- `Lathe.build(profile, segments)` accepts a dense array of 2–128 rings of increasing Y, spacing at least 0.001 stud, |Y| up to 1000 and radii 0.01–1000. Use 3–256 whole segments. These are example bounds. With R rings and S segments, plan R×S+2 positions and 2×R×S triangles. The current EditableMesh ceilings are 60,000 vertices and 20,000 triangles. Count each quad as two triangles. General import and avatar budgets are separate.
- The outer strip has U 0.02–0.98 and V 0.02–0.62, following arc length along the profile. Keep the two vertical borders visually continuous. Caps have radius 0.15 in UV space and centers (0.25, 0.81) and (0.75, 0.81). Increase padding for smaller maps. The seam shares position and normal indices and splits UV indices. Adjacent bands split normals for a crease. For smooth pottery, average adjacent band normals per ring with renormalization, retaining a hard rim.
- Build counterclockwise faces viewed from outside. Match each UV and normal to the same face corner order. Traverse `GetVertices()` and `GetFaces()` by the returned IDs, which can have gaps. For an edge table key the unordered pair of position IDs and track both directions. Use `GetFaceVertices` and `GetVertexFaces` to find neighbors. After deleting faces, use `RemoveUnused` only once remaining faces have all their attributes.
- Separate existing-mesh editing from blank creation. `CreateEditableMeshAsync` defaults to fixed size. Request `FixedSize = false` only for topology edits. Check asset rights and the published experience's Mesh/Image API eligibility and setting. A call can throw or return nil on allocation failure. Protect creation with `pcall`, dispose owned candidates and fall back to a reviewed static mesh. Never enable access as an incidental fix.
- The adapter yields during baking. Recheck the caller's generation token, parent and identity before attaching the result. Discard a stale result immediately. Keep work bounded and off the frame loop. Reuse one editable mesh only when all linked parts should change together. For a production asset verify persistence and visibility on each intended client independently.

## Match gameplay and cost

Measure with a single reference dimension. For uniform model resizing use `model:ScaleTo(model:GetScale() * desired / measured)` with finite positive values. Recheck pivot, bounds, attachments and constraints. A rotated bounding box can be misleading. Measure two landmarks in the object's frame instead.

Start with automatic render fidelity. Compare silhouette and render cost near and far before forcing detail. Compare the same prop count, camera route and device. Record texture memory, triangle counts, draw calls and frame times where available. Reduce hidden detail, material splits and oversized maps before changing the gameplay silhouette.

Choose collision separately. Box works for coarse blockers, Hull for convex props. A hull seals a doorway. Prefer simple authored proxies around openings and disable redundant collision, touch and query on the visual where appropriate. For more complex contact compare Default or supported precision controls against cost. Inspect collision visualization and test traversal and raycasts. Visual edits can precede physics updates. For existing parts finish the edit, bake once with `CreateMeshPartAsync(Content.fromObject(mesh), options)`, review the result, then use `ApplyMesh` on the intended target to refresh collision and fluid geometry. Preserve old values and check appearance again.

MeshPreview subtracts the local bounding-box center before baking the hull. This supports center-based placement when the profile starts above zero or has an odd segment count. Record and reapply authored offsets deliberately. Measure the rendered foot against its support.
