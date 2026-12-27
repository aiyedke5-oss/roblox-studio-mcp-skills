# Reproduce the Studio QA runs

The [playtest skill](../skills/mcp-playtest-debugger/SKILL.md) includes a [read-only Studio capture and offline evaluator](../skills/mcp-playtest-debugger/references/qa.md) and [interrupted edit comparison](../skills/mcp-playtest-debugger/references/recovery.md). The [layout audit](../skills/safe-mcp-world-building/references/world-audit.md) checks geometry and probes selected routes against the real layout. Each skill can be installed independently. The integration fixtures below need the source repository.

## Recorded observations

Two local Studio clients ran against one simulated server in Studio 0.751.0.7511605. The returned JSON contains server measurements and anonymous reports from the controlled clients. Each run describes that fixture and build. The files are evidence for review and can be changed or fabricated. Replaying them runs the evaluator only.

| Fixture | What the server observed | What the clients observed |
| --- | --- | --- |
| [Stock race](evidence/stock-race.json) | A went from 100 to 70 coins and owned the single Lens. B stayed at 200. Both malformed requests failed shape validation. The replay granted nothing. | Both retained their own revision 2, saw one late reply and no foreign reply. |
| [Combat and late join](evidence/combat-rejoin.json) | A respawned, the old action was rejected, the cue was canceled and released. Two hits and two ignored contacts left 72 HP. The moving NPC stayed server owned. Client count went from 2 to 1 to 2. | A and B observed 100 then 72 HP. Final positions along Z were about −3.54 and −3.21 against −4.27 on Server. Newly added C observed 72 HP at about −4.27. |
| [Tidebound co-op](evidence/tidebound-coop.json) | A sent four Ready messages and B sent three. Each sent one Win, three malformed Daily requests and three Daily requests with valid serials including a replay. A sent one stale action after respawn. Only A's character changed. | A and B each saw their balance grow from 0 to 15 once, zero wins, a moving Regent at 180 HP and the same HUD after A respawned. A reported life 2 and serial 0. B retained life 1 and serial 202. |

The first co-op trial saw three Ready messages from both players. The repeat saw one extra Ready from A. The game retries while waiting for initial state. Both runs reached revision 2 without a duplicate grant. The file records the repeat.

Stock timing deliberately delivers revision 1 after revision 2 by scheduling a later application reply. It does not measure packet loss or transport reordering. The winning client can differ on another run. Combat accepts a 1.5-stud difference for asynchronously sampled positions. The historical filename `combat-rejoin.json` records `sameUser = false`. This was a **late join by another client**. Same-account reconnect, persistent data, live economy, physical-device input, long-duration load and production deployment remain outside these checks.

## Review or rerun locally

Run these examples from the repository root with Python 3.12+ and a trusted Luau CLI on PATH. Use `python3` in place of `py` where appropriate. The first three commands recompute the recorded results. The test suite also changes copies in memory to verify that a private-state leak, stale health or incorrect gold label fails the check.

```shell
py -B skills/mcp-playtest-debugger/scripts/qa.py report docs/evidence/stock-race.json --strict --format markdown
py -B skills/mcp-playtest-debugger/scripts/qa.py report docs/evidence/combat-rejoin.json --strict --format markdown
py -B skills/mcp-playtest-debugger/scripts/qa.py report docs/evidence/tidebound-coop.json --strict --format markdown
py -B -m unittest discover -s tests -p "test_qa*.py" -v
```

For a new Studio run, inspect the fixture source and dependencies first. Choose an existing trusted scratch directory and new filenames. The builders use exclusive creation and leave any existing file intact.

```shell
py -B scripts/qa_multiplayer.py --case stock .scratch/stock.rbxlx
py -B scripts/qa_multiplayer.py --case combat .scratch/combat.rbxlx
py -B scripts/qa_tidebound.py .scratch/tidebound-trial.rbxlx
```

| Local place | Code to review | Edit command |
| --- | --- | --- |
| Stock | [Builder](../scripts/qa_multiplayer.py), [server](../tests/qa_stock.server.luau), [client](../tests/qa_stock.client.luau) | [Multiplayer launch](../tests/qa_multiplayer.luau) |
| Combat | [Builder](../scripts/qa_multiplayer.py), [server](../tests/qa_combat.server.luau), [client](../tests/qa_combat.client.luau) | [Multiplayer launch](../tests/qa_multiplayer.luau) |
| Tidebound | [Wrapper](../scripts/qa_tidebound.py), [server](../tests/qa_tidebound.server.luau), [client](../tests/qa_tidebound.client.luau) | [Demo launch](../tests/qa_tidebound.luau) |

1. Open one freshly generated disposable file in Studio. Check `list_roblox_studios` and match its file, Studio ID and Edit state explicitly. Confirm PlaceId and GameId are both zero, inspect script names and read back the sources, including the bundled modules. Guards check the shape of the test place. A matching name alone cannot establish ownership. Run only in this isolated local file. Never insert the test scripts in a shared or published game.
2. If the host permits it, run the matching reviewed launch file in Edit using `execute_luau`. Allow at least 130 seconds for startup and return. The [StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService) call starts two local clients and yields for the server result. The server uses the supplied argument to establish test ownership before EndTest. Its deadlines are 55 seconds for stock, 80 for combat and 100 for Tidebound. Failure to boot the server still needs an independent outer deadline.
3. Save the returned JSON string separately, without its transport quoting. Evaluate with `qa.py report FILE --strict`. Omit `--format markdown` to keep structured output. Compare the recorded phase, per-client state and fresh Output errors. Preserve failed runs too. A timeout, missing participant or unavailable capability leaves the affected checks **NOT RUN**. Never infer success from clean output.
4. Confirm the test ended and Studio returned to Edit. If the call timed out, inspect the selected session and server Output before doing anything else. End only the run you own, verify cleanup and discard the fixture without saving or publishing. Avoid another launch while the first may still be active.

If automated launch is unavailable, use [Server & Clients](https://create.roblox.com/docs/studio/testing-modes) with two clients in the stock or combat fixture. Record the server Output line beginning with `StockTrial` or `FightTrial`. Check the client windows and finish with End Session. A manual launch may lack replacement-client support. The Tidebound observer requires the explicit launch argument. For manual demo checks use the regular demo file, play through the UI on both clients, compare their private balances and trigger a character reset. Keep manual observations separate from fixture output.

## Tidebound integration contract

The wrapper builds a new copy through [the regular demo builder](../demo/tidebound/build.py), adding one observer per client, one server coordinator and an isolated test event. The [offline tests](../tests/test_qa.py) remove those additions in memory and compare the rest of the XML with a fresh regular build. No game source is rewritten.

Each observer waits for the real avatar, HUD, fresh State reply and a moving Regent proxy. The coordinator releases both clients together. Each sends an unearned Win request, three malformed Daily serials and three Daily requests with valid numbers. The latter include one exact replay and one newer request for the same day. Unique sequence ranges help expose cross-client state. Expect exactly one gain of 15 gold per player, no wins, revision 2, two action receipts and the matching visible GoldAmount label on each HUD.

The server reduces A's Humanoid health to zero once and waits for the game's respawn. A retries an action from its old life, then both clients request fresh state. Check A at life 2 and serial 0, B still at life 1 and serial 202, retained balances, one persistent HUD per client and Regent at 180 HP in round 1. This exercises the game's own remote handlers, replication and GUI refresh. The observers send scripted requests. The separate solo walkthrough covers actual combat and native UI actions. This run did not test physical controls or durable persistence.

## Inspect one local game

Start with a fresh [regular demo](../demo/tidebound/README.md) in solo Play. From the checkout root create the scratch folder if needed. The [probe builder](../scripts/tidebound_probe.py) writes one new source file at a time. It neither operates Studio nor changes the game source.

```powershell
New-Item -ItemType Directory -Force -Path .scratch | Out-Null
foreach ($probe in 'view','fallback','selection','wake','pose','coast','latency') {
    py -B scripts/tidebound_probe.py $probe ".scratch/$probe.luau"
    if ($LASTEXITCODE) { throw "Check the output path for $probe" }
}
```

Review the output. Run one entire file at a time in the indicated Studio context using the Command Bar or the current bridge's execute_luau. Commands require a running local place with zero place and game IDs. Select the specific test file too. Stop Play after testing.

| Probe | Side and method | Expected observation |
| --- | --- | --- |
| [view](../tests/qa_view.luau) | Client. Wait for the HUD to settle. Run closed, open Pack, wait half a second and repeat. Rotate and rerun. | Empty clip, small, overlap and outside lists. Axis-aligned game labels and buttons only. CoreGui, occlusion, touch usability and controller order require visual checks. |
| [fallback](../tests/qa_fallback.luau) | Client. The command embeds a second Interface factory with only the shared path and the atlas call replaced. | Fourteen readable fallback labels. A late revision carrying 9 gold must leave 12 displayed. The local GUI is destroyed. |
| [selection](../tests/qa_selection.luau) | Client. Uses a temporary local screen. | Programmatic tab, clamping, tooltip focus, one-shot dialog and teardown assertions pass. |
| [wake](../tests/qa_wake.luau) | Client. Keep the camera ready. Exercises Parts under a detached folder. | Two sets of 100 cycles, 12 requests per cycle. Zero usage after each cycle and zero allocated after destroy. This tests lifetime, not GPU demand. |
| [pose](../tests/qa_pose.luau) | Client. At spawn, stand still with Pack closed. Press F once within three seconds. | A moving R15 shoulder and a lit sword trail that turns off. The angle relative to idle includes other animation layers. |
| [coast](../tests/qa_coast.luau) | Server. Park the avatar away from the probes near X=8, Z=23. Other collidable characters can block the real scan. | Seven clear assertions and a complete scan. Compare [record](evidence/coast.json) and use `qa.py report docs/evidence/coast.json --strict` from the skill script path as above. |
| [latency](../tests/qa_latency.luau) | Client. Read the network procedure below before executing. | Four private Ready to State response times per condition. A missing reply is −1. |

### Safe network procedure

Use only a dedicated session where temporary **Studio-wide** changes are permitted. Finish other playtests first. Verify zero for delay, jitter and loss in each direction and note the starting preset. The script refuses nonzero values, sets 80 ms of minimum delay each way during the second sample, then restores both settings and checks all six. An external interruption may skip cleanup. In that case restore the starting values manually in Studio's network simulation controls and verify before continuing. Network settings can persist after restart.

Remain alone at spawn without making transactions. A concurrent state update could be misidentified as the reply. This is a smoke test of delivery and timing using a real game request. See the [raw observations](evidence/latency.json). It does not exercise packet loss, unreliable events, internet transit or HTTP.

### Inspect render intervals

On Client, wait for the coast and courier. Run this once with `true`, play through the chosen action or hold the idle view, then run it with `false`. The reset call returns the preceding window.

```luau
local screen = game.Players.LocalPlayer.PlayerGui.Tidebound
local result = screen.Metrics:Invoke(true)
print(game.HttpService:JSONEncode(result))
```

FrameStats keeps the latest 600 RenderStepped intervals. The dropped field counts **evicted samples**. Compare frame intervals under matching device, graphics, viewport, activity and load. Keep launch stalls and overload refusals in the [client record](evidence/tidebound-client.json). For the default preset the test used automatic quality. For Galaxy A06 it used selected-device graphics level 1, landscape then portrait, with memory simulation off. Restore the original device and orientation after use.
