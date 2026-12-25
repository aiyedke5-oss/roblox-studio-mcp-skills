# Motion, navigation and feedback

## One activation, one result

Use `GuiButton.Activated` for the action. Use input events only to preview press, hover and focus. Keep a stable hit box with a centered inner face. Release on matching input end even off-target, lost window focus, input switch or disable. Set `Interactable` and `Selectable` with availability. Keep hover optional. On `PreferredInput` changes switch prompts and update focus.

- Mouse and keyboard — keep a keyboard path via the game's existing action bindings. Ignore processed input and typing. Provide a visible Close. Respect Roblox's reserved Escape and system menu. Route an available Back binding through the same close action. Leave CoreGui intact.
- Gamepad — set `Selectable`, repair directional `NextSelection…` links, use a visible selection indicator and pick a valid `GuiService.SelectedObject` when opening. Constrain navigation to a modal with a selection group and stopped edges. Block underlying clicks separately, restore valid prior focus on close and test switching devices mid-panel.
- Touch — space actual targets apart, verify finger-sized hits and reserve both lower control regions. Start around 44 logical pixels, then measure. Scroll focused fields above the on-screen keyboard and check the submit action after rotation.

## Transitions

Build `TweenInfo.new(seconds, style, direction)`, then `TweenService:Create(instance, info, goals)`. From the current value ease out on entry and shorten the return trip. Track the live tween per property group. Disconnect its completion handler before `Cancel()`, destroy it and discard stale completions. Commit only the current target on `Enum.PlaybackState.Completed`. Dispose all listeners on removal or explicit rebind.

| Cue | Starting time | Property and stopping rule |
| --- | --- | --- |
| Press and release | 70–120 ms press | Inner `UIScale` near 0.96, then return to hover, selection or base |
| Hover and exit | 100–180 ms | Subtle scale or tint. Check neighboring bounds. Clear pressed state on disable |
| Menu open or close | 180–320 ms | Closed → Opening → Open → Closing → Closed. Reverse from current position, fade group and slide a short distance or scale an inner wrapper. Hide only on completed close |
| Confirmed reward | 300–700 ms | One short highlight with a readable persistent result. Replace or coalesce repeated rewards |

These are design choices. With `GuiService.ReducedMotionEnabled` or a local override, immediately settle, retain text and focus and remove scale travel. Never tween layout-managed geometry. Keep error text still and explain how to recover.

## Data and sound

- Show loading while fetching. Distinguish an empty bag from a failed fetch. Lock a pending action locally, correlate the response and show the confirmed result. After timeout refresh authoritative state before any retry. Reject invalid inputs and repeated grants server-side.
- Animate only the displayed balance toward the latest confirmed value. Clamp XP fractions, guard zero maximum and resync at level changes. Announce rank, quest and item rewards once per confirmed change. Highlight the selected slot independently of hover. Drive cooldown fill from the authoritative end time and cancel stale visuals.
- When appropriate, play a short, quiet, licensed click, menu, confirmation, reward or error cue locally via `SoundService:PlayLocalSound`. Honor mute and mix levels. Rate-limit repeats, skip hover noise and keep a visual equivalent. Omit missing sounds.
