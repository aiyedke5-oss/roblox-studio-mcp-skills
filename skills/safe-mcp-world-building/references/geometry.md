# Placement contract

Install Geometry as an authoring ModuleScript in ServerStorage on an isolated Edit copy. Supply nonempty rigid Models with a stable pivot, finite world-space positions and positive dimensions in studs. No function parents a result to Workspace. Recompute after a scale change. Keep placement guards and recovery records in the caller.

## Coordinates and support

- Vector3 describes displacement as well as position. Use PointToWorldSpace for points and VectorToWorldSpace for directions. `parent * localOffset` applies the offset in parent axes. Pre-multiplying a translation moves in world axes. Rotation order matters. CFrame.Angles uses radians, so convert designer degrees using math.rad.
- Let P be the current pivot and B the oriented bounding frame. A proposed pivot Q gives box `Q * (P:Inverse() * B)`. GetBoundingBox returns both orientation and size. The projected radius on a unit axis is the sum of the absolute dot products with each box axis times its half-length. Center ± radius gives world-axis extrema, including top and bottom. A rotated empty corner is not solid geometry.
- `snap` rounds the **box center** in the chosen grid frame. For grounded placement snap before casting, then solve height. Cast downward from above the entire footprint, excluding the staged model. Reject no hit, disallowed material or excessive slope. To follow the surface, project the desired forward direction onto the tangent plane and construct a rotation with CFrame.lookAt using the normal as up. Reject a near-zero projection.
- `onSurface` places a supporting plane. On uneven ground also cast at corners, footprint edges and intended feet. Reject excess height spread, holes or unsupported overhangs. Use explicit authored foot attachments for hollow or irregular meshes. Confirm visible contact and absence of penetration after PivotTo.

## Assembly

Use `span` along local −Z. For a horizontal wall add half its height to ground endpoints. For a road specify thickness and grade, then inspect both end planes. Place outward-facing Attachment sockets at matching thresholds, with local Y as the shared seam tangent. Name wall ends, floor edges, corner exits and roof seats. For a corner the **outlet** encodes the turn. Use the same connector for roof pitch and floor joints. Never repeatedly round a moving chain.

```luau
-- Edit command on a staged copy with a unique Wall/In and Corner/Out.
local kit = game:GetService("ServerStorage")
local geometry = require(kit.Geometry)
local wall: Model = kit.Wall:Clone()
local corner: Model = workspace.Corner
local target = geometry.connect(wall, wall.Edge.In, corner.Edge.Out)
local possible = geometry.candidates(workspace, wall, target, {})
if #possible == 0 then
    wall:PivotTo(target)
    assert((wall.Edge.In.WorldPosition - corner.Edge.Out.WorldPosition).Magnitude < 0.001)
    -- Return the staged model to the reviewed batch, still off-tree.
end
```

A touching neighbor may appear in `possible`. Distinguish an intended boundary from a penetration by comparing contact planes, local gap and opposing socket normals. For ambiguous geometry use GetPartsInPart with a reviewed probe in the same WorldRoot. It tests collision shapes, not rendered triangles. Check collision-group filters and Terrain separately. Do not exempt a whole building to allow one seam.

For a scatter pass derive an integer seed from the map seed and stable tile coordinates. Generate ordered candidates before filtering. Raycast each footprint, check biome, slope, protected routes, clearance and prior accepted candidates. Record the seed, kit version and accepted transforms for replay. Test two runs against identical inputs, a different seed, a vertical span, an offset pivot rotated 45°, a blocked tile and a complete loop of connectors. Inspect for z-fighting, floating feet, buried thresholds and gaps.
