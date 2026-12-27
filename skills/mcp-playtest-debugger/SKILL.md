---
name: mcp-playtest-debugger
description: Run Roblox Studio MCP playtests, diagnose client and server bugs, inspect UI and gameplay evidence, reconcile interrupted edits and verify fixes.
---

# MCP playtest debugger

Compare the authored Edit path with Server and Client clones before diagnosing code. Check Enabled, script class, RunContext, starter copies, respawn and multiple boot paths. Reproduce an interaction in PlayerGui, capture both views and recheck the original in Edit after Stop. Count callbacks, screens and effects per activation. Before creating or moving instances, check audience, authority, clone lifetime and Edit ownership. For uncertain placement or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

Use [the test matrix](references/triage.md) for mode choice, intermittent failures, lifecycle and input bugs. Check [sources](references/sources.md) when a mode or tool is uncertain. When input succeeds but the view stays stale, follow [device and race probes](references/probes.md). For a state-based regression, adapt [the pickup assertion](assets/templates/PickupCheck.luau).

## Set up a reproducible run

Use [structured QA](references/qa.md) for a read-only capture, Luau source review, state assertions, progression checks, multiplayer trials or JSON and Markdown reports. For a timed-out edit, wrong target or uncertain retry, preserve the original plan and follow [recovery](references/recovery.md) before attempting any further writes.

1. Define the initial state, player action, expected observable result and a bounded wait for it. Use isolated test data. Check for live data store writes or external calls before starting an unfamiliar game. Stop does not reverse external effects.
2. Call `list_roblox_studios`, match the file or place ID and pass its `studio_id` to subsequent calls. Follow any server instructions for Roblox skills and best practices. Check `get_studio_state` for play state and available data models. If disconnected or ambiguous, report the missing prerequisite and continue with available logs or source.
3. Capture a baseline with `get_console_output`. Preserve an existing playtest unless authorized to restart it. From Edit, call `start_stop_play` with `is_start: true` and check state until the required models are available or the deadline expires. On timeout, recheck state before another transition.

## Reproduce and isolate

- Perform the actual trigger with available input tools or a scoped test harness. Record which path ran. Calling a handler directly leaves the UI and network path untested.
- Collect fresh output and the first relevant Luau error, stack, script path and line. Compare against the baseline, accounting for repeated messages or truncated output. Redact sensitive values. Never assume a clean log proves success.
- Classify evidence as **Server**, **Client** or **Unknown**. Use explicit output labels or corroborate with separate `inspect_instance` or read-only `execute_luau` calls targeting `datamodel_type: "Server"` and `"Client"` when available. The console tool may return mixed text. A shared ModuleScript path alone cannot identify the caller.
- Trace the first failing operation back to its inputs with `script_read` and scoped `script_grep`. Map runtime clones to the authored source. Separate observed failures from hypotheses about timing, replication or initialization. Use a targeted probe to distinguish them.

## Fix, retest and close

Capture evidence before stopping. For a run you started, call `start_stop_play` with `is_start: false` and verify Edit even after errors, unless asked to leave it running. Report failed cleanup. Never stop someone else's run to simplify debugging.

For authorized fixes, edit the project's source of truth. With Studio-managed scripts, verify the exact Edit path and old text before `multi_edit` because a missing path can create a script. Read back the diff. Runtime changes disappear on Stop. Start a fresh run and repeat the original trigger and a nearby regression case. Remove temporary probes and verify the final version. Stop iterating when the evidence no longer supports a specific change.

Report each case as **PASS** (expected result observed), **FAIL** (contradiction observed) or **NOT RUN** (blocked or evidence insufficient, give the reason). Include steps, expected and actual results, side, evidence, fix, retest and final Studio state. Keep static review, isolated logic, simulated inputs, solo Studio and real multiplayer evidence separate. Do not call an intermittent failure fixed on one clean run.

**Example** — For “the pickup vanishes but coins stay at zero,” compare server balance before and after one pickup with the client's displayed value. A single server credit and stale label narrow the search to replication or display code. Repeat the pickup attempt to check for double credit.
