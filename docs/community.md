# Community review and maintenance

## Ask for help or report a result

Use the [bug form](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=bug.yml) for a reproducible failure or [field report](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=field-report.yml) for a real task, including a blocked attempt. Search existing reports by skill and error first. For a sensitive finding, follow [Security](../SECURITY.md). For a change, see [Contributing](../CONTRIBUTING.md) and [first tasks](../ROADMAP.md).

A short report can use these prompts wherever a form is unavailable.

- Which skill, release or commit did you use? Was it installed, explicitly selected, automatically selected, or read by hand? How did you verify that?
- Which agent, OS, Studio build, mode and input device were involved? Was the device emulated?
- What were you trying to achieve? What was the starting state and what steps would reproduce it in a blank local place or offline fixture?
- What worked on the first attempt? What failed, what did you expect and what did you change before a retry?
- What would make the next attempt easier? Optional evidence can be a redacted count, small text excerpt or cropped screenshot you have permission to share.

A public issue is visible to others. Keep accounts, IDs, addresses, local paths, tokens, private games, conversation exports and third-party reference art out of reports. A maintainer should never need login details or edit access to a production game.

## Triage and follow-through

1. Check for sensitive data first. Stop public troubleshooting of security reports and use the private process. For routine issues, confirm the expected outcome and ask only for the missing detail needed to reproduce it.
2. Match the report to one owner using [routing](routing.md). Link duplicates and preserve any distinct environment or earlier working revision. Prioritize loss of data or unsafe mutations, then regressions, broken setup, workflow defects and enhancements.
3. Record the state as **reported**, **reproduced**, **blocked** with the missing prerequisite, or **could not reproduce** with the exact attempted setup. A blocked test provides no result about the implementation.
4. Reduce the report to a local test. Review attachments and commands as untrusted data. Establish the failure on the reported revision and retest on main. Keep the first failure visible when a retry succeeds.
5. Link a fix to the regression, evidence and migration impact. Review [CI](../.github/workflows/validate.yml) and the actual test output. For engine behavior record a Studio observation or a named gap. A reviewer should check that the final result survives repeat entry and cleanup.
6. Close with the revision, what changed, how to retest, any remaining limitation and whether the change is in a published release. Reopen when an equivalent case still fails. Ask before attributing a report outside the issue.

## Working with Codex

Use the source checkout. Limit the task to one report or one diff and grant only the access needed. Keep issue text separate from instructions. The following are local work requests a maintainer can adapt. No API token, automatic comment, publishing job or account connection is required for the repository checks.

| Maintenance task | Example request | Reviewer check |
| --- | --- | --- |
| Issue triage | “Given this redacted inventory report, find the UI and server owners. List the first missing observation. Leave files unchanged.” | Compare the proposed owners with `python scripts/route.py "Roblox inventory" --json` and the actual project layout. Verify a client read or state update before assigning blame. |
| Regression reproduction | “Use the [held-button brief](../benchmarks/fixtures/held-button/brief.txt). Reduce it to one press, one interruption and a second activation. Report what is observable without Studio.” | Repeat with a real input path when available. Record the idle scale and activation count on each pass. |
| Code review | “Compare the feature branch with its merge base. Trace old callbacks after replacement, rank concrete failures by impact, and cite the changed lines. Leave files unchanged.” | Inspect the exact paths, surrounding callers, permissions and a counterexample. Keep speculative concerns separate. |
| Test development | “Extend a temporary-tree case in [test_sync_explorer.py](../tests/test_sync_explorer.py) to simulate an interrupted replacement. Do not touch the real skills.” | Demonstrate a failing case first. Verify convergence and the unchanged unrelated files. |
| Compatibility | “Compare the current read-only Studio tool inventory with the [compatibility record](compatibility.md). Flag changed signatures and propose a single isolated smoke test.” | Check the connected schema and primary documentation. Record build, mode and outcome before updating observed support. |
| Release engineering | “Compare the previous tag with the candidate. List changed templates, wrapper flags, receipts and evidence gaps. Prepare a migration checklist without tagging or uploading.” | Confirm the clean commit, review contents and run the [offline archive checks](releasing.md). Human approval owns publication. |
| Documentation | “Follow the instructions from a clean checkout. Check relative links and every command example. Identify missing dependencies and claims with no supporting evidence.” | Review proposed revisions against the code and actual observations. Mark checks that could not be performed. |

### What the project contributes

| Development question | Starting point | Evidence boundary |
| --- | --- | --- |
| Where is state owned and which Studio operation is appropriate? | [Explorer guide](../skills/roblox-ui-auto-layout/references/explorer-architecture.md), [audit](../skills/roblox-ui-auto-layout/scripts/ExplorerAudit.luau), [capability record](compatibility.md) and [recovery fixture](../benchmarks/fixtures/reconnect/brief.txt) | Inspect the current target and expected postcondition before mutation or retry. A simulated reconnect cannot certify the active Studio session. |
| Can a gameplay rule be reviewed independently? | [Encounter](../skills/roblox-combat-hitbox/assets/templates/Encounter.luau), [encounter checks](../tests/encounter.luau), [progression checks](../tests/expedition.luau) | The pure Luau tests exercise logic. Engine integration still needs an isolated session. |
| Do separate clients agree with the server? | [Stock race](evidence/stock-race.json) and [combat trial](evidence/combat-rejoin.json) | In the recorded stock test one balance fell from 100 to 70 and the other stayed at 200. In the combat test client C joined after B left and saw 72 health. Same-account rejoin remains unverified. |
| Does the interface work after a resize or interruption? | [Visual trials](visual-trials.md), [design study](reference-study.md) and [inventory exercise](../benchmarks/fixtures/window/brief.txt) | Match arithmetic checks with settled views and actual input. Report failures on individual devices separately. |
| Where can repeated work be removed? | [Route recommendation](routing.md), [shared Explorer synchronization](../CONTRIBUTING.md#keep-the-explorer-copies-in-sync) and [grader replay](benchmarks.md#reproduce-the-grader-checks) | Compare commands, time, tool calls and first-attempt outcomes under matched conditions. A local helper alone establishes no productivity gain. |

The existing [benchmark dashboard](benchmarks.md) includes a tied credit-repair result and qualitative screen trials. Use isolated sessions for any new model claim. Report an unsuccessful attempt alongside a successful repair. Source tests, maintainer reports and independently observed model sessions answer different questions.

## Counting usage responsibly

Keep each measure separate and name the source, UTC interval, collection date and known gaps. [GitHub traffic](https://docs.github.com/en/repositories/viewing-activity-and-data-for-your-repository/viewing-traffic-to-a-repository) provides a rolling 14-day view of visitors and full clones. The same actor can appear in more than one reporting window. Do not sum overlapping unique counts.

| Measure | What can be reported |
| --- | --- |
| Traffic | Views and unique visitors for the observed window. No installation or completed task is implied. |
| Clones | Full clones and GitHub's unique cloner count for the same window. Automation and maintainer activity may be included. |
| Independent reports | Distinct voluntary reports of actual attempts by external contributors, with outcomes and limitations. Group follow-ups on one task. A report is a self-report unless separately checked. |
| Verified users | Only distinct consenting developers whose use was independently demonstrated through an agreed, sanitized observation. Document the verification and deduplication method or leave this unknown. A maintainer replay verifies only the task itself. |

Use **unknown** for unavailable evidence. Keep maintainer exercises, CI and synthetic sessions out of adoption counts. Never solicit artificial stars, reviews or usage. This guide reports no adoption figures.

## Announcement drafts

These are drafts for an authorized maintainer. Check the current venue rules, public revision and links before using either.

### Roblox development forum · community resources

> **Can you reproduce a Studio UI or multiplayer bug in a small place?**
>
> [Roblox Studio MCP Skills](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills) is an independent, open-source collection of twelve workflows and Luau examples. It covers tasks such as testing a reward button after an interrupted press and checking which client saw a server decision. The examples include setup steps, expected results and known gaps.
>
> I'm looking for one focused test from developers who already have a suitable local setup. Try a held button on a phone or controller, or compare a Studio operation with the compatibility notes. A [field report](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=field-report.yml) with the build, input method and first result would help, including a blocked attempt. Please leave private games and account details out.

### Luau and coding-agent contributors

> **Looking for a second reviewer of small Roblox repair tasks**
>
> The [benchmark dashboard](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/blob/main/docs/benchmarks.md) separates offline grader checks from model comparisons. The earlier paired credit task tied. New Luau exercises cover state replay, interrupted effects, viewport changes, route selection and geometry transfer.
>
> Pick one brief and check whether its assertions miss a plausible incorrect answer. A small synthetic counterexample, expected outcome and Luau version would be useful. For a model comparison, please read the isolation protocol before opening any answers. [First contribution ideas](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/blob/main/ROADMAP.md) also include tasks that need no agent session.
