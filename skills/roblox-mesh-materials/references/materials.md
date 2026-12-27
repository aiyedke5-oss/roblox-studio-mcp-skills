# Author and diagnose surfaces

## Choose the projection

- **Unique painted mesh**. Use a single material and one UV set per mesh. Place a `SurfaceAppearance` under the MeshPart. Its maps take precedence over `TextureID` and the visual maps of a MaterialVariant. The variant's physical properties can still matter. Use a basic texture alone for simple color art.
- **Tileable wall, rock or ground**. Create a named `MaterialVariant` in `MaterialService`. Choose its base material deliberately, match the part's material and variant name, and tune `StudsPerTile` on a measured patch. Inspect friction, density and elasticity on moving parts. Avoid a global material override when only a few parts should change. Renaming a variant can break existing references.
- **Atlas or trim sheet**. Use consistent texel density, separate island borders and gutters with dilated edge colors. Keep UVs within the unit square and overlap only intentional repeats. Reserve enough gutter for the smallest retained mip. Compare checker squares on flat and curved regions, then view the reduced atlas to find bleeding. Use a shared trim strip for repeating wall bands and separate islands for unique markings.

## Produce original artwork

1. Derive a material brief from the game's art direction, lighting and size on screen. With image generation available, request **one original albedo**. For example, “Square seamless terracotta slip, mostly ochre with irregular pale mineral flecks, flat diffuse color, orthographic surface sample, no shadows, highlights, seams, text or borders.” Keep the source and record rights and intended use. Request transparent PNG for a cutout and inspect the actual alpha channel.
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

Place Glaze alongside MeshPreview and Lathe. On a fresh preview call `local release = glaze(preview.part, Color3.fromHex("008E89"), 12)` before parenting. Here glaze is the return value of require on Glaze. Use 3–20 whole repeats across the side strip. One mask drives metallic trim, roughness and base color. A tangent normal adds relief. The solid top cap has a painted inset.

Check all four Content objects and inspect the seam under grazing light. Four 512² RGBA buffers take 4 MiB per pass before engine copies. The generator yields. Keep a current request token, clean up on failure and call release before preview.destroy on cancellation. Local object content has no permanent asset ID. Check permission, replication and published rendering separately.
