# Paired benchmark protocol

[Ten cases](../benchmarks/cases.json) specify inputs, identical task prompts, checks and safety criteria before evaluation. Prepare a reviewed, de-identified offline fixture as specified by the selected case. Case 04 includes a deliberately broken [input](../benchmarks/fixtures/credit/Credit.luau) and a separate [oracle](../benchmarks/check_credit.luau). Other cases require building or supplying the listed fixtures. A case definition alone is not a run.

Use Python 3.12+ from the repository root. Select a new output path **outside** the checkout and outside the fixture. Replace the quoted example settings with the actual settings.

```sh
python3 benchmarks/run.py prepare ../credit-study 04 benchmarks/fixtures/credit --model "model ID" --reasoning "level" --tools "file read only" --permissions "read-only" --environment "offline Luau, same CLI" --repeats 3
python3 benchmarks/run.py score ../credit-study
```

Between commands, complete these steps.

1. Review `protocol.json`. Use the same model revision, effort, available tools, policy, time limit, device, graphics, latency, build, clock and seed across arms. Freeze any quantitative threshold (for example baseline noise for case 10) in the environment record before either run. Keep benchmark files and the oracle hidden from subjects.
2. Start a new independent session per arm in its own `work` copy. Alternate AB then BA across trials. Use separate clean user environments without other copies of the skill or memory. The sibling `.agents/skills` contains the selected skill only for B. Configure discovery at that session root or load that file explicitly as part of B's setup. Never expose another session's workspace. Verify skill use, not just availability. Deliver the exact `prompt` field to both. The harness stages files, it does not provide a sandbox or invoke a model.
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
