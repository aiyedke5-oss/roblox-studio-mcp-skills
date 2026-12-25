# Inspect the result

1. Check the current Studio tool schema and target. Capture a before frame if the surface already exists. In Edit inspect editable children, paths and layering. Record `ScreenInsets`, clipping ancestors and display order. Check the proposed changes against a saved before-state.
2. In Play select the Client. After layout settles, run [UILayoutValidator](../assets/templates/UILayoutValidator.luau) once on the visible screen. Inspect warnings in context. Use `screen_capture` if exposed and review the actual pixels. Compare contrast, silhouette, gutters, texture seams, alignment, world coverage, folded text, icon loading, target spacing and top bar or joystick overlap. A rectangle scan misses several of these.
3. Rotate phone both ways where supported, switch to tablet and desktop, resize live, double a label and test larger type, reduced motion and opaque surfaces. Reach the last scrolled item. Check the on-screen keyboard, pointer exit during press, gamepad selection return, touch and blocked background input. Record actual hardware separately.
4. Reverse a transition mid-flight, repeat shop and inventory cycles, double-click a buy, simulate empty, rejected and delayed replies in a disposable fixture. Compare client result with server state. Count active bindings via a callback probe, then dispose and expect zero. Respawn and check a single controller per intended lifetime.
5. Stop only a test you started. Verify Edit templates remain, runtime state is gone and no probe remains. Restore device simulation. Capture the corrected frame. If a tool, image or device is unavailable, report that check as unverified.

### A simulated tap missed

Before changing the layout, compare the button center in GUI space with the actual client input. In a local fixture briefly record `UserInputService.InputBegan` and the intended button's `Activated`. Keep only pointer positions and input type for the test, disconnect immediately, and check for an overlay or disabled button. A simulator can translate coordinates across safe areas. Confirm the displacement with a second point, correct the *test input* and remeasure on rotation. Avoid copying a device-specific offset into the GUI. Verify the resulting state. A successful input-tool call alone does not prove activation.

Run the [visual review](visual-style/review.md) on actual captures. Report the viewport, input method, screenshot, measured result, server outcome and any untested condition. Compare a small task with and without the skill on the same fixture before attributing gains to the skill.
