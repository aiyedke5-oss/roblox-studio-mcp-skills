# Roblox Studio MCP Skills

[![Validation](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/workflows/validate.yml/badge.svg?branch=main)](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/workflows/validate.yml) [**v0.3.0**](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/releases/tag/v0.3.0) · [Install](#install) · [12 skills](#choose-a-skill) · [Demos](#see-it-in-studio) · [Test results](docs/field-report.md) · [Roadmap](ROADMAP.md)

Build and test Roblox experiences with Codex and Studio’s built-in MCP server. Each of these twelve independent [Agent Skills](https://agentskills.io/specification) pairs a task with reusable Luau and a way to check the result, from a missed tap on a phone to a duplicate reward on the server.

Created and maintained by [**aiyedke5-oss**](https://github.com/aiyedke5-oss) with AI assistance from **GPT-6.3 Astra** in Codex.

| Daily Rewards | Pet Fusion |
| :---: | :---: |
| [![Daily Rewards in Turkish with six daily cards and a seventh-day chest](docs/images/gui/daily-rewards.png)](docs/images/gui/daily-rewards.png) | [![Pet Fusion inventory with twelve pets, three slots and a mystery egg](docs/images/gui/pet-fusion.png)](docs/images/gui/pet-fusion.png) |
| **Update Log** | **In-game HUD** |
| [![Update Log in Turkish with four chapters and a treasure event](docs/images/gui/update-log.png)](docs/images/gui/update-log.png) | [![The in-game sidebar with Rewards, Fusion and News shortcuts](docs/images/gui/hud.png)](docs/images/gui/hud.png) |

[Watch the Studio recordings](showcase/README.md) · [Explore the GUI components](skills/roblox-gui-design/SKILL.md) · [Compare two screen designs with and without a skill](docs/visual-trials.md)

## Install

Download the [v0.3.0 release](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/releases/tag/v0.3.0) and extract it, or clone the tag below. Run the installer from the project folder with Python 3.12+. On Windows substitute `py -3` for `python3`. The installer needs only the standard library and works offline.

```sh
git clone --depth 1 --branch v0.3.0 https://github.com/aiyedke5-oss/roblox-studio-mcp-skills.git
cd roblox-studio-mcp-skills
python3 scripts/install.py install --skill roblox-gui-design
python3 scripts/install.py check --skill roblox-gui-design
```

Omit the skill option on both commands for the full collection. Default destination is `~/.agents/skills`. See [manual installation and upgrades](#manual-installation) for other locations. Installation grants no permissions, adds no plugins and changes no place.

After [connecting Studio](#connect-roblox-studio), try this in a disposable place.

> $roblox-gui-design Build a daily reward button with a local counter. Press and hold it, close the panel, then reopen it. Verify that the scale resets and one tap increments the counter once. Keep all rewards local to this preview.

## Choose a skill

| Skill | Use it for | Observable result |
| --- | --- | --- |
| [`safe-mcp-world-building`](skills/safe-mcp-world-building/SKILL.md) | Greyboxing, modular structures, Terrain and art direction | Bounded edits, validated pivots, walkable routes and recovery steps |
| [`mcp-playtest-debugger`](skills/mcp-playtest-debugger/SKILL.md) | Reproducing bugs and isolating the first failure | A per-case verdict, client/server evidence and regression checks |
| [`luau-server-authority`](skills/luau-server-authority/SKILL.md) | Remote contracts, permissions, budgets and server-owned grants | A validated request and one authorized outcome per operation |
| [`roblox-datastore-profiles`](skills/roblox-datastore-profiles/SKILL.md) | Persistent profiles, migration, leases, retries and shutdown | Mocked failure cases and explicit ownership rules |
| [`roblox-ui-auto-layout`](skills/roblox-ui-auto-layout/SKILL.md) | Art direction, native menus, inventory, HUD and adaptive controls | Editable screens, loaded icons, measured bounds, input and motion checks |
| [`roblox-combat-hitbox`](skills/roblox-combat-hitbox/SKILL.md) | Melee, combos, area attacks, dashes and projectile contact | Validated reach, cover, defenses and hit deduplication |
| [`roblox-npc-pathfinding`](skills/roblox-npc-pathfinding/SKILL.md) | NPC state transitions, movement and route recovery | Bounded replanning and cleanup on target changes |
| [`roblox-performance-optimizer`](skills/roblox-performance-optimizer/SKILL.md) | Frame spikes, memory, physics, rendering and replication | Comparable measurements and regression checks |
| [`roblox-gui-design`](skills/roblox-gui-design/SKILL.md) | Classic simulator components, motion and rewards | Tactile controls, interrupted transitions and cleanup |
| [`roblox-mesh-materials`](skills/roblox-mesh-materials/SKILL.md) | Procedural meshes, UVs, PBR, Blender and Three.js | Checked topology, material channels, scale and import handoff |
| [`roblox-character-animation`](skills/roblox-character-animation/SKILL.md) | Rigs, locomotion, IK and action transitions | Marker ownership, priority and cancellation on replacement |
| [`roblox-vfx`](skills/roblox-vfx/SKILL.md) | Impacts, auras, trails and camera feedback | Client effects with admission limits and teardown |

For a shop use UI Auto Layout for screen composition and safe areas, then GUI Design for tactile controls and motion. Match the game’s art direction. Keep one handler per action. Server Authority validates purchases while Profiles owns persistence. In combat keep damage on the server and use animation markers for presentation.

## See it in Studio

- **[GUI gallery](showcase/README.md)** — follow the [daily claim](showcase/daily.mp4), [pet selection and merge](showcase/fusion.mp4) and [update history](showcase/updates.mp4) in Play. The four screenshots above show the maintainer’s Turkish interfaces. The installed skills contain guidance and components. The gallery artwork and complete screens stay outside the packages.
- **[Kiln](docs/kiln.md)** — build three ceramic vessels with a [procedural mesh generator](skills/roblox-mesh-materials/assets/templates/Lathe.luau) and four material maps. [Check the Blender and Three.js handoff](skills/roblox-mesh-materials/references/import.md).
- **[Sunfin Bay](docs/sunfin.md)** — inspect an editable [surf shop](docs/images/shop-desktop.jpg), inventory and settings. The two hosted images require access or replacements.

For more UI examples, see the [eight style studies](skills/roblox-ui-auto-layout/references/visual-style/studies.md) and [illustration provenance](docs/visual-assets.md).

## More examples

> $roblox-mesh-materials Build a local glazed urn preview. Use four profile rings and 16 segments. Verify 66 vertices, 128 faces, the UV seam and the base height. Keep all assets local.

> $safe-mcp-world-building Extend a pier by 16 studs without moving its shore socket. Preview overlaps and the recovery plan before editing.

> $roblox-character-animation Cancel a reload on unequip. Show that a late marker from the old track cannot trigger another burst.

> $roblox-datastore-profiles Use a mock store to replay a receipt after a lost response. Verify the player gets exactly one unlock.

> $mcp-playtest-debugger Reproduce a missed tap in portrait. Compare the input position, Activated count and server decision. Restore the simulator.

## Install options and upgrades

### Manual installation

Copy a complete directory from `skills/` to `$HOME/.agents/skills/` for personal use or to `.agents/skills/` at the root of your project for project-local use. For example, the installed entry point should be `.agents/skills/roblox-ui-auto-layout/SKILL.md`. Keep agents, references, scripts, templates and images together. Back up and compare an existing folder before replacing it.

These are [Codex discovery locations](https://developers.openai.com/codex/skills/). Avoid duplicate skill names across locations. In Codex CLI type `$` to check discovery. Restart Codex if a new entry does not appear. A different client needs compatible Agent Skills discovery and, for live work, local stdio MCP support.

### Scripted installation

The wrappers share a [Python 3.12+ installer](scripts/install.py) using only the standard library. They run locally without downloading dependencies. Review the script and use a dedicated skills directory. The examples show independent commands. Choose the ones you need.

| Action | [PowerShell](install.ps1) | [macOS / Linux](install.sh) |
| --- | --- | --- |
| Inspect collection status | `./install.ps1 list` | `sh install.sh list` |
| Install all missing skills | `./install.ps1 install` | `sh install.sh install` |
| Verify against checkout | `./install.ps1 check` | `sh install.sh check` |
| Install just one | `./install.ps1 install -Skill roblox-ui-auto-layout` | `sh install.sh install --skill roblox-ui-auto-layout` |
| Upgrade the collection | `./install.ps1 update` | `sh install.sh update` |
| Remove one to backup | `./install.ps1 remove -Skill roblox-ui-auto-layout` | `sh install.sh remove --skill roblox-ui-auto-layout` |

Use `-Root` or `--root` for a custom path, for example `./install.ps1 list -Root './.agents/skills'`. For a single upgrade add the same skill option to `update`.

- `install` skips existing destinations. `list` reports absent, managed, legacy or protected for the twelve known names.
- To migrate from **v0.1.0 or v0.2.0**, first run `list`. An exact original copy with matching files is recognized as legacy even with Windows line endings. `update` upgrades unchanged legacy or installer-managed copies and installs missing skills. It does not pull Git changes.
- `check` compares managed copies with this checkout. For a partial installation select one skill. An unchanged standalone GUI build with its original receipt can migrate using `update --skill roblox-gui-design` at its current root.
- Locally changed or unfamiliar folders block update and removal. Review and merge them manually. Symlinks and junctions are refused. Keep the installer fingerprint inside managed folders.
- Updates and removals move old copies to printed backup paths beside the skills directory. To restore one, move the current folder out of discovery and move the backup into the original location. Each replacement is separate. Avoid concurrent installers and check `list` after interruption.

## Connect Roblox Studio

1. Install the latest Roblox Studio and a Codex client with local stdio MCP support. Only connect clients you trust. The server can access other places available to your Studio account.
2. In Studio, open **Assistant Settings → MCP Servers** and enable Studio as an MCP server. Labels may vary by build.
3. Select **Codex CLI** in **Quick connect** if available. Otherwise follow the [official Studio MCP setup](https://create.roblox.com/docs/studio/mcp) and [Codex MCP configuration](https://developers.openai.com/codex/mcp/). Restart the client after configuring the connection.
4. Open a disposable local place. Ask Codex to run this read-only check before editing.

> List connected Roblox Studio instances. Identify my local test place, report its mode and available data models, and inspect only the top level of Workspace. Make no changes.

If no instance appears, check the Studio connection indicator and client configuration. If several match, specify the intended file or place ID.

The local [capability audit](docs/compatibility.md) covers Studio 0.751.0.7511605 and the 50 tools advertised by RobloxStudio MCP 1.0.0. Verify the actual schema before using a tool. The observed play control cannot select Server & Clients, and console output has no side filter. Asset permissions, generation, history recording and performance counters are environment-dependent. No automatic publishing, guaranteed rollback or production data access is assumed.

## Safety principles

- Confirm the target and scope before writing. Keep a recoverable copy for destructive edits. Never assume a timed-out operation did nothing.
- Keep authored changes in Edit separate from observations in Play. Preserve sessions started by someone else.
- Isolate live services. Studio can access production data when API access is enabled. Follow Roblox's [data store guidance](https://create.roblox.com/docs/cloud-services/data-stores) and use a separate test environment.
- Treat client input as untrusted. Validate permissions and commit rewards on the server. The example resets on rejoin and does not implement persistence.
- Keep logs free of credentials and personal data. Saving, publishing and changing permissions require explicit scope.

The [shop example](skills/luau-server-authority/references/shop.md) uses session-only currency. The [profile template](skills/roblox-datastore-profiles/assets/templates/Profile.luau) supplies pure transforms for an application-owned persistence adapter. Review and integrate modules individually. Keep test fixtures out of shipped experiences.

## Evidence and participation

| Question | Where to look |
| --- | --- |
| What actually ran? | The [field report](docs/field-report.md) records each skill’s checks and limitations. For example, the inventory test covered 48 cells at four viewport sizes. |
| How do I reproduce it? | Follow the [offline and Studio test guide](docs/testing.md) or inspect the [Windows and Ubuntu runs](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/workflows/validate.yml). Hosted CI runs without a Roblox account. |
| Does a skill help? | The [26-case protocol](docs/benchmarks.md) separates tasks from measured results. Both conditions passed all three credit-repair trials. The [visual trials](docs/visual-trials.md) include first attempts and revisions. |
| Which tools are available? | Compare the [Studio MCP capability audit](docs/compatibility.md) with the tools in your session. See the [earlier verification record](docs/verification.md) for historical results. |

Tried a skill on your own project? [Share a field report](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=field-report.yml) or [report a bug](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=bug.yml). A small reproduction, including a failed attempt, helps us decide what to test next.

[Contributing](CONTRIBUTING.md) · [Roadmap](ROADMAP.md) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md) · [Releasing](docs/releasing.md) · [MIT license](LICENSE)

Independent community project, unaffiliated with Roblox or OpenAI. Original code and illustrations are covered by the repository license. Roblox hosting permissions, platform content and third-party tools retain their respective terms.
