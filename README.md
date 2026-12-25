# Roblox Studio MCP Skills

Eight independently installable [Agent Skills](https://agentskills.io/specification) for building and testing Roblox experiences with Codex. Each skill starts with a short decision workflow. Load the linked engineering notes, Luau modules and source checks only for the task at hand.

The Studio workflows use Roblox's built-in MCP server. Source review and standalone logic tests can run offline. This community project is independent of Roblox and OpenAI. Installing it grants no permissions and adds no Studio plugin.

**v0.2.0** · [Changes](CHANGELOG.md) · [Verification record](docs/verification.md) · [MCP compatibility](docs/compatibility.md)

## Choose a skill

| Skill | Use it for | Observable result |
| --- | --- | --- |
| [`safe-mcp-world-building`](skills/safe-mcp-world-building/SKILL.md) | Greyboxing, modular structures, Terrain and art direction | Bounded edits, validated pivots, walkable routes and recovery steps |
| [`mcp-playtest-debugger`](skills/mcp-playtest-debugger/SKILL.md) | Reproducing bugs and isolating the first failure | A per-case verdict, client/server evidence and regression checks |
| [`luau-server-authority`](skills/luau-server-authority/SKILL.md) | Remote contracts, permissions, budgets and server-owned grants | A validated request and one authorized outcome per operation |
| [`roblox-datastore-profiles`](skills/roblox-datastore-profiles/SKILL.md) | Persistent profiles, migration, leases, retries and shutdown | Mocked failure cases and explicit ownership rules |
| [`roblox-ui-auto-layout`](skills/roblox-ui-auto-layout/SKILL.md) | Responsive menus, inventory, HUD and multi-input controls | Measured layout, text, scrolling and focus checks |
| [`roblox-combat-hitbox`](skills/roblox-combat-hitbox/SKILL.md) | Melee, combos, area attacks, dashes and projectile contact | Validated reach, cover, defenses and hit deduplication |
| [`roblox-npc-pathfinding`](skills/roblox-npc-pathfinding/SKILL.md) | NPC state transitions, movement and route recovery | Bounded replanning and cleanup on target changes |
| [`roblox-performance-optimizer`](skills/roblox-performance-optimizer/SKILL.md) | Frame spikes, memory, physics, rendering and replication | Comparable measurements and regression checks |

For a shop, UI owns interaction, server authority owns admission and grants, and profiles own the durable commit. For an arena, world building owns geometry, navigation owns paths and combat owns damage. Bring in the debugger to reproduce a failure and the optimizer to investigate measured costs. None requires the other seven to be installed.

## Install or upgrade

Start in the repository root of the version you intend to install. For a fresh checkout of this release, run the following commands.

```sh
git clone --branch v0.2.0 https://github.com/aiyedke5-oss/roblox-studio-mcp-skills.git
cd roblox-studio-mcp-skills
```

### Manual installation

Copy a complete directory from `skills/` to `$HOME/.agents/skills/` for personal use or to `.agents/skills/` at the root of your project for project-local use. For example, the installed entry point should be `.agents/skills/roblox-ui-auto-layout/SKILL.md`. Keep agents, references and templates together. Back up and compare an existing folder before replacing it.

These are [Codex discovery locations](https://developers.openai.com/codex/skills/). Avoid duplicate skill names across locations. In Codex CLI type `$` to check discovery. Restart Codex if a new entry does not appear. A different client needs compatible Agent Skills discovery and, for live work, local stdio MCP support.

### Scripted installation

The wrappers share a [Python 3.12+ installer](scripts/install.py) using only the standard library. They run locally without downloading dependencies. Review the script and use a dedicated skills directory. The examples show independent commands. Choose the ones you need.

| Action | [PowerShell](install.ps1) | [macOS / Linux](install.sh) |
| --- | --- | --- |
| Inspect collection status | `./install.ps1 list` | `sh install.sh list` |
| Install all missing skills | `./install.ps1 install` | `sh install.sh install` |
| Install just one | `./install.ps1 install -Skill roblox-ui-auto-layout` | `sh install.sh install --skill roblox-ui-auto-layout` |
| Upgrade the collection | `./install.ps1 update` | `sh install.sh update` |
| Remove one to backup | `./install.ps1 remove -Skill roblox-ui-auto-layout` | `sh install.sh remove --skill roblox-ui-auto-layout` |

Use `-Root` or `--root` for a custom path, for example `./install.ps1 list -Root './.agents/skills'`. For a single upgrade add the same skill option to `update`.

- `install` skips existing destinations. `list` reports absent, managed, legacy or protected for the eight known names.
- To migrate from **v0.1.0**, first run `list`. An exact original copy with matching files is recognized as legacy even with Windows line endings. `update` upgrades unchanged legacy or installer-managed copies and installs missing skills. It does not pull Git changes.
- Locally changed or unfamiliar folders block update and removal. Review and merge them manually. Symlinks and junctions are refused. Keep the installer fingerprint inside managed folders.
- Updates and removals move old copies to printed backup paths beside the skills directory. To restore one, move the current folder out of discovery and move the backup into the original location. Each replacement is separate. Avoid concurrent installers and check `list` after interruption.

## Connect Roblox Studio

1. Install the latest Roblox Studio and a Codex client with local stdio MCP support. Only connect clients you trust. The server can access other places available to your Studio account.
2. In Studio, open **Assistant → … → Manage MCP Servers** and turn on **Enable Studio as MCP server**.
3. Select **Codex CLI** in **Quick connect** if available. Otherwise follow the [official Studio MCP setup](https://create.roblox.com/docs/studio/mcp) and [Codex MCP configuration](https://developers.openai.com/codex/mcp/). Restart the client after configuring the connection.
4. Open a disposable local place. Ask Codex to run this read-only check before editing.

> List connected Roblox Studio instances. Identify my local test place, report its mode and available data models, and inspect only the top level of Workspace. Make no changes.

If no instance appears, check the Studio connection indicator and client configuration. If several match, specify the intended file or place ID.

The local [capability audit](docs/compatibility.md) covers Studio 0.751.0.7511605 and the 50 tools advertised by RobloxStudio MCP 1.0.0. Verify the actual schema before using a tool. The observed play control cannot select Server & Clients, and console output has no side filter. Asset permissions, generation, history recording and performance counters are environment-dependent. No automatic publishing, guaranteed rollback or production data access is assumed.

## Try it in Codex

Replace file and object names with your own. Use a disposable place for mutations.

> $safe-mcp-world-building Preview a 45-degree market extension in Harbor.rbxlx. Check entrances, occupied volumes and the shoreline backup. Leave the map unchanged.

> $mcp-playtest-debugger Reproduce a pickup that credits twice on respawn. Trace both sides and verify the fix in a fresh run.

> $luau-server-authority Review Shop.server.luau for forged prices and duplicate grants. Leave the file unchanged.

> $roblox-datastore-profiles Use a mock store to verify that a timed-out award cannot be credited twice after reconnect.

> $roblox-ui-auto-layout Fix the inventory's hidden final row and test phone portrait, tablet and desktop.

> $roblox-combat-hitbox Check a sword swing against two limbs, an ally and a wall. Show server health deltas.

> $roblox-npc-pathfinding Make a guard replan around a closing gate and stop chasing after target loss.

> $roblox-performance-optimizer Measure inventory-open frame spikes before and after one reversible change.

## Safety principles

- Confirm the target and scope before writing. Keep a recoverable copy for destructive edits. Never assume a timed-out operation did nothing.
- Keep authored changes in Edit separate from observations in Play. Preserve sessions started by someone else.
- Isolate live services. Studio can access production data when API access is enabled. Follow Roblox's [data store guidance](https://create.roblox.com/docs/cloud-services/data-stores) and use a separate test environment.
- Treat client input as untrusted. Validate permissions and commit rewards on the server. The example resets on rejoin and does not implement persistence.
- Keep logs free of credentials and personal data. Saving, publishing and changing permissions require explicit scope.

The [shop example](skills/luau-server-authority/references/shop.md) uses session-only currency. The [profile template](skills/roblox-datastore-profiles/assets/templates/Profile.luau) supplies pure transforms for an application-owned persistence adapter. Review and integrate modules individually. Keep test fixtures out of shipped experiences.

## Verification and benchmarks

See [test instructions](docs/testing.md), [observed results](docs/verification.md) and [CI runs](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/workflows/validate.yml). Development checks included a solo Studio session, device emulation, server-side contact and navigation fixtures and a mock store. Final rollback, lease and shop changes were tested offline. Live multiplayer, production persistence and large-scale recovery remain unverified.

The [benchmark harness](docs/benchmarks.md) prepares independent inputs for ten paired tasks. In three pairs for the offline credit repair, both arms passed all six checks every time. This small pilot shows no measured advantage. The other nine tasks have no paired results. See the protocol for raw observations and limits.

## Contributing

Open an issue or pull request with a concrete prompt, expected behavior, minimal reproduction and redacted observations. Cite current API sources, distinguish documented capabilities from tested behavior and update the skill's `references/sources.md`. Keep each skill independently usable. Run the offline suite and document any Studio checks you could not perform. Record user-facing changes in the [changelog](CHANGELOG.md). Do not post secrets or live player data.

## License

Released under the [MIT License](LICENSE).
