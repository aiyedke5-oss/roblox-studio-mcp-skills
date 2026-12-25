# From illustration to editable layers

## Separate the jobs

- Give scenery a non-interactive background layer behind safe controls. A full-bleed illustration may crop at the sides. Set the interactive ScreenGui to respect safe insets. Keep icons, action copy, values, selection marks and hit targets as separate named instances. Keep essential text out of generated art.
- Build a frame from a quiet body and, if justified, up to four anchored corner ornaments or a measured 9-slice. For a slice choose the stretchable center on the actual source, keep all curved ends outside it and verify that the smallest destination fits both margins. An atlas rectangle alone does not establish valid slice bounds.
- For a raised action, put a stationary darker base behind a lighter inset face. Keep the action label and icon on that face, align them optically, put the hover scale inside it, and compress the face on press. Give an inset selector a contrasting rim **and** a persistent shape or word. A successful activation must change the content.
- When painting a soft falloff, use a texture with transparent edges. A gradient on a rectangular surface is still a rectangle. Prevent visible boxes around free-floating artwork. Preserve a quiet center behind body copy. Keep foreground art above passive decoration and outside clipping ancestors when it deliberately breaks the silhouette.
- For paper or fabric use one subdued print layer per material, with padding near its border. Test a 2 × 2 repeat for seams. Use a single crop if edges fail to match. For studs see [tiling](../artwork.md). For pixel art, use `ImageLabel.ResampleMode = Enum.ResamplerMode.Pixelated` on sprites, inspect fractional UIScale and preserve integer pixel steps when practical.

## Keep the first frame usable

Compose the readable base first. Keep useful copy, stable hit areas and selection cues visible if an atlas never loads. For important cutouts, place a small, meaningful native emblem behind the art and switch it off only as the image appears. A client may request a short list of critical assets asynchronously. Bound the *UI wait*, handle failures, and ignore late completions after unmount. Recheck the current selection when a pending image arrives. Do not rely solely on `GetPropertyChangedSignal("IsLoaded")`. In a local Studio run the value changed without a callback. Recheck on preload completion or in a single bounded client task, then recheck on reveal if a hidden view was skipped. Verify the final image transparency, ancestor visibility and actual pixels. Keep full-bleed backgrounds in aspect-preserving crop mode with a tested focal area.

## Make real breakpoints

Measure the safe root after layout. Budget space for text, actual buttons, gutters and the most important art **before** deciding whether a wide composition fits. Choose a second structure when height or width fails. A uniformly scaled desktop panel on a short phone often makes every target too small.

Example calculation for a comparison screen with three controls, a summary and a preview. Use the project's own content widths. Return a decision without touching the tree.

```luau
local function arrangement(width: number, height: number, minimumLabel: number): string
    if width <= 0 or height <= 0 then
        return "Wait"
    end
    local rail = math.max(156, minimumLabel + 24)
    local sideBySide = 2 * 20 + rail + 16 + 240 + 16 + 200
    if height < 420 then
        return "Short"
    end
    if width >= sideBySide then
        return "Wide"
    end
    return "Stack"
end
return arrangement
```

- **Wide** — group choices, subject and outcome using shared alignments. Let generous art absorb surplus width. Cap reading line length.
- **Stack** — use a compact choice row with a touch-sized target per choice, a proportional subject and a reachable verb. Relocate or hide only nonessential embellishment. Verify the height budget with the longest name and a visible confirmation.
- **Short** — place a smaller illustration beside the action or keep the action pinned above the mobile controls while content scrolls. Never scale the entire view below readable type or usable buttons. Check the camera cutout, jump control and thumbstick separately.
- React to `AbsoluteSize` on the unscaled root and text preference changes. Change constraints, flow direction and spacing in one layout pass. Retain selection and pending state. Test the first and last item after returning from portrait.

## Motion should explain the change

| Input | Visual cause and effect | Failure recovery |
| --- | --- | --- |
| Hover or keyboard focus | Lift the face slightly or move a highlight along its rim. Keep a focus ring independently visible. | Clear hover on leave, lost focus and input switch. |
| Press | Sink only the face toward its base. Keep the hitbox stable. | Handle release outside, disable and cancel. Avoid moving layout-owned cells. |
| Select | Move one marker, change the illustration and resolve the new description together. Choose a motion direction that matches the relationship. | Cancel prior tweens, version delayed work and settle on the last input. |
| Confirm | Close the visual loop with a short consequence tied to the mechanic and a persistent written result. | Prevent duplicate effects, restore controls after errors and retain a usable way back. |

Use [interaction recipes](../interaction.md) for timings and cancellation. Keep a motion-free end state. A repeating animation must have a reason to continue, a visibility gate and a stop path. Test with successive activations and verification of the final state.
