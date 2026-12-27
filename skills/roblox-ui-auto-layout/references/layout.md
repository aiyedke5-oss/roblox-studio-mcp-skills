# Native layout decisions

Start with a small spacing scale taken from the current screen, a clear primary action, readable type roles and contrast for all states. Keep the project's colors and component language. Pair color with icon or text. Use supplied or licensed icons, or an actually available generation tool within scope. Label missing art. Never claim to have generated or uploaded an icon without a result.

## Size and placement

- Set ScreenGui.ScreenInsets deliberately for controls. Keep decorative full-bleed art on a separate non-interactive layer if needed. Check notches, top bar, thumbstick and jump regions. DisplayOrder orders screens, ZIndex orders descendants according to ZIndexBehavior. Test modal input blocking and restore selection when closing.
- Use UDim2 scale for proportions and offset for measured margins. Position is relative to the parent, AnchorPoint to the object. Verify AbsoluteSize and AbsolutePosition in PlayerGui after layout settles. UIScale affects the subtree. Avoid counting its effect twice when converting back to offsets.
- UIListLayout owns sibling flow. Flex can influence size as well as position. UIGridLayout owns cell size and placement. Animate an inner wrapper with TweenService instead of fighting either layout. Add UIPadding for edge space. Use UIAspectRatioConstraint on artwork and UISizeConstraint for usable limits. A hard minimum larger than the viewport still clips.
- Prefer wrapped text with AutomaticSize on the growth axis and a constrained opposite axis. Avoid circular parent/child automatic sizing. When TextScaled is appropriate, bound it with UITextSizeConstraint. Respect text size and reduced motion preferences. Use ScrollingFrame.AutomaticCanvasSize on one axis and zero the manual canvas on that axis when no minimum is needed.

| Screen | Layout and stress test |
| --- | --- |
| Main menu, settings | Vertical actions, separate labels and controls, long translated values and keyboard traversal |
| HUD, health, energy | Safe corner anchors, clamp fill ratio, zero maximum, respawn and mobile control clearance |
| Inventory, shop | Scrolling grid and separate detail area, empty, one, full and loading states |
| Quests | Growing rows, wrapped descriptions, pinned progress without clipping |
| Matchmaking, results | Explicit queued, canceled and error states, scrolling scoreboard and reachable exit |

## Derive the breakpoint

Before constraints, layout, rotation or UIScale, on one axis of parent length `P`, length is `L = P * Size.Scale + Size.Offset`. The leading edge relative to the parent is `P * Position.Scale + Position.Offset - AnchorPoint * L`. A centered card with size `(1, -32)`, position `(0.5, 0)` and anchor 0.5 keeps 16 pixels on each side. Clamp width before centering and recheck after scaling.

For usable width `W` after padding and scrollbar, gap `g` and minimum cell `m`, take `n = max(1, floor((W + g) / (m + g)))` columns. Distribute `floor((W - (n - 1) * g) / n)` pixels per cell. If one column cannot fit, switch to a compact row or a reachable scroller. Recompute on resolved size changes, viewport rotation, preference changes and content growth. Ignore zero-size bounds while mounting.

Use `CoreUISafeInsets` for interactive screens by default. Test camera cutouts and mobile controls separately. Honor `GuiService.PreferredTextSize` with reflow and wrapping. `TextScaled` bypasses automatic preferred-size scaling. Preserve an opaque fallback by multiplying a designed background transparency by `GuiService.PreferredTransparency` and refreshing on change. Check translations, numerals, line breaks and reading order on real strings.

## Grid module

Put FitGrid under a ScreenGui in StarterGui. A LocalScript calls the returned function with a ScrollingFrame and its child UIGridLayout, keeping the returned cleanup function. Optionally pass a single UIScale governing the scroller to `FitGrid(scroll, grid, scale)`. The helper divides measured width by Scale before writing local offsets. Omit it when unscaled. Keep other ancestor scales, horizontal padding and cell size constraints out of this calculation. Test scale 0.8, 1.15 and 1 in sequence. Verify the last column stays inside the scroller without changing the design-space column count. Apply margins outside the scroller. Use vertical scrolling, leave room for the scrollbar and set LayoutOrder on tiles. Invoke cleanup before rebinding or destroying. Tune minimum width, gap and row height for actual content.

Use GuiButton.Activated for primary actions. Provide hover, focused, pressed, disabled, loading, failure and retry states. Guard handlers against double activation. Set Selectable, initial focus and explicit neighbors where automatic navigation fails. Switch prompts with PreferredInput. Cancel obsolete tweens and disconnect events on unmount.

## Acceptance

Compare portrait and landscape phone where supported, tablet, desktop and wide screens. In each, inspect first/last tile, scrollbar endpoint, TextFits, wrapping, truncation, hit targets, keyboard overlays and modal focus. Double label length and increase text size. Verify each action once by touch, keyboard/mouse and gamepad when available. Compare repeated opens, respawn and resize for duplicate listeners. Record emulator vs hardware and unsupported orientations.
