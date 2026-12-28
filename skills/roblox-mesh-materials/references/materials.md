# Author and diagnose surfaces

## Choose the projection

- **Unique painted mesh**. Use a single material and one UV set per mesh. Place a `SurfaceAppearance` under the MeshPart. Its maps take precedence over `TextureID` and the visual maps of a MaterialVariant. The variant's physical properties can still matter. Use a basic texture alone for simple color art.
- **Tileable wall, rock or ground**. Create a named `MaterialVariant` in `MaterialService`. Choose its base material deliberately, match the part's material and variant name, and tune `StudsPerTile` on a measured patch. Inspect friction, density and elasticity on moving parts. Avoid a global material override when only a few parts should change. Renaming a variant can break existing references.
- **Atlas or trim sheet**. Use consistent texel density, separate island borders and gutters with dilated edge colors. Keep UVs within the unit square and overlap only intentional repeats. Reserve enough gutter for the smallest retained mip. Compare checker squares on flat and curved regions, then view the reduced atlas to find bleeding. Use a shared trim strip for repeating wall bands and separate islands for unique markings.

## Produce original artwork

1. Derive a material brief from the game's art direction, lighting and size on screen. Choose direct painting, procedural synthesis, baking or image generation to suit the surface. When using image generation, start with **one original albedo**. For example, “Square seamless terracotta slip, mostly ochre with irregular pale mineral flecks, flat diffuse color, orthographic surface sample, no shadows, highlights, seams, text or borders.” Keep the source and record rights and intended use. Request transparent PNG for a cutout and inspect the actual alpha channel.
2. Tile a 3×3 preview. Offset by half the width and height with wrap to expose the joins. Repair seam discontinuities, repeating landmarks and mismatched scale. Check again at a distance. For transparent edges, extend foreground RGB through transparent texels and test over light and dark backgrounds.
3. Derive roughness and metal masks from the same registered material regions. Bake tangent normals from matching high-detail geometry or an intentional height field. Independent stylized color images of the same prompt rarely align as PBR channels. Keep silhouettes and cavities that require parallax or collision in geometry.
4. If the connected Studio exposes `generate_texture`, it can replace the source. Work on a scoped duplicate and verify UV retention and paths. For a tiling variant look for `generate_material`. Confirm budget and permission before using generation. Treat temporary image handles, upload results, moderation and final client loading as separate stages.

## Transfer from Blender

Connect image textures to a Principled BSDF and bake procedural node networks on a copy. Use these assignments. Save generated images before exporting.

| Studio map | Blender input | Validation |
| --- | --- | --- |
| `ColorMap` | sRGB → Base Color, optional alpha | Remove baked illumination. Overlay reveals the mesh tint through alpha. Use Transparency for holes and test sorting and depth. |
| `NormalMap` | Non-Color → Normal Map node, tangent space → Normal | Export OpenGL (+Y). If the source is DirectX, convert the green channel once. Compare a known raised detail under moving light. |
| `RoughnessMap` | Non-Color → Roughness | Dark for polished and light for rough. Invert a gloss map once. |
| `MetalnessMap` | Non-Color → Metallic | Bare metal is bright. Paint, rust, wood and ceramic are typically dark. |
| Optional `EmissiveMaskContent` | Author an aligned grayscale mask | Assign where supported in Studio. Check tint and strength in light and dark. |

glTF may pack roughness into green and metalness into blue. For manual Studio assignment unpack to separate grayscale files. Verify the channels after import. Keep the normal map aligned with the actual triangulation and UV orientation. In Studio prefer Edit-time map assignment or a reviewed preconfigured appearance. Some map properties need preprocessing. `ContentProvider:PreloadAsync` on a SurfaceAppearance or MaterialVariant instance does not establish readiness. Inspect a fresh client and wait for texture streaming before judging sharpness.

## Budget the set

Compare a lower and higher resolution at the nearest normal view on a representative device. Begin with 256 for small props, 512 for medium objects and 1024 for prominent painted surfaces, then measure. The current texture guide distinguishes general image support up to 4096 from more restrictive UV, PBR and avatar guidance. Check the exact target asset class and importer. Do not assume full source resolution on the client. Doubling both dimensions quadruples texels per map. A small asset may need only color. Reuse existing texture IDs when identical and inspect total memory, load time and alpha overdraw.

## Local four-map study

Place [Glaze](../assets/templates/Glaze.luau) alongside MeshPreview and Lathe. On a fresh preview call `local release = glaze(preview.part, Color3.fromHex("008E89"), 12)` before parenting. Here glaze is the return value of require on Glaze. Use 3–20 whole repeats across the side strip. One mask drives metallic trim, roughness and base color. A tangent normal adds relief. The solid top cap has a painted inset.

Check all four Content objects and inspect the seam under grazing light. Four 512² RGBA buffers take 4 MiB per pass before engine copies. The generator yields. Keep a current request token, clean up on failure and call release before preview.destroy on cancellation. Local object content has no permanent asset ID. Check permission, replication and published rendering separately.

## Procedural atlas or unique bake

For planar repeats with deliberate color reuse, assign a stable tile key per color and treatment. Seed both geometry and pixel generators. Map the UV of each **loop** before triangulation. A quad can use four cell corners. For a planar polygon discard the largest absolute normal axis, normalize the remaining coordinates by their extents and reject collapsed projections. Check orientation and distortion. Directional grain needs a consistent local basis. Unwrap long curves by arc length or use seam placement and unique islands on faces, textiles and deforming surfaces. The repeat scheme intentionally overlaps and is unsuitable for unique light or detail bakes.

For a grid of `g` cells per side, cell width `p` and gutter `b` pixels, map local `u` to `(column + (b + u*(p-2*b))/p)/g` and likewise for `v`. Extend the edge colors through the gutter. Sample the smallest expected mip for bleed and inspect the atlas occupancy. [sections.py](../scripts/sections.py) provides `tile_uv` and `painted_material`, using deterministic coarse and fine noise, an optional chipped edge mask, array writes and a packed image. Its input triples are normalized sRGB for the generated byte image. Test a known swatch across the toolchain. Pack or save the actual pixels and confirm the image after reopening both files.

Adapt these treatments only when supported by the reference.

- Wood used long narrow noise blocks along the grain and short wavy dark cuts. Orient the UV along the plank. Cloth used broader low-contrast patches, separate torn profiles and stitches. Pumpkin ribs and feather facets used gradients along their form.
- Stylized metal used border chips, short slanted scratches and brighter bevel bands. For square rivets compute `max(abs(x),abs(y))` in local cell coordinates, offset a shadow mask and split rim brightness along a diagonal. Preserve relief at pivots. Replace painted lighting with aligned roughness, metal and normal responses for physically lit assets.
- For a lens, center the disk projection and shade by radius. Separate the emitting core from its housing. Check the base color with glow disabled. Emission in the studied GLBs does not guarantee an identical Studio result.

If an unsupported shader, sculpt or high-resolution kit needs transfer, duplicate the source. Finalize triangulation and unwrap a non-overlapping low mesh, choose margins by target resolution and create an active image target on every contributing material. For component colors and scalar masks the separate [sabre study](atelier.md) routes each signal through emission and bakes EMIT in Cycles. Its ORM red is constant, green stores roughness and blue metalness. For high-to-low normals use the correct active low mesh, tangent basis and a tested projection cage. Inspect missed rays and adjacent-part contamination. Restore original shaders, save and pack maps, relink the simplified material, then compare the actual export. The four model studies generated pixels directly. Baking is conditional.
