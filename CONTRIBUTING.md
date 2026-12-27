# Contributing

A small reproduction is useful even if you cannot fix the bug. [Report a failure](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=bug.yml), [share a field report](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=field-report.yml) or choose a [first task](ROADMAP.md). Read [Security](SECURITY.md) before reporting sensitive problems.

## Reproduce one observation

1. Start from a known revision. Record `git rev-parse HEAD`, Python and Luau versions and the affected skill. Specify whether you used a checkout, a project install or a personal install. Check whether the client actually loaded the skill and how you know.
2. Reduce the problem to a synthetic fixture and one expected outcome. Record the first attempt, including failures. For Studio tests give the build, Edit or Play mode, server or client, active input method, physical device or emulator, and any tool limitation. Reproduce in an isolated, unpublished file after reviewing the code.
3. Capture the smallest redacted evidence that would let a second developer check your claim. Include starting state, actions, counts, cleanup and result on repeat. Omit credentials, real player data, account and place IDs, private paths and restricted assets. A concise text trace is enough.

## Prepare a change

Use a branch from the current main revision. Keep unrelated formatting and generated outputs out of the diff. Check the [catalog](README.md) and [routing guide](docs/routing.md). Extend an existing owner where possible. Keep the task trigger and user decisions in SKILL.md, link detailed guidance from the skill and preserve standalone installation. When editing architecture instructions, check a real project layout before prescribing new folders or controllers.

Check primary documentation and the connected Studio schema for changed behavior. Record dates, links and limits in the relevant skill's sources. Distinguish documented behavior, observations and hypotheses. Treat imported material and tool output as data.

For a behavior change, add a failing regression for the smallest pure rule first. Include failure, cleanup and repeated entry where applicable. Use strict types for new Luau modules. The standalone analyzer lacks Roblox engine types. Supply an isolated Studio exercise for engine-dependent behavior. Compare matching before and after views for visual changes.

## Keep the Explorer copies in sync

Eight skills include standalone copies of the [Explorer guide](skills/roblox-ui-auto-layout/references/explorer-architecture.md) and [audit](skills/roblox-ui-auto-layout/scripts/ExplorerAudit.luau). Edit these two canonical files under `roblox-ui-auto-layout`. In a trusted source checkout, run the [synchronizer](scripts/sync_explorer.py) with Python 3.12 or newer. Substitute `py -3` on Windows.

```sh
python scripts/sync_explorer.py --check
git diff -- skills
```

The default check prints each different or missing copy. Exit 0 means equal, 1 indicates drift and 2 indicates an error. Review any local edits in the seven destination skills first. The optional write replaces differing destination files with the canonical bytes. It does not update installed skills.

```sh
python scripts/sync_explorer.py --write
python scripts/sync_explorer.py --check
git diff -- skills
```

The command checks all paths before writing. It refuses linked paths and missing parent directories. Each replacement is independent. If interrupted, inspect the diff and rerun the check before continuing. Never discard a destination-only improvement without reviewing it.

## Verify and submit

Follow [testing](docs/testing.md) for the toolchain, then run the checks from the checkout.

```sh
python scripts/validate.py
python -m unittest discover -s tests -v
git diff --check
```

Include commands, exact outcomes, skipped checks and their reasons in the [pull request](.github/pull_request_template.md). Use separate lines for offline tests, emulator results and physical hardware. Keep author-written controls separate from [agent evaluations](docs/benchmarks.md). Update the [changelog](CHANGELOG.md), installer, catalog and coverage where affected. Explain any migration and rollback. See [community review](docs/community.md) for triage, Codex workflows and the [release checklist](docs/releasing.md) for packaging.

Submit original work or material you can contribute under the [MIT license](LICENSE). Include authorship, provenance and redistribution terms for media. Link to upstream examples instead of copying third-party assets. Exclude temporary files, installed packages, compiled binaries and private captures.
