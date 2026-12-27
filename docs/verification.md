# v0.2.0 local verification record · 2026-12-25

For v0.3.0 see the [field report](field-report.md) and [Sunfin Bay](sunfin.md).

Studio observations below cover the development snapshot before the release audit. The results concern specific fixtures. They do not certify arbitrary games or predict model performance.

## Release audit

The following regressions ran offline after the Studio session. No new live Studio result is claimed for these changes.

| Check | Input and expected behavior | Result |
| --- | --- | --- |
| WORLD04 | Two mock tiles with identical post-images and a second terrain. Reject swapped, cloned, modified or stale snapshots. | PASS. Zero writes on rejection, one verified restore on the original tile. Frozen snapshots and engine marshalling still need a live retest. |
| DATA01 extension | Repeat acquisition after a lost reply with a shorter TTL. | PASS. Balance 40, revision 2 and expiry 125 preserved in the mock. |
| Shop arguments | Execute the documented Script with mock signals. Reject extra arguments including trailing nil, charge the request budget and prevent double charging. | PASS. Two rejected requests left 100 coins. Valid purchase and replay left 70. |
| Installation | Reject empty PowerShell skill and root options and an empty Python root in disposable directories. | PASS. No collection-wide fallback. |

## Environment and tools

- Windows, Studio 0.751.0.7511605, RobloxStudio MCP 1.0.0, local unpublished blank file, PlaceId 0, streaming off, one local Play client. No production games, data stores, external generation or publishing. The initial Studio launch updated the editor automatically. [Reproduction steps](testing.md).
- All Studio rows used `list_roblox_studios` and `get_studio_state` for selection and mode. Setup used `search_game_tree`, `inspect_instance`, `multi_edit` and `script_read`. All 14 ModuleScript sources were read back. **E**, **S** and **C** below denote `execute_luau` targeting Edit, Server and Client. Play used `start_stop_play` with state readback. Output means `get_console_output`.
- Each test used a small controlled fixture. PASS is scoped to the assertion in the row. The last playtest was stopped, simulator and orientation restored, test modules and remotes removed, and the scratch file closed. No permissions were requested.

## Studio and isolated logic

| Skill / ID | Environment, tools and starting point | Expected | Observed evidence | Status and limits |
| --- | --- | --- | --- | --- |
| safe-mcp-world-building / WORLD01 | E, empty floor area, offset pivot and rotated box | Eight corners match projected extrema, snap and contact are exact within tolerance | Bounds and socket assertions within 0.002 stud, 45° slope accepted at 45 and rejected at 30, 12 matching seeded samples | PASS, rigid Parts only |
| safe-mcp-world-building / WORLD02 | E, blank 4 × 2 × 2 voxel tile plus border, sand and water | Refuse stale rollback, restore all three channels | Third-cell change preserved, then baseline and empty border compared cell by cell | PASS, no disconnect or custom slot authoring |
| safe-mcp-world-building / WORLD03 | E, four rotated spans, rerun same operation | One group, closed joints and original color after reversal | Four descendants after two attempts, endpoint and color assertions passed | PASS after fixture fixes below |
| mcp-playtest-debugger / QA01 | CLI and S, simulated balance 4, amount 3 | Accept 4→7→7 and detect missed or repeated grant | Positive assertion and both negative controls passed | PASS, logic only |
| mcp-playtest-debugger / QA02 | S + C, Output, script_search, script_grep, multi_edit, script_read | Locate deliberate fault then exercise clean startup | ServerScriptService.ShopFixture line 85 found. Readback matched the original after removing the probe. Fresh client quote returned 30, purchase succeeded and following quote rejected | PASS, synthetic server failure in solo Play |
| luau-server-authority / AUTH01 | CLI and S, isolated records and injected time | Reject malformed, foreign and unaffordable requests without changing funds | 19 invalid requests, 100 burst attempts, independent budgets, cooldown, replay, log and reward assertions passed | PASS, two **mocked** accounts |
| luau-server-authority / AUTH02 | C → S, real remotes in solo Play, balance 100 | Two quotes allowed, third rate-limited, no duplicate charge | Quotes true/30, true/30, false/0. Invalid ID burst and invalid buys left 100. Buy plus replay left 70 and one unlock via temporary server-only probe | PASS, no persistent currency |
| roblox-datastore-profiles / DATA01 | CLI and S, in-memory single-key mock | No stale close, no default overwrite, lost reply reconciles once | Balance 40 at revision 2 after lost reply and still 40 after replay. Takeover, stale revision and double-close assertions passed | PASS, no service traffic |
| roblox-datastore-profiles / DATA02 | CLI and S, legacy, corrupt and future records | Migrate a copy and stop bounded retries | Old inventory preserved, invalid records rejected, five attempts with 3.75 simulated seconds of sleep, timeout classified uncertain | PASS, injected clock and budget |
| roblox-ui-auto-layout / UI01 | C, screen_capture, 48 buttons, long first label | Text fits, minimum hit area, rows separated, last tile reachable | Desktop 1113×764 → 6 columns, phone 749×388 → 4, phone 388×762 → 2, tablet 1080×810 → 5. Screenshot checks on desktop and portrait phone | PASS for layout, Studio device emulation only |
| roblox-combat-hitbox / COMBAT01 | S, two target parts, ally, far target and wall | No damage through cover, one hit for eligible rig | 0 blocked, 1 after removing wall, 0 replay at health 90, 1 on next swing, 0 after death | PASS, registered synthetic rigs, no latency replay |
| roblox-npc-pathfinding / NPC01 | S, 48-stud route, new gate, single Humanoid | Replan around gate, arrive within 2 studs and reject sealed path | 11 then 12 waypoints, 11.45-stud lateral detour, one forward block notification on movement run, 0.82-stud final error, sealed route unreachable | PASS with fallback, initial notification gap below |
| roblox-npc-pathfinding / NPC02 | S, cancel pending computation and stagger 32 controllers | Ignore stale result and dispose all controllers | Stale completion rejected, 32/32 sequential routes computed, destroyed controller returned closed | PASS for planning, no simultaneous crowd simulation |
| roblox-performance-optimizer / PERF01 | C, 200 static Parts, three paired captures | Fewer property calls with identical Slot values, measured frame intervals | 141,600–144,400 repeated calls vs 200 once. All final attributes matched. See measurements below | PASS for work reduction and measurement only |

## Corrections and unexecuted coverage

| Check | Result | Resolution or limit |
| --- | --- | --- |
| WORLD03 first joint check | FAIL | The fixture compared the next positive-Y rotation instead of the previous neighbor. Inspected endpoint pairs and reversed the comparison. The temporary model was reconciled before retrying. |
| WORLD01 combined fixture | FAIL | A previous spawn floor intercepted the intended support ray. Removed the test floor before world setup, added an empty-area guard and reran successfully. |
| NPC01 first event observation | FAIL | No notification in the first one-second observation without a moving rig. The route recomputed correctly. A bounded wait with an explicit obstacle check and live Humanoid traversal then passed. Keep the progress fallback. |
| Editor history / simulation discovery | NOT RUN for history undo | TryBeginRecording returned nil. An unsupported simulator status probe errored. Read device ID instead and verified return to default. No reliance on automatic undo. |
| Multi-client, latency and hardware | NOT RUN | No real multiplayer, physical phone, controller, touch input, network impairment or full animation/defense timing test. The Boolean play tool does not select these modes. |
| Durability and scale | NOT RUN | No production or live test DataStore, real shutdown, lost MCP transport, massive chunks, concurrent Team Create, high-density physical NPC crowd or paid assets. |
| Hosted automation | PASS | [Ubuntu and Windows](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/runs/51746350414) passed at `c524ef2`. The Node.js 20 warnings prompted an update of both pinned actions. Native macOS and hosted Studio checks were not run. |

## Frame interval observations

Studio Client, Windows desktop, Core i3-12100F and RTX 2060, automatic quality, 1113×764, same local scene and camera, no player input. Each pass warmed for 0.5 seconds and sampled for approximately 3 seconds. The repeated Heartbeat writer ran first. Values below come from PreRender, rounded to three decimals. Property **calls** count attempts even when the slot is unchanged.

| Trial | Repeated calls → once | Frames | Mean FPS | p50 ms | p95 ms |
| --- | --- | --- | --- | --- | --- |
| 1 | 144400 → 200 | 720 → 720 | 240.114 → 240.075 | 4.073 → 4.068 | 5.276 → 5.342 |
| 2 | 144400 → 200 | 720 → 720 | 240.066 → 240.092 | 4.044 → 4.067 | 5.317 → 5.305 |
| 3 | 141600 → 200 | 706 → 720 | 235.334 → 240.020 | 4.155 → 4.080 | 5.391 → 5.276 |

The first p95 increased slightly and the other two decreased. This short, fixed-order experiment does not demonstrate a consistent FPS gain. The Parts were client-local and inert. No GPU, draw-call or server network measurements were inferred.

## Repository checks

- Eight bundled skill-creator validations passed. The local suite checked YAML, links, file sizes, Luau syntax, pure-module types, template behavior, formatting, workflow lint and secret scanning. The standalone analyzer initially rejected an ambiguous string method call. Switching to string.match resolved it.
- PowerShell and Git Bash installed in temporary paths. Reinstallation skipped existing folders. Single install, update, refusal of local edits, removal to backup and Windows junction protection passed. A symlink creation probe lacked Windows privilege, so the Windows test uses a real junction. A separate migration from the seven skill files at v0.1.0 produced eight managed installs and three backups.
- [Benchmark records](benchmarks.md) are separate from engine and unit checks. Synthetic harness self-tests are excluded from benchmark observations.
