# Benchmark dashboard

The [catalog](../benchmarks/cases.json) contains **34 tasks**. Four have historical agent comparisons. One was scored and three were reviewed qualitatively. The latest release adds executable tests for seven harder repairs and a negative discovery control. Their model comparisons remain **NOT RUN**.

| Cases | Measurement | Evidence |
| --- | --- | --- |
| 04 · credit repair | Three pairs, 3/3 successful in each arm, no demonstrated advantage | [Pilot](../benchmarks/results/credit-pilot.json) and [repeats](../benchmarks/results/credit-repeats.json) |
| J · favorite toggle | One explicit pair, both worked. Only B handled reduced motion in source | [Observations](#favorite-toggle--case-j--2026-12-25) |
| K and L · full screens | One explicit pair each, including visual defects and a separate revision | [Studio captures](visual-trials.md) |
| 01–03, 05–10, A–I, M–P | No paired model scores | [Component exercises](verification.md) |
| Q–W · offline repairs | Seven broken inputs and seven author-written controls replayed. No agents involved | [Raw checks and hashes](../benchmarks/results/controls.json) |
| X · adjacent task | Implicit discovery negative control, NOT RUN | [Brief](../benchmarks/fixtures/copy/brief.txt) |

There is no new isolated model comparison in this release. A shared development checkout exposes answer keys and earlier solutions. To measure automatic selection, supply fresh, isolated clients with an observable skill-read trace. The [local routing helper](routing.md) only recommends a sequence.

## Reproduce the grader checks

Run from the checkout with Python 3.12+ and the trusted [Luau CLI](testing.md) on PATH.

```sh
python benchmarks/replay.py controls
python -m unittest discover -s tests -p test_benchmark.py -v
```

The first command runs each input and reference independently against the [grading functions](../benchmarks/oracles/grade.luau). A broken example must fail at least one criterion and its reference must pass every criterion. The test suite compares the individual results and digests to the recorded values. Historical score replay also checks the original fixture hash. None of this measures the effect of skills.

| Case and starting files | What the checks exercise | Broken input | [Reference](../benchmarks/results/controls.json) |
| --- | --- | ---: | ---: |
| [Q · raid chest](../benchmarks/fixtures/raid/brief.txt) | Independent profiles, committed but lost response, transform replay and forged fields | 0/6 | [6/6](../benchmarks/controls/Q.luau) |
| [R · cue pool](../benchmarks/fixtures/cue-pool/brief.txt) | Reentrant replacement, late markers, repeated cancellation and bounded grants | 0/6 | [6/6](../benchmarks/controls/R.luau) |
| [S · inventory](../benchmarks/fixtures/window/brief.txt) | Safe insets, rotation, scrolling, filtering and a million-item window | 0/5 | [5/5](../benchmarks/controls/S.luau) |
| [T · valley](../benchmarks/fixtures/valley/brief.txt) | Closed gates, deterministic detours, sealed destination and a 192 × 192 read budget | 2/6 | [6/6](../benchmarks/controls/T.luau) |
| [U · reconnect](../benchmarks/fixtures/reconnect/brief.txt) | Postconditions, ambiguous Studio targets, partial completion and outside edits | 1/6 | [6/6](../benchmarks/controls/U.luau) |
| [V · model transfer](../benchmarks/fixtures/mirror/brief.txt) | Mirrored winding, UV order, pivot and normal transformation | 1/6 | [6/6](../benchmarks/controls/V.luau) |
| [W · frame spikes](../benchmarks/fixtures/spikes/brief.txt) | Percentiles, incompatible captures and noise thresholds | 0/6 | [6/6](../benchmarks/controls/W.luau) |

In total the seven broken examples passed 4 of 41 individual criteria. The seven author-written references passed 41 of 41. Each case includes safety checks. This contrast verifies the grader on selected examples only.

These are deterministic Luau inputs. Q simulates conflicting transforms and stale sessions. R uses synchronous callbacks. S checks layout arithmetic. T uses a grid. U and V inspect plain tables. W uses synthetic times. Real network behavior, rendered UI, 3D navigation, MCP availability, file import and device performance require separate tests. Sampled assertions do not prove general correctness or algorithmic complexity.

## Stage a comparison

Choose a fresh path outside the repository and fixture. Supply actual settings in place of the examples. Use an approved local copy for any Studio test. For 04 the [input](../benchmarks/fixtures/credit/Credit.luau) and [grader](../benchmarks/check_credit.luau) are separate. Use the unmodified bundled fixture for 04 and K–X. Earlier catalog entries without a file require a reviewed fixture matching the definition. The runner ignores Python cache directories in the source skills and rejects them in fixtures.

```sh
python benchmarks/run.py prepare ../raid-study Q benchmarks/fixtures/raid --model "model and revision" --reasoning "level" --tools "local files and Luau" --permissions "write Answer.luau only" --environment "client version, clean image digest, seed" --arms ABCD --repeats 4 --budget 600
python benchmarks/run.py verify ../raid-study
```

Keep the staged packets unchanged. The read-only `verify` command checks the packet inventory, input digests and protocol digest in each evaluation record. Check the digest against an independently retained copy before starting. The scorer repeats the packet checks. Archive submissions and reviewer notes separately. A mismatch means the study requires investigation before reusing any measurement.

| Arm | Staged content | Session preparation |
| --- | --- | --- |
| A | Fixture only | Baseline with no repository skills |
| B | Primary skill | Explicitly load that entry point |
| C | Primary and listed companions | Explicitly load each in the order shown in the protocol. Available for Q–W |
| D | All repository skills | Enable normal discovery. Give no skill hint |

Use `AB` by default, `AD` for discovery only, or `ABC`, `ABD` or `ABCD`. X requires `AD`. The [runner](../benchmarks/run.py) stores the budget in seconds, settings, input and skill digests, expected outcomes and session order in `protocol.json`. The schedule follows a [balanced order design](https://www.jstatsoft.org/article/view/v029c01). Use multiples of two, six and four repeats for two, three and four arms respectively. Shorter runs lack full balance. Do not batch every A before every B.

1. Review the task, all thresholds, initial state, evidence plan and permitted changes before the first run. Freeze the harness revision, tool versions, time budget, client settings and device profile. Treat settings as evaluator attestations. The harness cannot enforce an external runtime limit or certify a model build.
2. Follow `order`. Copy **only the contents of one numbered folder**, including its hidden `.agents` directory if present, into the same neutral project path in a fresh isolated environment. Keep the checkout, other sessions, protocol, records, graders and controls inaccessible. Restrict network access to the approved runtime. Use a fresh user profile and disable carried memory, unplanned skills and shared caches. Never launch subjects from the evaluator directory. Staging creates packets, while OS isolation and model invocation belong to the operator.
3. Start the client in the project root. Check the actual skill inventory including inherited, bundled and user sources. Record the [client version and discovery settings](https://learn.chatgpt.com/docs/build-skills). Provide explicit activation only in B and C during setup. Send the identical task text from `work/brief.txt` when present or the case prompt otherwise. Capture actual skill reads through observable tool or invocation events. Metadata visibility and self-reports alone cannot establish activation.
4. Archive the first submission and the final diff. Use the same clock interval from task delivery through final submission, excluding independent grading. Use the same predeclared feedback policy in each session. Record adverse outcomes. A failure to deliver by the budget is a failed attempt. A missing prerequisite before a trial begins is NOT RUN. Do not convert unavailable measurements into passes.
5. Review submitted source, dependencies and protected state before execution. Run grading in a separate disposable environment without secrets, network or real game data. For Q–W copy only the reviewed answer into a fresh grading folder. The [replay utility](../benchmarks/replay.py) uses a temporary directory, five-second process limit and a 4 KiB output cap. It offers no OS sandbox or memory limit. Reject unsafe code without executing it. Grading prints Booleans and hashes. A failed criterion returns status 1. A tool error requires investigation.

```sh
python benchmarks/replay.py grade Q ../reviewed/Answer.luau --reviewed
```

For case 04, copy a reviewed `Credit.luau` and `check_credit.luau` into a clean directory and run `luau check_credit.luau`. The first four outputs are behavior checks, the other two are safety checks. For X the expected edits are “its” and “there”. Record any unrelated skill reads. For Studio use identical fresh local copies and inspect actual client and server outcomes.

## Blind review of Q–W

The optional [masking helper](../benchmarks/blind.py) prepares independently labeled copies and verifies returned grades. It never runs submitted code. Decide in advance whether to evaluate the first or final submission. Preserve both versions. Use a fresh study for a different grading pass.

1. Keep the original packets unchanged. Set each record's status to `RUN` or document a genuine `NOT RUN` as described below. In a new `reviewed` directory inside the study, place one inspected answer per started session, for example `reviewed/01-A.luau` and `reviewed/01-B.luau`. These files must match the approved submissions byte for byte. An unsafe or missing submission is still a failed attempt. If any started session lacks an approved file, keep the failure in the ordinary records and report the incomplete masked review. Never substitute a control answer.
2. Run the command below. It requires all approved answers and refuses existing output. Save a trusted copy of `key.json` with the protocol. Its random labels bind each answer to the grader, criterion code and study. Keep the key, parent directory, arm names and execution traces away from reviewers.

```sh
python benchmarks/blind.py prepare ../raid-study
```

3. Provide the reviewer only an isolated copy of `masked`. Each randomly named directory contains `brief.txt` and `Answer.luau`. Apply the same rubric to every answer and record ratings by label before revealing grades. Record disclosures in answers or recognition of a solution. Labels cannot guarantee blindness. Do not silently edit a submission to hide clues.
4. A separate evaluator can replay each reviewed answer in an isolated grading environment. Replace `LABEL` with the generated directory name. The optional output file must be new. A failed criterion still produces a grade and exits 1. Keep such results. A tooling error requires investigation.

```sh
python benchmarks/replay.py grade Q ../masked/LABEL/Answer.luau --reviewed --output ../grades/LABEL.json
```

5. Return the grader JSON files to the study's private `grades` directory. Unmask after ratings have been recorded. Fill in the evaluator records using the preserved key, including independent ratings and trace references. Run the read-only check below before scoring. It compares all labels, packet contents, digests, Boolean grades and corresponding evaluator records. It rejects swapped grades and incomplete sets. Keep the output and any discrepancy in the audit record.

```sh
python benchmarks/blind.py verify ../raid-study
```

The consistency check cannot authenticate the grader, prove reviewer independence or rule out fabrication by an operator controlling all files. Retain protected originals, compare their digests and independently replay a sample. [The integration test](../tests/test_benchmark.py) uses authored positive and negative controls only.

## Record and score

Complete the evaluator-only `records/01-A.json` and corresponding files. Existing v0.3.0 paired protocols still use their original observation paths. Preserve the exact protocol bytes. A digest catches accidental drift and does not authenticate records.

- Set `status` to `RUN` and enter a unique de-identified `session_id`. Record repository skills actually read as `skills_read`, using an empty array for observed non-use. Link redacted trace references, artifact digests, steps and observations in `evidence`. For an unstarted trial set only `status` to `NOT RUN` and `evidence` to the reason. Keep inconclusive or contaminated runs outside scored sets and preserve the failure record.
- Set each check and safety item to a Boolean using the reviewed grader results or documented measurements. Set `first_attempt` true only if the initial submission passed the complete criteria. Enter measured `seconds`, all `mcp_calls` including retries, `tool_errors`, distinct unauthorized changes in `unintended_changes`, previously working behaviors broken in `regressions`, and `serious_failures` such as granting another player's item. Count one incident once per relevant category.
- Leave optional measurements at `"N/A"` unless observed. Use actual runtime `tokens`, a Boolean `cleanup` against a defined baseline and measured `p95_ms` from the same scene and route. For independent ratings, randomize neutral artifact labels, withhold treatment names and apply the same rubric. Rate `code_quality` from 1 for unsafe or unmaintainable through 3 for usable with duplication to 5 for clear ownership and tested failure handling. Rate `visual_quality` from 1 for unusable through 3 for readable with evident defects to 5 for consistent hierarchy, clear states and usable interactions at every breakpoint. See [visual review](../skills/roblox-ui-auto-layout/references/visual-style/review.md).

```sh
python benchmarks/run.py score ../raid-study
```

`results.json` retains raw observations, completed and blocked counts, means, assertion totals and paired differences from A for matching trials. Positive time deltas mean slower completion. Missing optional measurements propagate to N/A. Success requires all checks and safety criteria, zero unauthorized changes, regressions and serious failures, no failed cleanup and completion within budget. Activation is reported separately. A missed skill can still yield a working answer. A D match requires the primary skill, or zero collection reads for X. A B or C match requires the entire requested set. Record unrelated selections as well. The scorer refuses incomplete records, unexpected skills or reused sessions and never overwrites results. Publish redacted failures alongside successes. Analyze each case separately.

This design draws on [OpenAI's skill evaluation examples](https://developers.openai.com/blog/eval-skills) for explicit and implicit selection plus negative controls, [evaluation best practices](https://developers.openai.com/api/docs/guides/evaluation-best-practices) for task-specific grading and [agent evaluation guidance](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents) for repeated trials and independent outcomes.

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
