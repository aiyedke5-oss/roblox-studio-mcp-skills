# Artwork

Identify the artwork needed across all controls, catalog entries, states and effects. Include small badges, locks, currencies, textures and independently moving layers when applicable. For large catalogs track keys against the actual data.

For [classic simulator screens](classic.md), plan the feature illustration, subject or resource icons, comparison arrow and illustrated actions where relevant. A matching pair can reuse one illustration. Check the intended art list against the screenshot as well as loaded images. An absent ImageLabel will never appear in an unloaded-image report.

Reuse authorized project art when it fits. Choose Image Generation for missing bespoke icons, illustrations, items, textures or decoration when beneficial. Match the game and chosen composition. Never imitate complex artwork with emoji, text or geometric parts. Avoid unrelated or unauthorized art. Simple native marks and shapes are appropriate for intentional graphic design. Keep full-screen images out of the functional UI.

Keep style, lighting, silhouette readability and edge treatment coherent across calls. Produce high-resolution masters and true transparency where needed. Use additional calls or batches as required. A sheet is suitable only when every cell retains sufficient detail and padding. Inspect each crop and regenerate weak or missing entries.

There is no fixed image count or call budget imposed by this skill. Count distinct needs, reuse intentional repeats and avoid filler. Never stop at a representative subset. Check every required key against a loaded and correct image in the relevant state, including off-screen items. Keep functional data and hit targets native.

If generation is unavailable or a limit interrupts work, tell the user promptly. Record what is complete and what remains. Preserve finished assets, continue independent work and resume missing items when possible. Never silently lower quality, substitute glyphs or declare incomplete work finished. Track generation and Roblox import separately.


## From concept to a loaded icon

1. Name each semantic role, state, target pixel size and movement. Compare the silhouette without its caption. A fast-forward sign communicates skipping more clearly than a ticket unless a ticket is actually spent.
2. Give the generator a short art brief with subject, pose, lighting, edge treatment, background and exclusions. Separate a complex focal illustration from small related sets. For sheets specify row order, centers, transparent gutters and no captions. Treat the returned dimensions and alpha as unknown until inspected.
3. Preserve masters. Inspect the nontransparent bounds, including faint edge pixels, before exporting padded cells. Regenerate contaminated backgrounds. Prefer separate images with ScaleType.Fit when gutters are unreliable. If using an atlas, derive rectangles from measured source and imported dimensions as described in [quality](quality.md). Inspect the entire set after texture filtering at the smallest target.
4. Map symbolic keys to project assets. Check expected key → returned URI → visible instance → correct rendered content. Watch for swapped batch results, missing permissions, squashed art, clipped wings and unwanted matte. Retest replacements during rotation and hover. Keep the upload transport separate from the runtime UI.

## Map a resized atlas cell

Use measured dimensions. This synthetic example maps a rectangular cell from a 1200 × 800 master into a 900 × 400 import. The expected offset is (306, 10) and the size is (288, 180). The inset excludes neighboring art.

```luau
local function makeSlot(Surface, host, uri)
    local v = Vector2.new
    local spec = Surface.atlas(uri, v(1200, 800), v(900, 400), v(408, 20), v(384, 360))
    local icon = Surface.icon(host, "Reward", spec, 60, 60, 96, 96, 5)
    icon:SetAttribute("RequiredImage", true)
    return icon
end
```

Check the first and last cells in Play. If the source art crosses a gutter, correct the export or separate the files. Boundary rounding cannot recover missing pixels. See [image diagnostics](quality.md).
