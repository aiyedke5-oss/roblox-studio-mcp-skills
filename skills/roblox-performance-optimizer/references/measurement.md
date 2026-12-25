# Measure the bottleneck

## Collect evidence

- **Client frames** — Use Studio Window → Performance → Stats or the player's Performance Stats. In MicroProfiler, pause on a spike and compare the main, render and worker timelines with a nearby normal frame. Capture the same route and export a trace locally if authorized. Measure real hardware before making device claims.
- **FrameSample** — Put this ModuleScript under StarterPlayerScripts. From a LocalScript, call its returned function with a duration and sample cap, for example 10 seconds and 2000 frames, after warmup. It yields for a bounded interval. Report sample count, observed seconds, mean throughput and nearest-rank p50/p95 milliseconds. If the cap is reached early, repeat both captures with an adequate cap. This measures local frame intervals, not GPU time.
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
