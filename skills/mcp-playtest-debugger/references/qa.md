# Structured QA

[Capture](../scripts/Capture.luau) reads one Studio DataModel. [qa.py](../scripts/qa.py) evaluates saved observations or reviews a supplied Luau source file. Both work independently of other installed skills. Use a trusted Python 3.12+ interpreter and a reviewed copy of the scripts. Examples assume the skill directory as the working directory. Use `py -B` on Windows or `python3 -B` elsewhere.

## Take an observation

First write down the build, device, side, intended trigger, visible panel and expected outcome. Record the baseline before reproducing the failure. For a live UI measurement, use an existing PlayerGui on **Client** after layout settles. On Edit or Server use a narrow Workspace subtree. Check the selected Studio instance, DataModel and unique names before resolving paths. Never paste source read from a project into the execution wrapper.

Review Capture and enclose the whole script with `local capture = (function()` and a newline then `end)()`. Append the following in the same read-only call after adapting the paths. Return one JSON string. Preserve the raw response, then review any names for personal or sensitive information before saving or sharing.

```luau
local gui = game:GetService("Players").LocalPlayer.PlayerGui
local panel = gui.Shop
local result = capture({ panel }, {
    id = "purchase-02", build = "local-7", mode = "studio", device = "desktop",
    actions = { panel.Buy }, labels = { panel.Cost }, icons = { panel.Token },
    minimum = 44, limit = 2000,
})
result.budgets = { buttons = 40 }
result.reproduce = "Open Shop and wait for the catalog to settle"
return game:GetService("HttpService"):JSONEncode(result)
```

Set `mode = "emulated"` for a simulated device. Enter `physical` only for independently recorded real hardware. Preserve separate baseline, failure and retest captures. The optional `minimum` is the design's pixel target. Calibrate it to the project. A button inside an inactive screen can still exist in Explorer. Use required controls only for the state where they must be available. Confirm actual taps, controller focus, scroll endpoints, occlusion, localization and resulting server state separately.

The capture limits roots to 32, nodes to 2,000 by default or 16,000 maximum, findings to 48, required controls to 160 and overlapping visible button candidates to 160. UI ancestry is limited to 80 steps. Each GetChildren call can still allocate a large array. Narrow roots first. A partial scan cannot establish a complete budget pass. Coordinates are rectangular estimates. Rotated items, nested scroll effects, image readiness, opacity and layering need direct inspection. World metrics cover part counts, spawn flags and enabled particle rates. Bursts, overdraw and GPU cost require separate measurements.

For a hierarchy check, follow [Explorer architecture](explorer-architecture.md) and attach its returned table as `result.explorer`. Inspect paths for usernames. A static placement warning needs corroboration from script settings and the actual running copy.

## Evaluate evidence

```shell
py -B scripts/qa.py report purchase.json
py -B scripts/qa.py report purchase.json --format markdown --strict
py -B scripts/qa.py source Handler.luau --format markdown --compile
```

Stdout contains the report. Exit 0 means the report has no failures. Exit 1 means a contradiction was observed. Exit 2 rejects malformed, oversized or inaccessible input. With `--strict`, exit 3 means unresolved warnings or missing evidence remain and there were no failures. JSON includes the environment, reproduction step, metrics, individual checks, classifications, severity, evidence references, actions and limitations. Markdown summarizes the same measurements for review. A traversal pass covers enumeration only.

The source command checks local lines for external code, server handlers, unbounded loops, frame bindings and blocking client calls. It never executes the reviewed file. Optional compilation calls a trusted `luau-compile --null` from PATH with a 15-second limit. Strings, comments, dynamic code and multiline expressions can mislead line matching. Inspect nearby source and run realistic cases. A clean result cannot establish security.

## Check a session snapshot and a runtime window

Use `list_roblox_studios` and independent place or file evidence. Call `get_studio_state` for the intended Studio and compare the tool descriptions actually exposed by the connected host. Use consistent private aliases for session IDs and places. Keep two identically named files distinct. In `connection.required` and the matching session's `tools`, record a normalized short signature string per tool. Use the same field order and type notation on both sides. These example signatures are invented for a mock. Compare actual arguments before invoking any host tool.

```json
{
  "schema": 1,
  "id": "open-shop",
  "environment": {"mode": "mock", "side": "Offline"},
  "connection": {
    "studio": "A", "place": "Island", "model": "Client",
    "required": {"observe": "path string, model string"},
    "sessions": [{"studio": "A", "place": "Island", "models": ["Server", "Client"],
      "tools": {"observe": "path string, model string"}}]
  },
  "runtime": {
    "complete": true, "attempts": 2, "errors": [],
    "events": [{"id": "open", "path": "Shop.Open", "perAttempt": 1, "count": 2}]
  }
}
```

The evaluator cannot connect to Studio. A missing session, unavailable model, missing signature or schema change leaves that capability untested. An ambiguous alias or wrong place is a conflict. Refresh discovery after a reconnect. Replay a read only after rechecking the context. For uncertain mutations use the [journal](recovery.md).

For `runtime`, count only new occurrences since the baseline on the selected side. Enter sanitized error summaries such as `{"kind":"nil-index","path":"Shop.Controller","line":37,"count":1}` in `errors`. Leave raw user text and logs out of exports. Mark `complete` false for truncated output or incomplete event counters. A partial window can still prove an excess or a captured error. It cannot prove absence. Derive event counts from an owned test probe or existing instrumentation. Use separate contracts for interactions with different expected multiplicities.

## Supply a state contract

This small offline example deliberately contains a frame over budget. Save it to a new JSON file and expect one warning and exit 3 under strict evaluation.

```json
{
  "schema": 1,
  "id": "pickup",
  "environment": {"mode": "mock", "side": "Offline", "build": "fixture"},
  "reproduce": "Trigger the pickup twice then reopen the panel twice",
  "grants": [{"path": "server.wallet", "before": 5, "amount": 3, "after": 8, "replay": 8}],
  "assertions": [{"id": "count", "path": "panel.value", "attempts": 2, "expected": 8, "actual": 8}],
  "cycles": {"listeners": [2, 2, 2]},
  "flow": {"start": "ready", "terminal": ["done"], "edges": {"ready": ["done"]}, "trace": ["ready", "done"]},
  "frames": [16, 17, 22, 16], "budgetMs": 20
}
```

- Use schema 1 and short alphanumeric identifiers with dots, underscores or dashes. Supply environment labels as strings. Allowed sides are `Edit`, `Server`, `Client` and `Offline`. Modes are `studio`, `emulated`, `physical`, `multiplayer`, `offline` and `mock`. Separate side-specific evidence. Give at least one observation. Omit unused sections. Inputs are limited to 2 MiB. Duplicate JSON keys, nonfinite numbers, links and unknown top-level sections are rejected.
- Set `attempts` to the actual trigger count. Missing or null `actual` or zero attempts yield **NOT RUN**. Compare scalar observations with the expected type. For server credits include the starting integer balance, trusted award, committed balance and balance after replaying the same identity. Missing replay evidence cannot prove idempotency. Record the replay on Server or as an explicitly labeled offline simulation.
- For growth, use one warmed baseline and at least two post-cleanup samples after equal workloads and equal cooldowns. Increases suggest where to inspect resource ownership and teardown. For pacing use consecutive frame intervals in **milliseconds** after warmup, up to 10,000 per window. Compare nearest-rank p50, p95, p99, max and count over budget on the same device and route. Use a profiler to identify causes.
- For progression, supply a directed state graph and the actual transition trace. A reachable state without any route to a terminal fails the graph check. An observed illegal edge fails the trace. A legal partial trace can still fall short of the intended goal. Assert the final state separately.
- For a timeout, partial batch or lost reply, switch to [recovery](recovery.md).

## Verify two clients

Use an isolated local test file with fake balances. Confirm that no game systems will touch production data. If the connected tools only expose a solo start, use Studio's [Server & Clients](https://create.roblox.com/docs/studio/testing-modes) with two players. For a reviewed automated fixture, verify [StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService) capability in the actual execution context. Require a unique test argument and a server-side deadline before calling EndTest. If launch or observation is unavailable, record the missing phase.

1. Announce readiness after listeners attach. Tag each trace with A, B or Server. Keep user IDs out of exports. Check both private starting balances against the server.
2. Release both players from one barrier. Test a single-stock action, malformed inputs, replay and an older application revision completing late. Observe exactly one grant across the two actors, no double spend, and no private state reaching the other client. Keep replicated public effects separate.
3. Trigger a server-owned NPC move and two strikes. Compare server health, target motion, repeated contact counts and both views within a measured tolerance. Kill one avatar in the disposable trial. Confirm a fresh generation, canceled cues and no old-life damage. Check the other player's UI and controls.
4. Disconnect one player, observe server removal, then add a new client. Verify a fresh snapshot and cleaned-up state. Record whether the same identity returned. Test persistence separately with a disposable data adapter and an actual same-account reconnect.
5. Capture both client traces and server evidence. End only a session you own. Verify Edit and absence of test-only state. Repeat with delayed delivery or a constrained device if relevant. Distinguish scripted requests from physical interaction and a local simulation from a deployed server.
