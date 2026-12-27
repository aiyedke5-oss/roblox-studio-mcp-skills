# Performance sources

Checked 2026-12-25 against Roblox Creator Hub. These are API and documentation checks. Verify the current runtime before relying on a feature.

- [Performance optimization](https://create.roblox.com/docs/performance-optimization), [Identify](https://create.roblox.com/docs/performance-optimization/identify), [Improve](https://create.roblox.com/docs/performance-optimization/improve), [Microprofiler](https://create.roblox.com/docs/performance-optimization/microprofiler), [Developer console](https://create.roblox.com/docs/studio/developer-console). Stats, MicroProfiler, script profiles, rendering, replication and memory attribution. Studio measurements include editor overhead.
- [Streaming](https://create.roblox.com/docs/workspace/streaming), [MeshPart](https://create.roblox.com/docs/reference/engine/classes/MeshPart), [RunService](https://create.roblox.com/docs/reference/engine/classes/RunService), [Stats](https://create.roblox.com/docs/reference/engine/classes/Stats). Streaming, RenderFidelity, PreRender and InstanceCount. PreRender measures client frame intervals only. Compare separate server captures.

Rechecked 2026-12-27 with [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) and [testing modes](https://create.roblox.com/docs/studio/testing-modes). The percentile estimator and budget are project choices.
