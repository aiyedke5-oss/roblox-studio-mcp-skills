# Client module contracts

Copy only the selected ModuleScripts and dependencies into a named folder in ReplicatedStorage. Preserve the filenames without extensions as sibling names. A single LocalScript in StarterPlayerScripts can bind a persistent ScreenGui. For a resetting screen, rebind the new clone and dispose the old scope. Bound waits for dependencies, check classes, and abort that mount on missing or ambiguous children. Never place secrets here.

Examples assume required modules in locals with matching names and existing typed view references. Each row gives an invocation and a focused test.

| Module | Requires | Use and check |
| --- | --- | --- |
| [Theme](../assets/templates/Theme.luau) | None | `label.TextColor3 = Theme.TextColor`. Check contrast on disabled and textured surfaces. Edit the source to change frozen values. |
| [IconRegistry](../assets/templates/IconRegistry.luau) | Sunfin images or your approved replacements | `IconRegistry.apply(view, "Coin")`. Verify the crop and load separately. Unknown keys clear the image and return false. Test `"Stud"` with a positive third argument for pitch. |
| [ConnectionCleanup](../assets/templates/ConnectionCleanup.luau) | None | `local s = ConnectionCleanup(screen)`. Register connections with `s.watch` and synchronous functions with `s.add`. Dispose twice and check zero callbacks. Guard delayed work with `s.alive()`. |
| [ButtonAnimator](../assets/templates/ButtonAnimator.luau) | Theme, ConnectionCleanup | `local stop, refresh = ButtonAnimator(button, button.Face.Motion, reduce)`. Center Face with an inner UIScale. Bind twice and test release outside, selection and disable. Dispose explicitly. |
| [PanelAnimator](../assets/templates/PanelAnimator.luau) | Theme, ConnectionCleanup | `local set, stop = PanelAnimator(group, reduce)`. Start a centered CanvasGroup at its open coordinate. Reverse `set(true)` with `set(false)`. Check the Transition attribute. Use `set(true, true)` to settle instantly. |
| [ModalController](../assets/templates/ModalController.luau) | ConnectionCleanup | `local focus, stop = ModalController(panel, closeButton, close)`. Show before `focus(true)`. Restore background before `focus(false)`. Test gamepad B, typing and prior selection removal. |
| [NotificationController](../assets/templates/NotificationController.luau) | Theme, ConnectionCleanup | `local show, stop = NotificationController(label, reduce)`. Replace a success with `show("Try again", Theme.TextColor, true)`. Check the last message remains legible. |
| [AssetPreloader](../assets/templates/AssetPreloader.luau) | None | `local cancel = AssetPreloader({logo, tile}, 3, report)`. Pass image instances. In `report` handle each ID's status. Test duplicates, failure and timeout. Cancel suppresses delivery while Roblox may finish fetching. |
| [ResponsiveLayout](../assets/templates/ResponsiveLayout.luau) | None | `local m = ResponsiveLayout(w, h, large)` for three cards. Skip zero bounds. When `m.useScroll`, apply a scale floor of 0.82 and provide scroll extent. Rotate and check the last button. |
| [FitGrid](../assets/templates/FitGrid.luau) | None | `local stop = FitGrid(scroll, grid)`. Verify content growth and a narrow last row using the [grid constraints](layout.md). |
| [UILayoutValidator](../assets/templates/UILayoutValidator.luau) | None | `local report = UILayoutValidator(screen, 44)`. Inject a small overlapping button and overflowing text. Read warnings and counts. Pairwise bounds checks are for settled, unrotated test screens. Check clipping and scroll limits visually. |

In the examples `reduce` is an optional function returning a local boolean preference. Run `refresh()` or settle existing transitions when it changes. Each `stop` is a disposer. Register it at mount. Leave primary action ownership with the caller.

```luau
local function bindAction(folder: any, button: any, activate: () -> ())
    local scope = require(folder.ConnectionCleanup)(button)
    local stop = require(folder.ButtonAnimator)(button, button.Face.Motion)
    scope.add(stop)
    scope.watch(button.Activated:Connect(function()
        if button.Interactable and button.Active then
            activate()
        end
    end))
    return scope.dispose
end
return bindAction
```

Call the returned disposer before repeating this whole binding. Animator rebinding replaces motion listeners only.
