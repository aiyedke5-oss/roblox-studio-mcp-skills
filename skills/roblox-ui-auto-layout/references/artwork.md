# Original icons and stud surfaces

## Plan the sheet

Inventory actions, rewards, items and meaningful states. Produce every needed symbol, without a fixed quota. Reuse images by purpose. Discover actual image-generation tools first. If available, generate an original set for the current art direction. Otherwise evaluate original geometric art, user-supplied files or licensed sources. Record missing art and retain readable labels. Avoid emoji substitutes and unlicensed copies.

Use a transparent PNG, one silhouette per cell, consistent light and keyline, matching negative space, no lettering and clear edge padding. Inspect alpha and small-size readability on both bright and patterned backgrounds. Measure actual crop rectangles. Apply `ImageRectOffset` and `ImageRectSize` per icon. Preview each crop with `ScaleType.Fit`. Store meaning, source, rights, verified ID, rectangle and verification scope centrally in [IconRegistry](../assets/templates/IconRegistry.luau). Check source hashes and existing IDs before uploading.

## Upload and verify

1. Separate local creation, upload and experience access. Check target owner, license, approval and current tool schema. Never publish the place or expand sharing as a side effect.
2. In the observed Studio MCP schema, `store_image` takes `filePath` (absolute local PNG or JPEG up to 5 MB) and returns an `IMAGEID_` URI for compatible tools. It does not issue a Roblox asset ID. `upload_image` takes `imagePaths` (reachable HTTP or HTTPS URLs) and returns a URL-to-content-ID map. Both require `studio_id`. Prefer Asset Manager import for local files when no approved URL is available. Never expose a working directory, credentials or unrelated files.
3. Match each returned ID to the source. Check image type, moderation status and target experience permissions in Creator Hub where available. Retain the checks separately. A successful upload or local preview cannot establish availability to other experiences.
4. Apply to real `ImageLabel` or `ImageButton` instances. Preload only critical representatives, bound the wait and keep labels functional on failure. Verify [readiness and the visible handoff](visual-style/construction.md) and inspect an actual Play frame. On missing art check the ID, crop, access, moderation and loading diagnostics before any replacement. Report unknown states explicitly.

## Stud material

Use a single passive `ImageLabel` per surface. Center one original raised dot on transparent padding. Keep opposite edges seamless. Set `BackgroundTransparency = 1`, `Active = false`, `Selectable = false` and a lower `ZIndex` than copy and controls. Use `ScaleType.Tile` and `TileSize = UDim2.fromOffset(32, 32)` as a starting pitch. Tint a neutral source with `ImageColor3`. Raise `ImageTransparency` until the pattern recedes. Inset from rounded corners or match the rounding on the image. Check partial tiles, zoom and edges at several sizes. Use a separate licensed 9-slice frame with `ScaleType.Slice` and `SliceCenter` for fixed ornamental borders. Avoid per-dot instances. `SurfaceType.Studs` describes 3D surfaces.

## Sunfin source files

[Atlas.png](../assets/sunfin/Atlas.png) contains nine original icons in a 672 × 672 sheet. [Stud.png](../assets/sunfin/Stud.png) is one 96 × 96 tile. Both were generated with transparent backgrounds and downsampled with alpha. The example IDs loaded locally in Studio. Creator Hub showed Restricted on both. Use authorized copies in your own experience and record the new IDs. A moderation verdict was unavailable. These repository files are offered under MIT. Roblox asset access is separate. No third-party texture was imported.

<details>
<summary>Original generation prompts</summary>

**Atlas**

Create a production-ready square game UI sprite atlas, transparent PNG. EXACTLY nine original individual icons aligned precisely in a 3 by 3 square grid with invisible cells. Each icon fully within its own equal square cell at (1/6,1/6), (1/2,1/6), (5/6,1/6) and so on. All occupy about 74% of their cell width or height, no elements touching, generous TRANSPARENT margins including on the outside, no visible grid, no squares, no badges, no background. No writing or letters or numbers at all. Consistent polished hand-drawn beach adventure simulator icon set, chunky readable silhouettes at 36px, thick uniform deep petrol-blue outer keyline, saturated colors, very clean simple shapes and crisp vector-like cartoon cel shading with bright upper-left highlights and a single lower-right shadow tone, no cast shadows. Premium collectible toy feel. Top row left to right: a charming tiny sand island with leaning green palm tree and turquoise water, a single thick bright gold coin embossed with a star, a blue-gray settings cog wheel with a circular open center. Middle row left to right: a tiny beach kiosk shop with coral red and white striped awning and golden shop counter, an orange hiking backpack with turquoise pocket and top handle, a lime green right-facing rounded triangular play arrow. Bottom row left to right: a single coral-pink and cream diagonally striped surfboard tilted to the right with a small turquoise fin, a yellow-orange inflatable duck swim ring with a cute duck head, a bright aqua glass snorkel mask with blue frame and a coral breathing tube. One iconic object per cell, equally scaled and optically centered, precisely arranged.

**Tile**

Square transparent PNG game texture tile asset. EXACTLY ONE small raised round plastic toy construction stud seen straight from the top in orthographic view. A smooth perfectly circular puck centered exactly in the square with diameter about 60% of image width. Plain flat top, white pearl face, simple bright white beveled highlight on the top-left rim and a crisp clearly visible darker desaturated blue-teal shallow extrusion on the bottom-right rim. Very simple sharp graphic, no outlines, color-neutral for tinting. Fully transparent empty padding all the way around it to each edge so it can tile seamlessly as a repeating pattern over any background. No visible plate, no base plane, no text, no logos, no other studs, no drop shadow beyond the rim. No extra shapes or decoration.

</details>
