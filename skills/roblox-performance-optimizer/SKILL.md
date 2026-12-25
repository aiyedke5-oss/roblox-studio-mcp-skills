---
name: roblox-performance-optimizer
description: Profile Roblox frame spikes, memory growth, replication, rendering, physics or script cost and verify targeted changes under comparable conditions.
---

# Roblox performance optimizer

1. Identify the symptom, affected side and representative route. Distinguish slow joins, client rendering, server simulation and network delay. Record device, Studio vs player, graphics, viewport, build, player count, scene, seed, warmup, capture length and input sequence.
2. Measure a baseline before changing anything. Follow [measurement and diagnosis](references/measurement.md). Where permitted, use [FrameSample](assets/templates/FrameSample.luau) on Client for a short frame interval sample. Missing profiler counters stay unavailable.
3. Locate the dominant cost. Choose one reversible change, predict its effect and decide what visual and gameplay regressions would reject it. A review can end with a measurement plan. Do not lower unrelated quality settings.
4. Repeat the same capture after the change and across several trials when feasible. Report raw before/after values, units, variation and confounders. Check appearance, physics and gameplay. Revert a harmful change within scope. No universal FPS target.
5. Consult [sources](references/sources.md) for measurement capabilities. Distinguish Studio overhead, emulator data, simulated work and player-device results.

For MCP captures match the intended file with `list_roblox_studios` and verify `get_studio_state`. When disconnected analyze provided traces or prepare a manual protocol. Do not invent a baseline.

**Example** — A crowded market stutters when the inventory opens. Compare a stationary baseline, opening once and repeated toggles. Inspect layout and connection growth before changing market mesh quality.
