---
name: roblox-performance-optimizer
description: Profile Roblox frame spikes, memory growth, replication, rendering, physics or script cost and verify targeted changes under comparable conditions.
---

# Roblox performance optimizer

Separate network cost from presentation. Audit unused heavy ReplicatedStorage templates, repeated image IDs versus duplicate uploads, per-frame writes, live GUI counts, overlapping tweens and listener growth after remount. Compare CanvasGroup texture and ViewportFrame costs with visually equivalent alternatives. Measure before removing detail. Before creating or moving instances, check audience, authority, clone lifetime and Edit ownership. For uncertain placement or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

1. Identify the symptom, affected side and representative route. Distinguish slow joins, client rendering, server simulation and network delay. Record device, Studio vs player, graphics, viewport, build, player count, scene, seed, warmup, capture length and input sequence.
2. Measure a baseline before changing anything. Follow [measurement and diagnosis](references/measurement.md). Place [FrameSample](assets/templates/FrameSample.luau) and [FrameStats](assets/templates/FrameStats.luau) together on Client for short, authorized captures. For a live display use `FrameStats.new(cap, budgetMs)` and [report the rolling window](references/measurement.md#rolling-window). Missing profiler counters stay unavailable.
3. Locate the dominant cost. Choose one reversible change, predict its effect and decide what visual and gameplay regressions would reject it. A review can end with a measurement plan. Do not lower unrelated quality settings.
4. Repeat the same capture after the change and across several trials when feasible. Report raw before/after values, units, variation and confounders. Check appearance, physics and gameplay. Revert a harmful change within scope. No universal FPS target.
5. Consult [sources](references/sources.md) for measurement capabilities. Distinguish Studio overhead, emulator data, simulated work and player-device results.

For MCP captures match the intended file with `list_roblox_studios` and verify `get_studio_state`. When disconnected analyze provided traces or prepare a manual protocol. Do not invent a baseline.

**Example** — A crowded market stutters when the inventory opens. Compare a stationary baseline, opening once and repeated toggles. Inspect layout and connection growth before changing market mesh quality.
