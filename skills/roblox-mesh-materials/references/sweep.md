# Build a tapered horn around a path

Use [Sweep](../assets/templates/Sweep.luau) for a single solid following an open polyline. Draw a centerline in side and top views. Place a ring at each change of curvature or taper, then rotate the view to check the silhouette between those projections. Preserve clearance for moving neighbors. Model separate pieces for branches, moving segments or hollow openings. A closed loop needs a different join and twist correction.

## Test a small plan

Place Sweep, [MeshPreview](../assets/templates/MeshPreview.luau) and its sibling [Lathe](../assets/templates/Lathe.luau) in a test folder. The following example checks the geometry, bakes one detached candidate and releases it. Only the bake requires Studio and an available editable mesh budget. First run on a disposable copy with the correct permissions.

```luau
local kit = game.ServerStorage.TestKit
local sweep = require(kit.Sweep)
local preview = require(kit.MeshPreview)
local plan = sweep.build({
    { point = Vector3.new(0, 0, 0), radius = 0.82 },
    { point = Vector3.new(0.4, 1.55, 0), radius = 0.65 },
    { point = Vector3.new(1.45, 2.63, 0), radius = 0.46 },
    { point = Vector3.new(1.9, 3.7, 0.18), radius = 0.28 },
    { point = Vector3.new(1.76, 4.92, 0.36), radius = 0.045 },
}, 10)
assert(#plan.positions == 52 and #plan.triangles == 100)
assert(#plan.normals == 100 and #plan.uvs == 77)
local ok, result = pcall(preview.fromPlan, plan)
if not ok then
    warn(result)
    return
end
local verified, reason = pcall(function()
    assert(result.part.Parent == nil and not result.part.CanQuery)
    assert(#result.mesh:GetVertices() == 52 and #result.mesh:GetFaces() == 100)
end)
result.destroy()
assert(verified, tostring(reason))
```

For interactive authoring, protect the plan construction separately so a rejected bend leaves the last valid preview intact. A bake can yield. Compare the request identity and expected parent again before mounting. Destroy obsolete candidates. To repeat a static ornament, clone the part while retaining the owning handle. Destroy each clone before releasing that handle. For interactive collisions use tested proxies, especially around bends where a convex hull fills empty space.

## Cross sections

Supply 2–128 consecutive sections in studs, each with a local point of magnitude below 5,000 and a radius from 0.005 through 100. Separate neighboring centers by at least 0.01 studs. Use 3–64 whole sides. These are template bounds. For a ring of radius `r` and `S` sides, the radial gap at the middle of a polygon edge is `r × (1 − cos(π/S))`. At the 0.82-stud base, ten sides leave about 0.040 studs. Compare its projected error at normal viewing distance before adding sides. Add rings when the outline fails along the length.

The tangent at an interior point bisects the adjacent **unit** directions. Endpoints use their single incident direction. The initial radial axis is projected into the plane perpendicular to the first tangent. Carry it along the path by [parallel transport](https://scholarworks.iu.edu/dspace/items/39fbe931-c2c8-43a1-9c9d-a207b92d551e). For successive unit tangents `a` and `b`, let `k = a × b`. Update the radial axis `u` with `u + k × u + k × (k × u) / (1 + a · b)`. Reproject and normalize to limit accumulated error, then derive `v = b × u`. This avoids a division by zero on a straight stretch. A reversal makes the rotation ambiguous.

Each spoke is `radius × (cos(angle) u + sin(angle) v)`. Check that every rail joining matching spokes advances along that segment's direction. A rejected rail usually means the inside of the bend folded. Reduce the radius or round the centerline over a longer run. Inserting more rings at a sharp corner can make this worse. The check misses distant sections crossing one another. For tight coils, compare nonadjacent segment distances against their maximum radii, then inspect candidate triangle pairs and the actual silhouette.

## Topology and mapping

With `R` rings and `S` sides, expect `R × S + 2` welded positions, `2 × R × S` triangles, one flat unit normal per triangle and `(R + 2) × (S + 1)` UVs. At maximum resolution this gives 8,194 positions and 16,384 triangles. Check current [EditableMesh limits](https://create.roblox.com/docs/reference/engine/classes/EditableMesh) and available memory before allocation. These counts do not guarantee the bake can succeed.

- **Body**. Reuse column zero for the final side's position. Split its UV at U 0.02 and 0.98. V goes from 0.02 to 0.66 in proportion to accumulated centerline distance. Check the seam with a checker texture and directional arrow. A smaller tip compresses the U scale.
- **Ends**. Give each cap its own disk of UV radius 0.14 centered at (0.25, 0.83) or (0.75, 0.83). Reverse the first cap's face order and vertical UV direction together. Check the signed area of all UV triangles. Preserve gutters when baking [materials](materials.md).
- **Shading**. Each normal is the normalized cross product of two ordered triangle edges. Flat faces reveal a twisted quad's diagonal. For smooth tubing, sum adjacent face cross products per side position, then normalize. Keep cap normals separate and share the side normal across the UV seam.
- **Validation**. Count each directed edge once and confirm its reverse exists. Compare the signed volume of a straight taper with `height × S × sin(2π/S) × (r₀² + r₀r₁ + r₁²) / 6`. Also test a vertical stretch, a reversed path, repeated centers, a hairpin and a three-dimensional bend. Watertight edges alone cannot prove a valid solid.

MeshPreview subtracts the plan's bounding-box center `c` before baking. For unscaled placement that maps the first center `p` to a world socket with the same axes as the plan, use `part.CFrame = socket.WorldCFrame * CFrame.new(c - p)`. Compute `c` from all positions, including the rim. Verify the tip and the socket independently after rotation. See [geometry](geometry.md) for mesh ownership, physics refresh and failure handling.
