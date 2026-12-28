# Asset handoff and engine construction

These are production options. See [studies](studies.md) for the subset actually used. Start with the gameplay camera. Test one material, one preview shape and one action before committing a library.

## Choose the carrier

- Stationary graphic or distant cloud → a card with a painted alpha gradient. BillboardGui keeps a sprite facing the viewer. A SurfaceGui on a pivoted thin part preserves plane tilt. Check local front, backface loss, depth sorting and near clipping with an asymmetric test arrow.
- An anchored contact point needs an Attachment. Use an oriented Beam for a controlled curve and a Trail for a swept history. For a hit that must read in one frame, build the arc explicitly. A trail needs prior motion. See [placement recipes](recipes.md).
- Use MeshPart for a silhouette that must survive a camera orbit. Use an emitter for variation and lifetime distribution. A silhouette can stay simple if the negative space and decay have been designed. Avoid hiding a weak silhouette behind bloom.
- A HUD accent belongs under an owned GUI container. Use local coordinates, pool temporary images, bound their number and disconnect when unmounted. Keep gameplay contrast legible below the screen layer. Highlight can separate a confirmed subject from a busy background. Respect occlusion, accessibility and the game's policy about revealing hidden actors.

## Blender routes

1. **Geometry.** Put a measured proxy character and floor in the file. Place the pivot at the intended hand, axle, seam or fracture center. For a cut sample an arc in polar coordinates. Place vertices at radius ± half-width, narrow toward the tips and connect adjacent pairs consistently. For a ring duplicate the UV seam, vary radius with periodic harmonics and keep inner and outer contours from crossing. For an organic tear use coarse displacement for silhouette and finer alpha breakup. Check normals and backfaces with a grazing camera.
2. **Profile data.** When only the shape changes, export angular position, radius, thickness and opacity samples in a documented frame. Carry time in seconds or label the source fps. In Studio rebuild a few Beam sections or move pooled parts. Test endpoints, winding and a known radius. This is useful when repeated topology would cost more than the visible contour.
3. **UV and masks.** Set U to cumulative edge distance divided by total length and V across the width. Check a checker pattern and curl distortion. Pack islands with padding. Paint value and opacity separately, dilate RGB under transparent pixels and test edges over black, white and colored ground. Preserve a dark gap beside the brightest ridge. Preview emission in Blender for hierarchy. Bake the useful gradient or mask into a supported image. Reconstruct glow with tint, LightEmission, brightness or a measured local light. Blender node graphs, refraction and compositing do not transfer automatically.
4. **Atlas.** Fix camera, transparent film, framing, exposure, anchor and tile extent before rendering. Bake simulations in a copy. Render representative ages and reserve the last cell for decay or a matching loop boundary. Pack in playback order with consistent tile dimensions and inset gutters. Inspect every row, especially the last tile, at intended mip size. Keep a single-frame fallback.
5. **Cost and export.** Keep an editable master. On a copy apply only needed modifiers and transforms, weld coincident vertices away from seams, remove hidden detail, reduce samples on straight sections and triangulate predictably. Compare wireframe and silhouette at front, side, back and actual camera distance. For meshes or skinned animation use an importer-supported format such as FBX, selected objects only. Check axes, units and pivot against the proxy after import before batching. For a rig, bake constrained poses to the deform bones over a named range at the intended rate. Check rest pose, root motion, scale, loops and marker timing in Studio. Use flipbooks or analytic motion when arbitrary vertex deformation cannot be reproduced.
6. **Delivery.** Include a manifest with pivot, size, UV direction, axis, fps, material maps, atlas grid and rights. Keep previews local until publication is authorized. Without Blender, prototype with native sections and document the missing silhouette check. Without Studio export the source and replay instructions and leave engine validation open.

## VFX Studio and textures

Inspect the connected plugin window and installed actions before choosing a path. The reviewed dock exposed VFX, Mesh, Properties, Scripts, Sounds and Textures with User, Static and Flipbook filtering. Labels and actions may differ. In a scratch place select a spare emitter, preview a texture and use Insert or Replace only where the actual selection and UI support it. Compare the resulting instances and properties. Avoid executing imported code. Check creator permissions, derivative rights and experience access independently of browser availability. Keep a rights record and a substitution list. Borrow a mask for one job, tint or retime it, then combine it with your own shape and motion.

For a native flipbook, match FlipbookLayout to the real sheet. Test FlipbookMode, frame rate and random start against the brief. A single explosion needs a defined opening cell. With [Brush](../assets/templates/Brush.luau) use the existing art dictionary only after asset review. Its camera-facing sprites use ImageRectOffset and ImageRectSize on world attachments. Place Brush beside [BurstBudget](../assets/templates/BurstBudget.luau) and supply the factory and action dictionary.

```luau
local Brush = require(script.Parent.Brush)
local Budget = require(script.Parent.BurstBudget)
local fx = Brush.new(workspace, Budget, true, { Slash1 = { events = { Open = 18 } } })
local stamp = workspace:GetServerTimeNow()
local at = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -12)
fx.emit(17, "Slash", at, stamp, 1)
fx.step(stamp + 0.21, false)
fx.emit(17, "Cancel", at, stamp + 0.22, 1)
fx.destroy()
```

This is a synchronous API check. For playback step every rendered frame using the same shared clock and keep the subject as the optional sixth emit argument. Open is in centiseconds. Derive cell from clamped age and actual sheet width/grid. Brush deliberately holds selected sweep frames. It places a thin pale center about 21 ms after the broad band. Reverse a second strike only if its motion calls for it. Inspect both 512 and 1024 sheets, flip orientation, exhausted reservations and low motion. Its special Nova warning assumes a flat encounter and uses ID 0 for warning cancellation. Independently preserve the authorized footprint.

## Construct depth

For a directional burst key size small → rapid peak → dissipate, transparency visible at impact → open tail, color hottest at source → scene tint. Vary Speed and SpreadAngle in the surface frame. Use Drag and acceleration for slowing dust or falling debris. Keep only bound charges LockedToPart. Separate the fast edge from slow residue. Offset layers along a meaningful normal rather than stacking coplanar cards.

For surface placement build a basis even on vertical faces. Exclude the owner and effect proxy folder from the raycast. The supplied normal below must be the unit normal of a real hit.

```luau
local function surface(hit: RaycastResult, forward: Vector3, gap: number)
    local n = hit.Normal
    local tangent = forward - n * forward:Dot(n)
    if tangent.Magnitude < 0.001 then
        tangent = n:Cross(if math.abs(n.Y) < 0.95 then Vector3.yAxis else Vector3.xAxis)
    end
    local p = hit.Position + gap * n
    return CFrame.lookAt(p, p + tangent.Unit, n)
end
return surface
```

On a miss skip the surface-only layer. Follow moving floors in object space. For depth without custom shaders layer soft, depth-separated masks and a few hard features with distinct motion rates. Use mirrored proxies only near a known plane. Re-test from an oblique angle and against real occluders.
