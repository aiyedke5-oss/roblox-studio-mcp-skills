# Choose the cheapest discriminating test

| Question | Mode | Evidence and limits |
| --- | --- | --- |
| Does the starting loadout replicate? | Test | Fresh spawn, compare server inventory with PlayerGui on client |
| Does a particular ledge trap players? | Test Here | Inspect local collision and approach, then retest from normal spawn |
| Does the world simulation initialize without an avatar? | Run | Observe NPC/physics. A missing LocalPlayer is expected here |
| Does A see B's changes and only their own private state? | Server & Clients | Start separate clients in Studio, record server and both client observations, disconnect and reconnect one |
| Does a pure rule conserve coins? | Luau test with injected records and clock | Fast deterministic check with no engine, transport or replication claim |

The observed `start_stop_play` takes a Boolean `is_start`. It offers no mode or player-count selector. Choose the other modes in Studio when needed. Do not count two tables or the two DataModels of a solo session as two players.

## Follow the first divergence

Record build, environment, device/input, seed, actor, initial values, action, expected state and deadline **before** triggering. Capture a minimal before/after trace. Correlate events by test operation ID, side and local sequence. Compare elapsed times on the same clock. Never compare unsynchronized absolute times across machines.

- **Syntax / startup** — Inspect the first parser error and surrounding block. A failed require can cascade. Verify the authored path and script execution context, then cold-start again.
- **Runtime** — Take the first game-owned stack frame and failing expression. Map PlayerGui or character copies back to StarterGui, StarterPlayerScripts or the actual factory. Inspect caller arguments and lifetime at that line.
- **Nil or indefinite wait** — Check spelling, ancestry, optional instances and streaming. Use a bounded WaitForChild and handle absence. Waiting longer cannot make a ServerStorage object replicate.
- **Replication** — Trace client intent → server receipt → validation → server mutation → replicated value → rendering. Compare the first differing step. Check visibility and streaming before changing a remote.
- **Logic** — Assert an observable invariant after readiness. For example, one pickup changes server coins by exactly one and a repeat changes nothing. A passing UI label alone cannot verify the grant.
- **Race** — Reverse completion order in an isolated fixture and introduce bounded latency/jitter using Studio's network simulator if available. Trace request generation and reject stale completions. Restore original simulator settings. Prefer an explicit readiness signal over arbitrary sleeps.
- **Leak / respawn** — Count active callbacks and effects across repeated open/close, death, respawn and target replacement. One action should produce one response after each cycle. Check old connections, pending threads and cached references. Disconnect the owner, invalidate its generation and rebind once.
- **Controls** — Test click and keyboard on desktop, touch in both supported orientations and focus traversal with a controller where relevant. Distinguish emulator and real hardware. Include switching modality, a disabled action and a held action across respawn.

Use a deadline for readiness and a trial limit for intermittent failures. After a fix, restore the baseline fixture, run the same trigger, a boundary case and the neighboring success path. Record counts and failures across runs. If the expected action never ran, mark the case NOT RUN.

## Assertion setup

Install PickupCheck as a test-only ModuleScript in ServerStorage. Call its returned function from the test server with the numeric balance before collection, after one grant and after replay, plus the server-defined amount. Capture the samples after each acknowledged action. Check the UI separately on Client. Remove the harness before shipping.
