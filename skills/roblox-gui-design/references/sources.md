# Interface references

The original review used Creator Hub and Studio 0.751.0.7511605 on 2026-12-27. The implementation notes below refer to the subsequent GUI helper revision on main. The classic palette, measurements and animation timings are art direction choices.

- [UI animation](https://create.roblox.com/docs/ui/animation), [TweenBase](https://create.roblox.com/docs/reference/engine/classes/TweenBase) and [buttons](https://create.roblox.com/docs/ui/buttons) cover easing, cancellation and Activated. Recheck the completion state and current owner before any callback.
- [Size modifiers](https://create.roblox.com/docs/ui/size-modifiers), [appearance modifiers](https://create.roblox.com/docs/ui/appearance-modifiers) and [ImageLabel](https://create.roblox.com/docs/reference/engine/classes/ImageLabel) cover scale, gradients, strokes, tiling and cropping. Check the shipped stud sheet visually on the current client.
- [Gamepad](https://create.roblox.com/docs/input/gamepad), [accessibility](https://create.roblox.com/docs/production/publishing/accessibility), [testing modes](https://create.roblox.com/docs/studio/testing-modes) and [asset privacy](https://create.roblox.com/docs/projects/assets/privacy) distinguish simulated layout, real input, reduced motion and image authorization.

## Verification map

| Question | Evidence and limit |
|---|---|
| Will an interrupted transition trigger a result? | Compare [TweenBase.Completed](https://create.roblox.com/docs/reference/engine/classes/TweenBase#Completed) with the owner and playback checks in [Motion](../assets/templates/Motion.luau). Only the model can confirm a transaction. |
| Which input performed an action? | Use [GuiButton.Activated](https://create.roblox.com/docs/reference/engine/classes/GuiButton#Activated) and inspect the [selection bindings](../assets/templates/Selection.luau). Validate real focus changes separately. |
| Is a crop correct? | Compare [ImageLabel](https://create.roblox.com/docs/reference/engine/classes/ImageLabel) pixel coordinates with [Surface.atlas](../assets/templates/Surface.luau). A loaded image may still contain the wrong cell. |
| What changes during reduced motion? | Consult [GuiService](https://create.roblox.com/docs/reference/engine/classes/GuiService#ReducedMotionEnabled) and the [effects implementation](../assets/templates/Effects.luau). Test before entry and while moving. |

The [field observations](field-notes.md) cover earlier client previews. The installed-bundle regression uses simulated engine objects. For a release, record the actual Studio build, viewport, input and observed result using the [review procedure](quality.md).
