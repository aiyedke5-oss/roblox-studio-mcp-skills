# Reproducible probes

## When input dispatch returns success but the view did not change

1. Record the current device, orientation, resolution, density, quality and toolbar state. Where available load rbx-device-simulator-lua and re-read available presets. Read StarterGui.ScreenOrientation before switching. Preserve the first phone orientation before changing it. Use the Client model during Play.
2. Wait for layout and tweens to settle. Capture the focused viewport, target AbsolutePosition, AbsoluteSize, ScreenInsets, active scrolling offsets, SelectedObject and a server value if relevant. Check duplicate instances, visibility, Interactable and covering controls.
3. Try one action by verified instance path. Assert a state change in the application. For an isolated fixture only, temporarily observe the input position and Activated count on that control. Compare input and button center in the same coordinate space. Viewport pixels, image pixels and safe-area coordinates can differ.
4. On a mismatch send a measured viewport point and observe the target again. Re-measure after every resize. Never hardcode a toolbar offset. In one portrait run the event arrived at y=330 for a control centered near y=392. A measured viewport point reached y=388 and changed the value. A tool acknowledgment alone would have concealed the miss.
5. Repeat rapidly, drag outside before release, cancel, close and reopen. Check exactly one selected item, wallet change, sound or animation as appropriate. Remove probes, restore orientation while a phone or tablet is active, restore the original device or stop simulation and verify the settings after Stop.

## Narrow an intermittent failure

Set a local maximum wait and attempt count. Use an action ID to correlate client intent, server decision and UI acknowledgment. When a single callback runs twice inspect duplicate Starter clones, respawn bindings and still-live signal connections before introducing a debounce.

Use the available rbx-debug instructions for precise breakpoints. Pause only a test you own and remove breakpoints you added. Preserve timing evidence because pausing changes races. For load-related failures use rbx-network-simulator only when available, snapshot settings, vary one parameter and restore even on failure. Recheck an unaffected case and the original action on a fresh run. If the authored source changed concurrently, stop the edit and reconcile.
