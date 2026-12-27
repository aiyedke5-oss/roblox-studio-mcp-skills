# Measure the bottleneck

## Collect evidence

- **Client frames** — Use Studio Window → Performance → Stats or the player's Performance Stats. In MicroProfiler, pause on a spike and compare the main, render and worker timelines with a nearby normal frame. Capture the same route and export a trace locally if authorized. Measure real hardware before making device claims.
- **FrameSample** — Put FrameSample and its required sibling FrameStats under StarterPlayerScripts. From a LocalScript, call its returned function with a duration and sample cap, for example 10 seconds and 2000 frames, after warmup. It yields for a bounded interval. Report sample count, observed seconds, mean throughput and nearest-rank p50/p95 milliseconds. If the cap is reached early, repeat both captures with an adequate cap. This measures local frame intervals, not GPU time.
- **Server** — In Developer Console (F9) compare server heartbeat, script activity or Script Profiler, networking and memory against client figures. Profile the server separately. Inspect physics steps and active assemblies in Stats and MicroProfiler. Never label a server tick rate as client FPS.
- **Rendering** — In Studio render/debug statistics capture draw calls and triangle counts for one camera pose at fixed quality. Compare visible instances with total counts, not a truncated tree. If a counter is unavailable, ask for that panel or use a manual run and report N/A. MCP has no guaranteed dedicated profiler feed.
- **Retention** — Compare per-side memory by category and live instance/connection counts after warmup and several spawn, travel, UI and teardown cycles. Allow cleanup time. A single allocation peak is not a leak. Use a heap snapshot or scene analysis only when the environment exposes it.
- **Network** — Hold simulated latency, send rate and player count constant. Record send/receive rates and ping, then count the frequency and recipients of suspected remotes. Separate server work from transport time.

## Isolate one cause

| Evidence | First experiment | Regression to check |
| --- | --- | --- |
| Render spikes, high submission counts | Reuse identical mesh and texture IDs, compare RenderFidelity on distant props | Silhouettes, LOD popping |
| GPU cost in translucent views | Reduce overlapping transparency, particle lifetime or nonessential shadow casters | VFX readability and mood |
| Excess physics time | Anchor static pieces, test simpler CollisionFidelity or proxies | Stairs, raycasts, touch events and vehicles |
| Sustained traffic | Coalesce superseded state, send only to relevant clients, avoid replicating cosmetic churn | Ordering, responsiveness and authority |
| Frame callbacks dominate | Unbind idle RunService work, replace repeated full scans with indexed lookups, stagger path requests | Stale entries, NPC reaction time |
| UI spikes | Batch value changes and reuse visible rows instead of rebuilding the tree | Selection, scrolling and fresh text |
| Repeated allocation and growth | Disconnect listeners and remove stale references first. Pool only proven high-churn objects with a cap and complete reset | Memory floor, stale state, unexpected contacts |
| Large world memory | Test Workspace streaming on a copy. Handle stream-in/out, bounded waits, model atomicity and reconnects | Missing interaction targets, distant visibility and travel |

Report one row per trial with conditions, side, duration, statistic and units. Compare like-for-like medians or percentiles and show variation. Keep the baseline when the difference is within noise. Never infer frame savings from fewer Instances alone.

## Read the tail

Call `sample(3, 2000, 1000 / 60)` for a three-second window with a cap and a project-specific budget in milliseconds. FrameStats accepts a dense array of positive millisecond intervals. With 18 frames at 10 ms, one at 20 and one at 100, a 20 ms budget yields p95 of 20, p99 of 100 and one frame strictly over budget. Average FPS is 20 / 0.3. A cap, fewer than two intervals or a backgrounded viewport invalidates a time-matched comparison.

Run A/B then B/A after warmup. Preserve input, camera, device and quality. Report overBudget / frames alongside p95, p99 and maximum. Fewer property writes with flat p95 establishes work removed. It cannot establish a faster frame rate. Inspect the outlier in MicroProfiler before assigning a cause.

Check connected Studio guidance for rbx-perf-profiling for CPU/GPU work, rbx-scene-analysis for runtime scene deltas and rbx-luau-heap-profiling for retained Luau objects. Run privileged diagnostics only in the supported tooling context. Let animations and temporary references expire before each sample.

## Rolling window

For an ongoing diagnostic, require the pure [FrameStats module](../assets/templates/FrameStats.luau) and create one sampler per side and phase. After warmup, push only positive completed intervals in milliseconds. Ignore the interval spanning subscription. Record a report after a fixed number of frames or on demand. Never sort samples on every frame.

```luau
local sampler = FrameStats.new(600, 1000 / 60)
sampler.push(dtSeconds * 1000)
local report = sampler.report()
if report then
    print(report.frames, report.p50ms, report.p95ms, report.p99ms, report.maxMs,
        report.overBudget, report.dropped)
end
```

The sampler retains 2–10,000 intervals according to the selected capacity. Each push overwrites one slot after filling the ring. A report sorts a private copy and returns nil before the second interval. `capped` means the window is full and `dropped` counts evictions since `sampler.reset()`. All other metrics refer only to retained intervals. Report overall duration separately if frames were evicted. Disconnect the [PreRender](https://create.roblox.com/docs/reference/engine/classes/RunService#PreRender) signal on unmount and reset before changing conditions.

Existing direct calls `FrameStats(samples, cap, budgetMs)` still summarize dense arrays. The v0.4 module is a callable table. Use `FrameStats.summarize` when passing the function to a typed callback or `pcall`.
