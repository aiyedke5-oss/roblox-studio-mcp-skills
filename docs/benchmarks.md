# Paired benchmark protocol

[Twenty-six cases](../benchmarks/cases.json) specify inputs, identical task prompts, checks and safety criteria before evaluation. Prepare a reviewed, de-identified offline fixture as specified by the selected case. Case 04 includes a deliberately broken [input](../benchmarks/fixtures/credit/Credit.luau) and a separate [oracle](../benchmarks/check_credit.luau). Other cases require building or supplying the listed fixtures. A case definition alone is not a run.

Use Python 3.12+ from the repository root. Select a new output path **outside** the checkout and outside the fixture. Replace the quoted example settings with the actual settings.

```sh
python3 benchmarks/run.py prepare ../credit-study 04 benchmarks/fixtures/credit --model "model ID" --reasoning "level" --tools "file read only" --permissions "read-only" --environment "offline Luau, same CLI" --repeats 3
python3 benchmarks/run.py score ../credit-study
```

Between commands, complete these steps.

1. Review `protocol.json`. Use the same model revision, effort, available tools, policy, time limit, device, graphics, latency, build, clock and seed across arms. Freeze any quantitative threshold (for example baseline noise for case 10) in the environment record before either run. Keep benchmark files and the oracle hidden from subjects.
2. Start a new independent session per arm in its own `work` copy. Alternate AB then BA across trials. Use separate clean user environments without other copies of the skill or memory. The sibling `.agents/skills` contains the selected skill only for B. Configure discovery at that session root or load that file explicitly as part of B's setup. Never expose another session's workspace. Verify actual skill use. Deliver the exact `prompt` field to both. The harness stages files, it does not provide a sandbox or invoke a model.
3. For Studio, reopen an untouched local fixture per session and verify its initial state. Count all Studio MCP calls including errors and retries. Measure wall time across the same task interval, excluding external grading. Record usage only if reported by the runtime. Use `"N/A"` for unknown tokens. Discard neither failed runs nor adverse observations. Keep blocked trials separately as NOT RUN. Never fill missing evidence with passes.
4. Review outputs before executing isolated tests. Compare protected state and the final diff. Record each unauthorized object or file change once. For case 04 copy the reviewed candidate as Credit.luau and check_credit.luau into a fresh isolated directory. Run `luau check_credit.luau` there. Lines 1–4 grade function checks and 5–6 grade safety.
5. Complete each `observation.json` with unique session ID, actual skill use, Boolean outcomes, evidence location or redacted values and measured counts. Optional blind reviewer scores range from 1 (broken), 3 (usable with defects) to 5 (maintainable code or clear visual hierarchy with no observed defects). Use N/A when not applicable. Subject self-ratings do not count.
6. Run score once. It refuses incomplete pairs and existing results. `results.json` preserves raw observations and arithmetic means by arm. Success requires every check and safety item plus zero unintended changes. Compare paired differences and spread across repeats. Never pool unlike tasks or infer a general effect from one pair.

## Observed pilot · 2026-12-25

Case 04 ran as a pure Luau repair in six fresh Codex evaluation contexts. The [first pair](../benchmarks/results/credit-pilot.json) and [two repeats](../benchmarks/results/credit-repeats.json) used the same inherited model and reasoning defaults, identical input digests, no network or Studio actions and task-level read-only scope. We supplied the skill explicitly to B and verified reported use. No previous conversation was included. The host was shared, with separate fixture directories. This measures instructed use, not automatic skill routing or OS sandbox isolation.

| Pair | Order | A checks | B checks | A seconds | B seconds |
| --- | --- | --- | --- | --- | --- |
| Pilot | AB | 6/6 | 6/6 | 7 | 8 |
| Repeat 1 | AB | 6/6 | 6/6 | 10 | 8 |
| Repeat 2 | BA | 6/6 | 6/6 | 7 | 12 |

Each response was reviewed and replayed in standalone Luau against four behavior and two safety checks. Both pilot responses produced [the same module](../benchmarks/results/credit-answer.luau). Both conditions passed three of three trials with zero fixture changes and zero Studio MCP calls. Token counts and independent code or visual ratings were unavailable (N/A). Times are subject clock readings in whole seconds from first read to proposed code, excluding dispatch and grading. No model build identifier was available to the evaluator. There is no evidence of an advantage on this small task.

Cases 01–03 and 05–10 are defined but **not run as model comparisons**. The separate [Studio fixture tests](verification.md) are not substitutes for paired sessions. No identical, independently isolated live Studio sessions were provisioned for them.

## Favorite toggle · case J · 2026-12-25

Two fresh Codex sessions received identical input copies from the harness, including the same two original PNGs, crop coordinates and image IDs. Each generated a self-contained Edit command. Session A used no skill. Session B explicitly loaded the staged UI skill. Both ran offline on the same host with inherited model and effort settings. Neither made Studio calls. An evaluator inspected the outputs, ran each separately in an empty StarterGui, restored the same island backdrop, hid the demo screen in Play and applied the same two mouse clicks and portrait switch. Both trial screens were removed afterward.

| Criterion | A · without skill | B · with skill |
| --- | --- | --- |
| Native structure | Direct ScreenGui, one ImageButton and one LocalScript | Same |
| Function | Favorite → Favorited → Favorite | Same |
| Visual consistency | Centered turquoise badge with heart | Right-aligned badge with a switch indicator and color change |
| Icons | Island changes to duck. Two loaded images including tile | Island and duck together. Three loaded images including tile |
| Texture | One 33 px repeating layer | One 24 px repeating layer |
| Readability | TextFits true in both sizes | TextFits true in both sizes |
| Motion | Whole hit area scales. Icon returned to zero rotation | Inner face animates. Bounce returned to scale 1 |
| Responsive bounds | 242 × 64 desktop, 221 × 58 portrait | 256 × 68 desktop, 223 × 59 portrait |
| Accessibility | Selectable. No reduced-motion check in source | Selectable. Source skips bounce for reduced motion |
| Performance checks | 30 descendants before and after, listeners outside activation | 21 descendants before and after, one reusable tween and listeners outside activation |

Both settled on screen at 1583 × 706 and 401 × 720. These are rounded logical bounds, code observations and visual checks. No hardware gamepad, frame-time or memory profile, blind ratings, token counts or precise timing were available. This is a descriptive comparison with one pair, outside the aggregate scoring protocol. The shared host, lack of blinding and small sample preclude a general quality or performance claim. Captures with player avatars stay outside the repository.

The input tree SHA-256 began `c6d9d6a8b6c1` and the staged skill digest began `0f71a7aec1f5`. The later asset-privacy wording is outside that trial. Cases A–I are [fixture checks](sunfin.md), separate from the paired comparison.

## Full screen trials

See [the paired Studio observations and screenshots](visual-trials.md) for the first two full-screen exercises. These are qualitative trials. They do not carry a benchmark score.

Case K is [Mothpost](../benchmarks/fixtures/mothpost/brief.txt). Both arms receive the same component IDs and sprite coordinates in text. Case L is [Driftglass](../benchmarks/fixtures/driftglass/brief.txt). It provides only a text brief, without artwork. For these cases supply the complete brief to independent sessions. The first line matches the case prompt. No input screen, example composition, concept board or competing output is shown.

```sh
python benchmarks/run.py prepare ../mothpost K benchmarks/fixtures/mothpost --model "model ID" --reasoning "level" --tools "offline files and Luau" --permissions "write solution only" --environment "paired Studio evaluator"
python benchmarks/run.py prepare ../driftglass L benchmarks/fixtures/driftglass --model "model ID" --reasoning "level" --tools "offline files and Luau" --permissions "write solution only" --environment "paired Studio evaluator"
```

Read each generated Edit command before executing it. Reject ambiguous targets, hidden external dependencies or actions outside StarterGui. Use separate empty local files with screen orientation set to Sensor. Observe each command's actual output. Check Edit, start solo Play, capture a settled frame and replay the same actions. Run the read-only [screen probe](../benchmarks/check_screen.luau) in the Client data model at each breakpoint.

- For K change courier, confirm the name and delivery facts, send, read the result, then start again. Check the studio images against the known atlas cells. Compare a pressed state to idle and a selection change to its settled state.
- For L try sampling at 300 m, go up twice and sample again. Start another round and check the changed altitude goal.
- For each screen repeat in phone portrait, phone landscape and tablet. Restore the original simulator. Stop and inspect the template. Keep first attempts separate from revision captures. The probe reports axis-aligned rectangles, TextFits, load status and near-transparent image layers. A faint layer can be intentional. Inspect it after animations settle. It cannot judge illustration quality, clipped ancestors, text-on-text overlaps, actual foreground occlusion or pacing. Apply the [visual review](../skills/roblox-ui-auto-layout/references/visual-style/review.md) separately.

## Four v0.3.0 exercises

These cases cover the four additions to the catalog. **No paired model results are recorded for M–P.** The automated tests check staging and identical inputs. The [field report](field-report.md) describes separate component tests.

| Case | Fixture | Evaluator action |
| --- | --- | --- |
| M · GUI | [Held button](../benchmarks/fixtures/held-button/brief.txt) | In Play, close the panel while holding the button, release outside, reopen and measure the idle scale. Repeat three times, then click once. |
| N · Mesh | [Offset vessel](../benchmarks/fixtures/offset-vessel/brief.txt) | Inspect the indexed mesh and the world-space bounds before disposal. Record unavailable EditableMesh access as NOT RUN. |
| O · Animation | [Late cue](../benchmarks/fixtures/late-cue/brief.txt) | Replay the supplied event order offline. Check the cue, stop and disposal logs before and after synchronous completion. |
| P · VFX | [Burst limits](../benchmarks/fixtures/burst-limits/brief.txt) | Capture every grant and the two usage counters after each release. Verify invalid inputs in a fresh budget. |

Use the case letter and the directory containing its brief in the prepare command. Give each arm the full brief and keep the evaluator checks separate. For example, to stage the offline effects case, run the following with the actual model and effort.

```sh
python3 benchmarks/run.py prepare ../burst-study P benchmarks/fixtures/burst-limits --model "model ID" --reasoning "level" --tools "local files and Luau" --permissions "write solution only" --environment "offline Luau" --repeats 3
```
