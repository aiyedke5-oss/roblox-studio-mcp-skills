# Draw combat cues with Wake

[Wake](../assets/templates/Wake.luau) draws time-sampled arcs, bursts and warnings from a bounded pool of anchored Neon parts. Each local stroke disables collision, touch, spatial queries and shadows. Use a single controller per effects layer on the client. The server owns damage and the accepted event. Use [the lifecycle guidance](lifecycle.md) for duplicate suppression, late arrivals, streaming and camera ownership.

## Verify a local burst

Place Wake and [BurstBudget](../assets/templates/BurstBudget.luau) in sibling ModuleScripts. Run this smoke check from a LocalScript beside them in a disposable Play session after a current camera exists. It checks reservations, release and reuse without requiring an attack. The calls happen within one task. Use the continuous update described below to inspect the appearance across rendered frames.

```luau
local Wake = require(script.Parent.Wake)
local Budget = require(script.Parent.BurstBudget)
local wake = Wake.new(workspace, Budget, true)
local start = workspace:GetServerTimeNow()
local at = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -12)
wake.emit("guard-1", "Guard", at, start, 1)
wake.step(start + 0.12, false)
local peak = wake.stats()
assert(peak.active == 1 and peak.used == 20 and peak.allocated == 20)
wake.cancel("guard-1")
wake.cancel("guard-1")
wake.emit("hit-2", "Hit", at, start + 0.2, 0)
assert(wake.stats().allocated == 20)
wake.step(start + 2, false)
local tail = wake.stats()
assert(tail.used == 0 and tail.active == 0 and tail.pooled == 20)
wake.destroy()
```

## Connect to gameplay

Pass the budget **factory** to `Wake.new(parent, Budget, compact)`. Parent the new folder to Workspace or an owned client-local container in Workspace. Keep the returned controller for the lifetime of this effect layer. The controller accepts dot calls.

- Send each approved cue once through `emit(owner, kind, origin, start, combo, subject)`. Use a world CFrame and a finite [shared server timestamp](https://create.roblox.com/docs/reference/engine/classes/Workspace#GetServerTimeNow). Combo is optional. An optional BasePart lets Guard and Slash follow its position. Removing the subject retires its cues on the next step. Review subject validity, timestamp age, uniqueness and sender outside the controller. Future cues hold their reservations until stepped past expiry.
- Use the existing [PreRender](https://create.roblox.com/docs/reference/engine/classes/RunService#PreRender) callback to call `wake.step(workspace:GetServerTimeNow(), reduced)` once per rendered frame. The reduced flag increases transparency. For motion-sensitive players also provide a stable non-moving gameplay signal. Keep movement, damage, audio and camera writes outside this renderer.
- Use `wake.cancel(owner)` or the Cancel kind to retire every live cue sharing that owner. This differs from replay protection. Keep a separate bounded event-ID cache and include the life or round in an owner key when an old cancellation could reach a new character. Disconnect input and frame listeners before calling `wake.destroy()` once. This frees pooled strokes and the folder. Discard the controller afterwards.

| Kind | Lifetime in seconds | Full / compact requests |
| --- | --- | --- |
| Slash, Wave, Dash | 0.62, 1.34, 0.54 | 30 / 20 |
| Guard, Light, Parry | 1.00, 0.90, 0.55 | 30 / 20 |
| Hit, Recoil | 0.46, 0.32 | 12 / 8 |
| Nova, Victory | 1.56, 1.70 | 48 / 31 |

Each controller admits at most nine simultaneous reservations and 132 full or 58 compact strokes. A partial grant can draw fewer strokes than requested. Distance checks run at emission against the current camera, with limits of 170 or 108 studs respectively. Missing camera, distance, unknown kind or exhausted budget increases `refused`. The emit call itself has no success return. Read `stats()` to compare active reservations, used strokes, allocated parts, pooled parts, peak usage and refused requests. Pool size can remain above zero after cleanup until destruction.

The Nova warning assumes a flat arena at Y 0.73 and a 17-stud radius. Victory uses the same floor. Change these constants and timing together with the actual encounter and validate against its hit windows. These geometry presets cannot be the only indication of danger. A crowded client can reject even a Nova. Check an independent fallback under deliberate saturation, arrival after expiry, loss of a subject, owner cancellation and a distant camera. Profile cold and warmed scenes on target hardware. A reservation count says nothing about frame cost or whether every player saw the effect.
