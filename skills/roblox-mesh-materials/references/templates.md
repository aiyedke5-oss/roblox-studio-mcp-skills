# Studio mesh templates

Use these optional paths for procedural authoring and local preview. A finished rigged or textured GLB generally belongs in the [import workflow](import.md). Check current permissions, memory and [limits](sources.md). Work on fresh detached candidates. Use the [production criteria](production.md) to choose outline error, shading and map sizes for the actual camera.

## Plan geometry without allocating a mesh

Keep [Lathe](../assets/templates/Lathe.luau), [Sweep](../assets/templates/Sweep.luau), [MeshPreview](../assets/templates/MeshPreview.luau) and [Glaze](../assets/templates/Glaze.luau) together as ModuleScripts. Run this example in an isolated unpublished Edit place.

```luau
local kit = game.ServerStorage.TestKit
local Lathe = require(kit.Lathe)
local Preview = require(kit.MeshPreview)
local rings = {{y=0, radius=0.65}, {y=1, radius=0.85}, {y=2, radius=0.7}}
local sides = Lathe.segmentsFor(64, 0.5)
local plan = Lathe.buildWithOptions(rings, sides, {
    seamAngle = math.pi / 2,
    smoothAngle = math.rad(30),
    maxTriangles = 500,
})
local report = Preview.inspect(plan, 500)
assert(report.triangles == 2 * sides * #rings and report.collapsedUVs == 0)
```

- `Lathe.build(profile, segments)` retains the original seam at +X and hard transitions. `segmentsFor(radius, tolerance)` finds the smallest supported polygon whose chord error fits the target. Use the largest projected radius in pixels and an allowed pixel deviation, or use studs for both. It raises an error if 256 segments cannot fit. Recheck the silhouette before relaxing tolerance. In `buildWithOptions` angles are radians. A positive smoothing threshold joins the normals of neighboring slopes within that angle. Cap normals remain separate.
- `Sweep.build(path, sides)` keeps circular sections and flat shading. For an oval handle or cable use `Sweep.buildWithOptions(path, sides, {guide=Vector3.xAxis, aspect=0.6, smooth=true})`. The initial guide projects onto the first cross section and controls the seam. Avoid a guide parallel to the path. The secondary radius is the section radius times aspect. Smoothing accumulates area-weighted side normals across the UV seam and preserves hard caps. Check the [bend and rail tests](sweep.md) and distant self-intersections.
- Both option builders accept a smaller local `maxTriangles`. They reject an over-budget plan before creating vertex arrays. No geometry is added to fill a budget. The example values here describe one sample.

## Inspect and bake

`MeshPreview.inspect(plan, optionalTriangleLimit)` checks dense arrays, finite coordinates, corner references, nonzero normals and triangle areas before editable allocation. It returns vertex, normal, UV and triangle counts, minimum and maximum corners and a collapsed UV count. UV overlap, winding, holes and contact still need review. Preserve preexisting calls to `create(profile, segments)` and `fromPlan(plan)`. Both expose the additional source `center` in studs.

```luau
local kit = game.ServerStorage.TestKit
local tube = require(kit.Sweep).buildWithOptions({
    {point=Vector3.new(0, 1, 0), radius=0.4},
    {point=Vector3.new(0, 3, 0), radius=0.3},
    {point=Vector3.new(0.8, 5, 0), radius=0.25},
}, 12, {guide=Vector3.xAxis, aspect=0.7, smooth=true})
local preview = require(kit.MeshPreview)
local glaze = require(kit.Glaze)
local candidate = preview.bake(tube, {
    name="Handle", maxTriangles=120, collision=Enum.CollisionFidelity.Box,
})
local ok, release = pcall(glaze, candidate.part, Color3.fromHex("405D70"), 6, {
    layout="sweep", resolution=256, trim=Color3.fromHex("AABCC0"), relief=0.35,
})
if not ok then
    candidate.destroy()
    error(tostring(release))
end
local socket = CFrame.new(0, 4, 0)
candidate.part.CFrame = socket * CFrame.new(candidate.center)
-- Inspect this unparented sample here, or transfer ownership to a scoped viewer.
release()
candidate.destroy()
```

- `bake` produces an anchored, detached part with collision, touch and query disabled. Collision fidelity selects how to bake its shape. Fit separate proxies for openings. For an unscaled part at a source-local attachment `p` use `socket * CFrame.new(candidate.center - p)`. Check bounds and both endpoints again after scaling.
- The three-argument glaze function retains its 512² lathe motif. The optional fourth table accepts `layout` of `lathe`, `sweep` or `plain`. Plain uses solid color and a flat normal. Use `trim` and `accent` for the two ornament colors, `relief` to scale the ripple, and `roughness` and `metalness` to override entire scalar maps. Scalars are 0–1. Resolutions are 128, 256, 512 or 1024. Four RGBA buffers alone cost `16 * resolution²` bytes. Choose the smallest size that holds the motif. On an oval cap the circular UV motif stretches with the geometry.
- Both `bake` and the fourth glaze argument accept a non-yielding `isCurrent = function() return token == generation end`. Obsolete calls raise and dispose their owned candidates. Guard both calls with `pcall` in an interactive tool. Recheck target identity before parenting, release the appearance before the mesh, and dispose any clones first. Disposal is idempotent.

## Reuse Blender palette geometry

[Inlay](../assets/templates/Inlay.luau) accepts the [atelier](atelier.md) binary palette format. Keep the default sibling `Enamel` ModuleScript for `start(screen)`, `wardrobe` and `boss`. The default loads the seven original sections. `ready()` becomes true only after the whole selected set succeeds. On failure inspect `errorMessage()` and the screen's `MeshError` attribute. Earlier pending sections are released. Use a dedicated screen or attribute owner per session.

For a different assembly, pass `start(screen, {names={"Hub","Spoke"}, entries=rows, maxTriangles=budget})`. Supply trusted, decoded name-to-row data. With `names` alone the loader selects from the sibling Enamel file. No demo character bindings are needed. Keep the input unchanged while the loader runs. Budget is per entry. Check total visible copies separately.

1. After readiness inspect `session.info("Hub")` for source vertices, triangles and center. The decoder checks byte counts, indices, palette references and quantized triangle area before creating each mesh. Colors and flat face normals travel through this format. For UVs, full materials or animation use an appropriate external file.
2. `local part, move = session.place("Hub", socket.WorldCFrame, 1.5)` creates a session-owned visual clone and offsets the scaled center in socket space. Use `move(newFrame)` for changes. Reuse the source for repeated placements. Anchored visualization does not create physical joints.
3. Call `session.destroy()` on cancellation, failure or completion. This removes owned clones and releases the bank. Do not reparent owned clones outside the session folder. Remove any external copies first.
