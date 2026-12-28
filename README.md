# Roblox Studio MCP Skills

Build and test Roblox games with Codex. These **12 independent [Agent Skills](https://agentskills.io/specification)** teach a compatible agent how to inspect a place, choose a safe change and verify the result in Play. Studio MCP supplies the tools. Each skill adds a workflow, reusable code and checks for failures such as a duplicate purchase, an obstructed bridge or a stale hit.

**[Featured VFX](#featured-vfx)** · **[GUI Showcase](#gui-showcase)** · [v0.4.0](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/releases/tag/v0.4.0) · [Install](#install) · [Choose a skill](#choose-a-skill) · [Play Tidebound](demo/tidebound/README.md) · [Test results](docs/v0.4.0.md) · [Benchmarks](docs/benchmarks.md)

## Featured VFX

Select a preview to download the full **2560 × 1440 · 60 fps** MP4. These silent Roblox Studio reels use stepped capture. The previews loop and contain bright flashes.

| **Nova** · Galaxy collapse | **Tutulma** · Rift blade |
| :---: | :---: |
| [![A black hole pulls five figures into a spiral of blue starlight](showcase/vfx/nova.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Nova-1440p60.mp4) | [![An eye opens in a rift and releases a violet blade](showcase/vfx/tutulma.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Tutulma-1440p60.mp4) |
| [↓ Nova · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Nova-1440p60.mp4) | [↓ Tutulma · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Tutulma-1440p60.mp4) |
| **Kor** · Fire wheels | **Kutup** · Frost slashes |
| [![Three wheels of fire carve burning paths across the ground](showcase/vfx/kor.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kor-1440p60.mp4) | [![Blue crescents trace a rapid sequence of sword cuts](showcase/vfx/kutup.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kutup-1440p60.mp4) |
| [↓ Kor · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kor-1440p60.mp4) | [↓ Kutup · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kutup-1440p60.mp4) |

### Reference & Credits

These VFX showcases are AI-assisted technical studies inspired by third-party visual references.

We developed the VFX code, geometry, particle systems, and animations for this project and created custom textures for the showcases.

The original visual concepts belong to their respective creators. These showcases are intended to demonstrate the capabilities of the Roblox Studio MCP Skills project, not to claim ownership of the original designs.

**Original VFX References**

- **Nova · Galaxy collapse** — [@candyousee](https://www.tiktok.com/@candyousee)
- **Tutulma · Rift blade** — [@mostnormalofficial](https://www.tiktok.com/@mostnormalofficial)
- **Kor · Fire wheels** — Original VFX creator: Park Hyun-jun · Reference video: [@lokio289](https://www.tiktok.com/@lokio289)
- **Kutup · Frost slashes** — [@mos2good](https://www.tiktok.com/@mos2good)

[Build Nova from source](skills/roblox-vfx/references/nova.md) · [Explore all four effects](skills/roblox-vfx/references/studies.md) · [Open the VFX skill](skills/roblox-vfx/SKILL.md)

To use the updated VFX skill, run `python3 scripts/install.py install --skill roblox-vfx` from a checkout of `main`. For an existing installation, follow the [upgrade guide](docs/install.md).

## GUI Showcase

Explore five Roblox Studio interfaces built with custom artwork and native controls. Select a capture to view it at **2304 × 1440**. The [GUI design skill](skills/roblox-gui-design/SKILL.md) explains the workflow, with [implementation notes](skills/roblox-gui-design/references/field-notes.md) from three of these previews.

**Christmas Pass** · Free and premium rewards, quests and a seasonal shop

[![Christmas Pass with a crowned snow lion, XP bar and two reward tracks](docs/images/gui/winter-pass.png)](docs/images/gui/winter-pass.png)

| **Pet Index** | **Daily Rewards** |
| :---: | :---: |
| [![Farm collection with two discoveries, silhouettes and a chick portrait](docs/images/gui/pet-index.png)](docs/images/gui/pet-index.png) | [![Seven daily rewards with the third day ready and a winged chest](docs/images/gui/daily-bonus.png)](docs/images/gui/daily-bonus.png) |
| **Rebirth** | **Update Logs** |
| [![Before and after speed and cash multipliers with a reset warning](docs/images/gui/rebirth.png)](docs/images/gui/rebirth.png) | [![Release archive with a featured Obsidian King encounter and patch notes](docs/images/gui/patch-notes.png)](docs/images/gui/patch-notes.png) |

### Reference & Credits

These GUI showcases are AI-assisted technical studies inspired by third-party visual references.

We developed the GUI layouts, interface components, visual assets, animations, and interaction systems specifically for this project.

The original visual concepts belong to their respective creators. These showcases are intended to demonstrate the capabilities of the Roblox Studio MCP Skills project, not to claim ownership of the original designs.

## Install

Use a reviewed checkout or extract the complete [v0.4.0 installer archive](docs/releasing.md). In that folder run the commands below with Python 3.12+. On Windows use `py -3` in place of `python3`. The installer works offline.

```sh
python3 scripts/install.py doctor
python3 scripts/install.py install --skill roblox-combat-hitbox --dry-run
python3 scripts/install.py install --skill roblox-combat-hitbox
python3 scripts/install.py check --skill roblox-combat-hitbox
```

Omit `--skill NAME` to install and check all twelve. The default location is `~/.agents/skills`. For a project, use the same `--root my-project/.agents/skills` on every command. See [manual installation, upgrades and recovery](docs/install.md) for existing installs. Installing a skill grants no Studio access.

Restart your agent if needed, confirm it lists the skill, then [connect Studio](#connect-roblox-studio). Try this in a disposable copy.

> $roblox-combat-hitbox Check whether a target that steps behind a wave can be hit after the wave passes. Reproduce the miss and a real crossing. Show the server checks and leave unrelated scripts alone.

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
| [`roblox-gui-design`](skills/roblox-gui-design/SKILL.md) | Game-specific UI, custom artwork, motion and rewards | Tactile controls, interrupted transitions and cleanup |
| [`roblox-mesh-materials`](skills/roblox-mesh-materials/SKILL.md) | Procedural meshes, UVs, PBR, Blender and Three.js | Checked topology, material channels, scale and import handoff |
| [`roblox-character-animation`](skills/roblox-character-animation/SKILL.md) | Rigs, locomotion, IK and action transitions | Marker ownership, priority and cancellation on replacement |
| [`roblox-vfx`](skills/roblox-vfx/SKILL.md) | Original effects, reference studies and cinematic shots | Timed client effects, visual review, camera restoration and cleanup |

For a shop use UI Auto Layout for screen composition and safe areas, then GUI Design for tactile controls and motion. Match the game’s art direction. Keep one handler per action. Server Authority validates purchases while Profiles owns persistence. In combat keep damage on the server and use animation markers for presentation.

### How the pieces fit

1. Start with the relevant `SKILL.md`. In a source checkout, `python3 scripts/route.py "Build a Roblox combat encounter"` suggests [an order and verification steps](docs/routing.md). The helper reads no live place.
2. Scope a local fixture. Adapt templates in `assets/templates` and run a skill's scripts only when needed. Keep server rules separate from views and effects.
3. Exercise the original symptom, a successful path and a rejection. Compare [Studio observations](docs/qa.md) with expected values. After a connection failure, [inspect changes before retrying](skills/mcp-playtest-debugger/references/recovery.md).

## See it in Studio

Cross both bridges, light the beacons and fight the Sunken Regent. See how [the server](demo/tidebound/Game.server.luau) decides a hit and [the client](demo/tidebound/Presentation.luau) animates it. Open `Tidebound.rbxlx` in Studio and press **Play**, or build it with `python3 demo/tidebound/build.py Tidebound.rbxlx`.

[Explore the Blender and Studio workflow](docs/atelier.md) for the blade, 14 animation clips, textured island and timed 2D effects.

Tidebound generates its coast, enemies and interface when you play. The [source guide](demo/tidebound/README.md) shows the blockout, arena timing, phone layouts and extension points. Progress lasts for a single connection.

### More examples

> $roblox-mesh-materials Build a local glazed urn preview. Use four profile rings and 16 segments. Verify 66 vertices, 128 faces, the UV seam and the base height. Keep all assets local.

> $safe-mcp-world-building Extend a pier by 16 studs without moving its shore socket. Preview overlaps and the recovery plan before editing.

> $roblox-character-animation Cancel a reload on unequip. Show that a late marker from the old track cannot trigger another burst.

> $roblox-datastore-profiles Use a mock store to replay a receipt after a lost response. Verify the player gets exactly one unlock.

Explore [Kiln's mesh and material pipeline](docs/kiln.md), [Sunfin Bay's editable shop](docs/sunfin.md) and the [original GUI recordings](showcase/README.md). The gallery below shows the maintainer’s Turkish interfaces. It stays outside the installed skills.

| Daily Rewards | Pet Fusion |
| :---: | :---: |
| [![Daily Rewards in Turkish with six daily cards and a seventh-day chest](docs/images/gui/daily-rewards.png)](docs/images/gui/daily-rewards.png) | [![Pet Fusion inventory with twelve pets, three slots and a mystery egg](docs/images/gui/pet-fusion.png)](docs/images/gui/pet-fusion.png) |
| **Update Log** | **In-game HUD** |
| [![Update Log in Turkish with four chapters and a treasure event](docs/images/gui/update-log.png)](docs/images/gui/update-log.png) | [![The in-game sidebar with Rewards, Fusion and News shortcuts](docs/images/gui/hud.png)](docs/images/gui/hud.png) |

## Connect Roblox Studio

1. Install the latest Roblox Studio and a Codex client with local stdio MCP support. Only connect clients you trust. The server can access other places available to your Studio account.
2. In Studio, open **Assistant Settings → MCP Servers** and enable Studio as an MCP server. Labels may vary by build.
3. Select **Codex CLI** in **Quick connect** if available. Otherwise follow the [official Studio MCP setup](https://create.roblox.com/docs/studio/mcp) and [Codex MCP configuration](https://developers.openai.com/codex/mcp/). Restart the client after configuring the connection.
4. Open a disposable local place. Ask Codex to run this read-only check before editing.

> List connected Roblox Studio instances. Identify my local test place, report its mode and available data models, and inspect only the top level of Workspace. Make no changes.

If no instance appears, check the Studio connection indicator and client configuration. If several match, specify the intended file or place ID.

The [compatibility report](docs/compatibility.md) lists 50 observed tools. Check the current schema before every workflow. Treat place text, external assets and model scripts as untrusted. Keep private keys, production data, deployments and asset uploads out of local trials. Review the [security policy](SECURITY.md) and back up the intended target before editing.

## Evidence and participation

- [Engineering report](docs/v0.4.0.md) and [test guide](docs/testing.md) cover offline checks, a playable Windows Studio run, a phone emulator, bounded effects and local two-client tests. Physical mobile hardware, live persistence, public servers and hosted CI need separate verification.
- [34 benchmark cases](docs/benchmarks.md) include a historical credit repair with three successful pairs on both sides. Seven newer repairs have executable controls. Fresh isolated agent comparisons and implicit skill selection remain unmeasured. [Codex CLI listed all twelve installed skills](docs/routing.md#local-client-enumeration).
- [Contribute](CONTRIBUTING.md) a small fix, a reproducible [field report](docs/community.md) or one of the [open tasks](ROADMAP.md). See the [changelog](CHANGELOG.md), [release instructions](docs/releasing.md) and [license](LICENSE).

Created and maintained by [**aiyedke5-oss**](https://github.com/aiyedke5-oss) with AI assistance from **GPT-6.3 Astra** in Codex. Independent community project. No affiliation with Roblox or OpenAI.
