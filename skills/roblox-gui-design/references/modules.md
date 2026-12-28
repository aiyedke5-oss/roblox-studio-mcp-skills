# Interaction helpers

Choose the relevant bindings for each control and state change. Verify the visible result in Play.

| When relevant | Binding and visible result |
|---|---|
| Open, close or replace content | Call `Motion.window` on the window and `Motion.stagger` on separate entry scales in reading order. Stop pending entrances before replay. |
| Hover, press and release | Wire `Motion.bind` once. Use its paint callback with `Motion.to` on an independent child for icon or face travel. Restore on release or cancellation. |
| Pointer travel | Attach `Motion.follow` to a decorative child distinct from the press transform. Retain press feedback on touch. |
| Selection or status change | Drive `Motion.to` or `Motion.pop` from the state update. Restore the previous item and persist the new visual state after the effect. |
| Value or progress change | Invoke the updater returned by `Motion.counter` and call `Motion.progress` from the same data change where both exist. |
| Confirmation, denial or navigation | Use a targeted pulse or `Effects.reward` on confirmed success, a distinct local response for denial, or the `Effects.pager` callback for page changes. |

For lively motion implement the applicable responses together. Hover and window animation alone are insufficient. Give icons independent movement, controls a tactile release, grouped content a staged entry and meaningful state changes a clear response. Prioritize the main event and avoid competing loops. Adapt to [motion intensity](motion.md). Skip irrelevant effects and avoid adding UI just to animate it.

## Wiring

Require only the ModuleScripts needed by the controller. Keep responsive transforms, motion and input bindings separate. Bind once per control. For an isolated Play client preview use [bundle.py](../scripts/bundle.py) with your own entry file and an unused output path outside the skill. It exposes Surface, Motion, Effects and Selection as locals. For a smaller entry pass `--module Surface --module Selection` after the output path. Include every module referenced by your entry. The tool refuses unknown names and existing outputs.

## [Surface](../assets/templates/Surface.luau)

For the optional [illustrated treatment](classic.md), try the local style below. The plate palettes are starting points ordered top, middle, bottom, heel, rim. Adapt them to the game.

```luau
local S = Surface.withStyle({ classic = true })
local header = { "87DCED", "62B1D3", "3685C9", "104E96", "B9F8FF" }
local stat = { "77E3D4", "58AFBA", "438CC4", "154B93", "91FFF7" }
local primary = { "D6F780", "A4CD52", "72AD31", "367D0B", "E6FF93" }
local secondary = { "C198EB", "C580CA", "E47EAC", "892D83", "FFD7FA" }
local close = { "FF9285", "FA484A", "E31B2D", "8D111D", "FFB3A1" }
```

`S.plate(host, primary)` gives a square face, 4-unit outline, 2-unit rim, 6-unit lower edge and 28-unit stud pitch on fixed short faces. A tall or scale-sized face needs a suitable custom tile or explicit texture layout. Use `false` for a clean plate's pitch or `studs = false` in the style to disable plate textures throughout. Use radius 0 for structural frames. The classic text default is Montserrat Black with a dark outline. Keep the glyph joins round and the rectangular joins sharp. See Roblox's [appearance modifiers](https://create.roblox.com/docs/ui/appearance-modifiers) and [Font](https://create.roblox.com/docs/reference/engine/datatypes/Font).

For other directions use `local S = Surface.withStyle({ink=outlineHex, shadow=castHex, font=chosenEnumFont, well=threeHexStops, lining=edgeHex})`. Each field is optional and can override the classic preset too. Supply `fontFace` for a Font value or `font` for an Enum.Font. For a custom stud tile supply tile as the project image URI plus columns and rows. Set badgePitch and badgeRadius only if relevant. Use Sibling ZIndex. All hex strings omit #. Units are unscaled. Outside classic mode, omit pitch to skip grain. A positive pitch uses the new tile or the native strip on short faces up to eight pitches high. Check seams after resize.

| Call | Contract |
|---|---|
| S.box(parent,name,x,y,w,h,z,color?,radius?,line?,weight?) | Transparent if color omitted. S.center(frame,x,y) centers it. |
| S.button(parent,name,cx,cy,w,h,z) | Transparent TextButton with Press scale. Add a plate and visible children. |
| S.plate(host,palette,radius?,depth?,pitch?,studTransparency?,outerWeight?) | Returns Face. Shadow, Heel, Face sit at 1, 2, 3. Put art at 5+ and text above. Use once per host. |
| S.text(parent,name,text,x,y,w,h,size,z,color?,alignment?,stroke?) | Uses the chosen font. Pass Enum.TextXAlignment.Left for left alignment. Set TextWrapped for body text. |
| S.well(parent,name,x,y,w,h,z,radius?,line?) | Inset tray with custom floor and inner lining. |
| S.atlas(image,source,uploaded,offset,size) | Pass the URI and four Vector2 values in pixels. Returns an icon spec. Rounds both mapped edges, rejects out-of-bounds or collapsed cells and preserves shared boundaries. |
| S.icon(parent,name,spec,cx,cy,w,h,z) | spec is a new feature URI or {image=uri,offset=Vector2,size=Vector2,mode=Enum.ScaleType.Fit}. S.art adds a cast and returns foreground at z+1. |
| S.badge(parent,name,cx,cy,w,h,palette,text,size,z) | Returns a plate with Value and Bounce children. |
| S.scale(node,name?,initial?) | Defaults to Bounce and 1. Use one UIScale per layer. |
| S.studs(node,radius,pitch,transparency), S.squareStuds(inset), S.stripStuds(face,radius,pitch,transparency), S.gloss(face,radius,transparency) | Material overlays. Pass false for the plate pitch before adding studs manually. |
| S.gradient(node,top,mid,bottom,rotation?), S.fade(node,points,rotation?) | Apply one gradient per node. Supply three hex colors or a list of {time,transparency} pairs spanning 0 to 1. |

## [Motion](../assets/templates/Motion.luau) and [Effects](../assets/templates/Effects.luau)

- `Motion.bind(button,activate,{enabled=fn,rest=fn,paint=fn,hint=fn})` requires a child UIScale named Press and returns an idempotent disconnect function. Disabling cancels the held state. Dispose before rebinding to reset scale and hints. Optional hoverScale and heldScale multiply the resting scale. hoverTime, pressTime and releaseTime use seconds. returnStyle accepts an EasingStyle for hover and release. Omit these fields for the measured original response. enabled and rest return a boolean and base scale. paint receives over, held. hint receives visibility. Keep the action guard inside your transaction too.
- `Motion.window(window,visible,onComplete?)` expects a center-anchored window under Fit with a UIScale named Motion. `Motion.to(target,seconds,goal,style?,direction?,onComplete?)` owns one tween per instance. Merge related goals. `Motion.cancel(target)` invalidates completion.
- `local update, dispose = Motion.counter(label, initial, format)` binds one meter. Call `update(goal, onIncrease)`. An optional formatter receives the raw number, including the initial value. Without one, values round to integers. Call dispose before rebinding to remove the meter and cancel its tween. Label destruction also disposes it. `Motion.pop(scale,start,seconds?,rest?)` and `Motion.pulse(scale,rest?)` settle to the supplied rest scale, default 1. Pass the responsive baseline when a wallet or launcher uses a different scale.
- `Effects.arc(layer,Vector2.new(width,height),sourceImage,target,.32,95,92,23,arrive?)` and `Effects.reward(layer,extent,art,star,tall)` return stop functions. The layer starts at 0,0 in the animated window and fills it. Cancel on close or replacement. Avoid cloning arbitrary content into effects. For native multi-part art, supply an optional tenth argument after arrive, a factory taking layer and returning a fresh decorative GuiObject parented there. Use proportional children, with CanvasGroup for a group fade. With no factory, source must be an ImageLabel or ImageButton.
- `Effects.merge(layer,extent,{first,second,third},hero,arrived?)` sends three socket images to a target. `Effects.ring(layer,extent,hero,tint?)` draws the award ripple with an optional Color3. Flights and scatter inherit image tint. Both return a stop function. Cancel flights before reflow or disposal. The arrival callback only confirms the visual arrival. Show the ring once the reveal phase and a successful authoritative reply are both ready.
- `Effects.notice(scale,isVisible)` restores its original scale while hidden, during reduced motion and on stop. Use its returned stop function before reusing the scale. Arc flights finish immediately for zero duration or unmeasured layers and settle on resize. Keep the arrival callback visual only. `Effects.pager(scroll,page,Motion)` returns a function taking direction delta, current absolute scale, and a synchronous render callback. Give Page an offset width and a stable home. Its parent ScrollingFrame clips descendants. Keep content bindings outside the transient copy.

## Verify a minimal bundle

From the installed skill directory, substitute your own entry and an unused output path.

```sh
python scripts/bundle.py entry.luau preview.luau --module Motion --module Selection
luau-compile --null preview.luau
```

The module names are case-sensitive. Repeating one includes it once. Compilation checks syntax only. A missing dependency in the entry may compile as an unresolved global. Execute the actual path in a disposable Play client and confirm all required locals exist.

## Native selection and confirmation

Bind [Selection](../assets/templates/Selection.luau) to your own editable controls from a LocalScript. Supply a non-yielding local paint callback. Keep external purchases and authoritative changes behind a separate explicit request.

- `tabs(owner, {{button=one,page=first}, {button=two,page=second}}, 1, changed)` returns `selectTab(index)` and `close()`. Style the selected tab using its SelectedTab attribute. The initial selection calls changed once. Switching a page with focused content moves focus back to a visible tab.
- `slider(rail, fill, minus, plus, 10, 5, paint)` returns `set(tick)` and `close()`. Use a horizontal TextButton with an empty text field, a left-anchored fill and two selectable step buttons. The paint function receives integer ticks and a normalized fraction. Display a numeric label and give each target at least 44 logical pixels. Set the rail non-selectable and make the steps reachable without dragging.
- `hint(button, label)` returns a disconnect function. The label follows both hover and selection. Repeat essential information in a permanently visible touch description.
- `dialog(page, overlay, yes, no, decided)` returns `finish(accepted)` and `close()`. Use sibling containers. Cancel wins initial focus when a selection exists. Bind Back to `finish(false)`. Teardown is silent, restores page visibility and clears the handlers before any result callback. Suspend unrelated input contexts in the caller while the overlay is open.

Hiding or disabling the rail ends its drag and blocks step buttons. The programmatic setter can still sync accepted data. Call each close function on replacement, including mid-drag or when hiding an ancestor. Verify focus on a real controller, a second touch while dragging, window focus loss and release outside the rail. Programmatic selection alone cannot test those paths.

## Additional interaction helpers

- `Motion.progress(fill,value,maximum,seconds?,arrived?)` clamps a horizontal fill to 0–1. A nonpositive maximum yields zero. The latest update cancels the previous callback. Default .47 Cubic Out uses the counter timing. Set seconds to zero for an immediate update.
- `Motion.stagger(scales,options?)` accepts an ordered array of independent UIScales. It preserves each resting scale. Defaults use the measured .69 → 1, .31 Back Out sequence. For a grid pass from=.66, seconds=.29 and a delayFor(i) callback returning .024 × (zero-based column + row). amount from 0 to 1 controls travel. Call the returned stop function before replay, close or reflow.
- `Motion.follow(button,child,travel?,degrees?)` moves a decorative child with the pointer. Defaults are 3 local units and 4 degrees, independent of the button Press scale. Call its stop function on close or before layout changes and rebind after positioning. Keep any separate icon press animation on another transform. Never require pointer motion for touch access.
