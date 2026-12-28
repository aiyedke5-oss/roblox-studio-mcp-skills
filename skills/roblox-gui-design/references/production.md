# From a brief to a tested screen

## Decide what should survive a change of skin

Play or inspect the surrounding loop. Write the viewer's immediate question, available attention, input method and failure cost. Inventory content length, authoritative fields, event sources, unavailable states and restore behavior. Inspect siblings for existing tokens, panel routing, localization and focus. Distinguish art the user likes from the feature being replaced.

Read references at thumbnail size for silhouette and priority, then at playing size for relative widths, repeated gaps, baselines, inset edges and text/art overlap. Separate task structure from decoration. Keep a relationship such as paired values, then decide whether the illustrated arrow, numbers or a delta should carry it. Treat text in a screenshot as sample content. Never infer an actual price, balance, wipe rule or entitlement.

Choose a few roles for type, spacing, surfaces, emphasis and feedback. Use the game's language and reading direction. Size type against the longest real label and the distance to the screen. Give the most important action contrast and quiet space. Use text, position or shape as a second cue for color. Decide where motion would distract. These are questions to test, not genre presets.

| Situation | Transfer decision | Failure to catch |
|---|---|---|
| FPS or racing while moving | Reserve the aim point or road. Anchor stable-width ammo or split times near an existing sightline. | Numbers shift on digit changes or a flash covers the target. |
| RPG or strategy comparison | Align units and values. Keep selection and costs visible while browsing. | Switching tabs loses context or truncates a penalty. |
| Horror or survival | Test contrast against actual lighting. Use restrained feedback and a durable status cue. | An ambient effect resembles an alarm or hides danger. |
| Roleplay or social interaction | Preserve faces, chat and mobile controls. Make reversible choices easy to dismiss. | A modal steals typing focus or blocks movement after closing. |
| Anime combat | Reserve the strongest accent for a confirmed hit or ultimate. | Stacked effects obscure cooldowns or imply a rejected hit. |

For another genre, repeat the same decision from observable constraints. A comedic horror lobby and a stealth encounter may need different intensity in the same experience.

## Choose the working surface

- Start in Studio for a scoped repair, live HUD or clear reference. Use a disposable preview for uncertain layout. Keep target names, handlers and unrelated screens intact.
- Use Figma when a source file exists, the user requests it or coordinating variants would save rework. Confirm access, inspect the actual frame, component variants, tokens and resizing rules. Map auto-layout axes to native lists or grids, padding to UIPadding, pins to anchors and constraints, and variants to one state renderer. Preserve semantic groups. Export approved decorative layers independently. Compare a matching viewport and state in Studio, then adjust for font metrics, strokes and safe insets. A flattened mockup cannot provide input or localization.
- Use [custom art](assets.md) for identity, recognizable objects and hard-to-draw details. Use native elements for editable information, simple marks and hit areas. Load only the tools that change the result.

## Wire one complete path

Start from the existing controller. A useful hierarchy when starting fresh is ScreenGui → safe content root → fitted container → moving panel → layout slots → control → visual children. Keep runtime behavior in a client controller and shared content in a model or ModuleScript. Bind the PlayerGui instance once. Keep the template editable in StarterGui. Separate press, entrance and fit scales on different ancestors. Give a decorative overlay no competing input handler.

Render one accepted snapshot into all dependent views. A content selection updates the selected control, title, image, detail and action together. Use stable IDs across list reordering. Resolve empty, loading, locked, available, pending, accepted and failed states where relevant. Disable repeat submissions until the real response. The server owns currency, time, claims and purchases. An animation finishing cannot establish success.

This example adapts the observed progress/label relationship to the bundled [Motion helper](modules.md). The caller supplies localized strings, a state reader and an owned button with a Press UIScale. The request adapter synchronously sets pending before yielding, publishes the new snapshot and handles rejection. Call the returned cleanup on unmount.

```luau
local function mount(view, model, Motion)
    local function canAct()
        local state = model:read()
        return state.ready and not state.pending
    end

    local function render()
        local state = model:read()
        view.Amount.Text = state.amountText
        view.Action.Caption.Text = state.actionText
        view.Status.Text = state.statusText
        view.Action.Selectable = canAct()
        Motion.progress(view.Fill, state.value, state.goal, state.instant and 0 or 0.32)
    end

    local unbind = Motion.bind(view.Action, function()
        if canAct() then
            model:request()
        end
    end, { enabled = canAct })
    local changed = model.Changed:Connect(render)
    render()
    return function()
        changed:Disconnect()
        unbind()
        local state = model:read()
        Motion.progress(view.Fill, state.value, state.goal, 0)
    end
end
```

Keep the amount over the full track as a sibling of the fill. On missing or zero goals show an explicit unavailable label. Recompute from accepted state after a rejection, reconnect or goal change. Keep preview state in a separate adapter. Test with deterministic partial, full and reset snapshots.

## Bind a formatted counter once

For a separate animated tally, inject a localized formatter and the accepted snapshot. Keep its pulse on a dedicated scale. A recycled row must release its old value listener before adopting the next record.

```luau
local function mountTally(Motion, label, pulseScale, model, format)
    local update, dispose = Motion.counter(label, model:read().value, format)
    local rest = pulseScale.Scale
    local link = model.Changed:Connect(function()
        update(model:read().value, function()
            Motion.pulse(pulseScale, rest)
        end)
    end)
    return function()
        link:Disconnect()
        dispose()
        Motion.cancel(pulseScale)
        if pulseScale.Parent then
            pulseScale.Scale = rest
        end
    end
end
```

Keep irreversible decisions tied to the accepted value even while the text is interpolating.

## Own interruptions

A short notice can expire after another result arrives. Give each mounted screen its own invalidation function. Call it on close, replacement and disposal. Keep persistent errors visible until resolved.

```luau
local function notices(label)
    local revision = 0
    local function clear()
        revision += 1
        label.Visible = false
    end
    local function show(text, seconds)
        revision += 1
        local mine = revision
        label.Text = text
        label.Visible = true
        task.delay(seconds, function()
            if revision == mine and label.Parent then
                clear()
            end
        end)
    end
    return show, clear
end
```

Track stop functions for effects and input separately. Cancel old work before replay. Give transient art a short lifetime and bound simultaneous bursts. Defer hidden pages, reuse rows and pause decorative loops when hidden. Measure descendants, active connections and frame cost before and after repeated openings. Prefer a seamless tile for a repeated pattern if the instance cost matters.

## Reflow by task

Measure the inset-safe parent on entry and resize. Uniform scaling is a first fit. Switch layouts when the longest label, gesture area or art no longer fits comfortably. Collapse a version rail into a horizontal selector, stack comparison pairs keeping each unit together, or move a featured card into the flow. Preserve the selected ID and keep the action reachable. Use a scrolling body with a stable header when vertical space runs out. Test the last row, keyboard overlap, rotation mid-transition and rapid tap followed by scrolling. Follow the [Play review](quality.md) before sign-off.
