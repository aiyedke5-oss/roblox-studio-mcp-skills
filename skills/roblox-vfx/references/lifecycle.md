# Ownership, limits and evidence

## Send a result once

Resolve an action, visibility and target on the server. Send relevant observers only an approved effect key, event ID, start time in a shared clock domain and bounded origin or contact information. Never accept arbitrary assets, instance paths or particle counts from the requesting client. Avoid sending a reference to a newly cloned part and assuming it has arrived. Provide a position fallback for cosmetic hits whose target has streamed out. Suppress or simplify a stale event according to its age.

On each client, keep a bounded recent-ID cache with expiry longer than the expected duplicate window. Match predicted anticipation to the approved action. Upgrade that same visual on acceptance or cancel on refusal. Keep replayable simulation free of emission and camera writes. Apply confirmed effects once in the presentation layer. Rebuild persistent warnings from authoritative state when a client joins late.

## Use the burst helper

Place Impact and BurstBudget as sibling ModuleScripts under a client-accessible controller. Create a single budget shared across all callers in the tier. The example allows six overlapping bursts sharing 48 requested particles. Choose limits from profiling. The template must be a reviewed, archivable, childless ParticleEmitter. The socket is a client-local Attachment directly under a BasePart in Workspace.

```luau
local impact = require(script.Parent.Impact)
local makeBudget = require(script.Parent.BurstBudget)
local budget = makeBudget(6, 48)

return function(socket: Attachment, spark: ParticleEmitter)
    local cancel = impact(budget, socket, spark, 10, 1.5)
    return cancel
end
```

Impact clones only the emitter, disables continuous emission and requests up to ten particles here. It declines a missing world socket, exhausted budget, invalid count, frozen time scale or a tail longer than 1.5 seconds in this example. Lifetime.Max divided by TimeScale is the estimated wall-clock tail. Keep these properties stable for the burst. A successful call returns an idempotent cancellation function. Invoke it on interruption or before reusing the socket. Destroying the socket or reaching the deadline also releases the reservation. Callers retain ownership of both the socket and source template.

A nil result skips this cosmetic layer. Keep an independent gameplay cue. `budget.usage()` returns overlapping reservations and the sum of reserved particles. These counts do not measure rendered pixels or actual live particles. Limit incoming event frequency separately. For looping effects, own the whole lifetime through a persistent controller. On pool return disconnect listeners, cancel scheduled work, disable sources, clear particles and trails, reset all mutable state, and invalidate the previous generation.

## Diagnose and reduce costs

1. **First hit missing** — compare first versus repeated activation at the same viewpoint. Record whether the clone is in Workspace, the socket exists, the texture is usable and the tail survives a render step. Warm only the needed content ahead of the action with `ContentProvider:PreloadAsync` off the input path. Observe per-asset status and keep a fallback. An arbitrary wait does not prove readiness.
2. **Crowd slowdown** — replay an identical barrage with one layer disabled at a time. Set a baseline with fixed viewport, graphics, route, warmup and event timings. Measure client frame intervals and inspect profiler data for rendering, scripts and memory. Overlapping large translucent sprites can fill the screen even at low counts. Shrink coverage and reduce layers before sacrificing gameplay signals.
3. **Mobile tier** — retain the warning outline and confirmed result. First drop secondary light, camera impulse, distant smoke, oversized flipbooks and extra trail detail. Test from near and far angles. Compare repeated runs on the same physical device. Simulator dimensions alone cannot prove mobile GPU performance.
4. **Leaks and cancellation** — test denied, duplicated, interrupted, late and offscreen events. Destroy the attachment mid-burst and rebind a new character. Sample active effects, scheduled work, sockets and budget usage after the longest tail. Verify they return to baseline and that a new burst can claim the full budget. Save peak and post-expiry Client evidence separately.
