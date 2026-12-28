# Choose a workflow

For production requests use the tools list in the JSON recommendation. Without an inventory, entries say `inspect`. Use repeated `--available Blender --available "Roblox Studio"` options to supply an observed inventory. This reports gaps without launching applications. Verify actual versions, target access, selection and export paths before proceeding. Keep simple fixes local. For a complex hero prop, use Blender silhouettes and multi-view inspection before the Studio grip test. For a full map combine hero assets, modular terrain, texture passes and route probes. For authored actions start with rig and marker inspection. For a VFX Studio brief inspect the installed library, then time approved sheets in the target scene. When a UI redesign is requested, check Figma draft access and native component interaction separately. See [the production run](atelier.md).

Run the [read-only helper](../scripts/route.py) in the source checkout or source ZIP. It recommends an ordered list of entry points, an owner and a check for each step. It does not install skills, contact a service, activate a client or grant permission to edit a game.

```sh
python scripts/route.py "Build a Roblox combat encounter"
python scripts/route.py "Roblox daily rewards and inventory" --json
python scripts/route.py "Roblox UI layout" --include roblox-gui-design
python scripts/route.py "Roblox session-only shop" --exclude roblox-gui-design
```

Start with the smallest relevant task. The matcher recognizes English terms including Roblox, Luau, R15 and engine names. A museum inventory request produces no match. A button animation selects component guidance. A complete encounter expands into multiple owners. Scope phrases include `UI only`, `server only`, `local preview` and `session only`. General negation, context, languages and product intent still require judgment. Repeat `--include` or `--exclude` to override recommendations. Excluding a guide leaves its safety obligations with the developer.

**Before editing**, inspect the existing owner, active DataModel, tool schemas, command boundaries, rollback state and test fixture. Use a matching baseline if performance is in scope. Resolve each step just in time. Start with its SKILL.md and load only references tied to an open question. Preserve existing controllers. A step may be a review of an existing module. If a recommended skill is absent, inspect the [installation](install.md) and state any evidence gaps.

## A combat encounter

| Sequence | Owner | Contract at the handoff |
| --- | --- | --- |
| 1 | [World](../skills/safe-mcp-world-building/SKILL.md) and optional [mesh](../skills/roblox-mesh-materials/SKILL.md) | Define the encounter bounds, spawn clearance, walkable routes and cover. Agree on collider dimensions before actor placement. |
| 2 | [Server validation](../skills/luau-server-authority/SKILL.md) | A single remote handler checks caller, shape, admission, rate and session. It passes intent to combat. |
| 3 | [NPC](../skills/roblox-npc-pathfinding/SKILL.md) and [combat](../skills/roblox-combat-hitbox/SKILL.md) | One scheduler owns NPC movement. Combat rechecks reach, obstruction, team and active window. One server resolver writes damage. Expose only accepted action identity and public result data. |
| 4 | [Animation](../skills/roblox-character-animation/SKILL.md) and [VFX](../skills/roblox-vfx/SKILL.md) | One controller plays the action. Cosmetic cues share an action ID and expire on replacement, unequip, death or stream-out. Cosmetic callbacks have no damage authority. |
| 5 | [Layout](../skills/roblox-ui-auto-layout/SKILL.md) and [component feedback](../skills/roblox-gui-design/SKILL.md) | Author native controls in StarterGui. Bind the PlayerGui clone once, synchronize it from accepted state and retire old input subscriptions. |
| 6 | [Performance](../skills/roblox-performance-optimizer/SKILL.md) and [playtesting](../skills/mcp-playtest-debugger/SKILL.md) | Replay the baseline sequence. Test multiple limbs, cover, malformed actions, premature cancellation, respawn, busy effects and cleanup. Preserve separate server and client outcomes. |

## Rewards and inventory

1. Resolve the source of truth. The server handler accepts a narrow item or reward identifier. Validate ownership, unlocks, currency, cooldown, capacity and entitlement from private state. Define success, rejection and pending responses. One writer commits each accepted transaction.
2. For durable progression, assign the [profile owner](../skills/roblox-datastore-profiles/SKILL.md) responsibility for lease checks, revisions and receipts. Reconcile an uncertain write against durable state before granting again. Prove this with injected failures. Session-only work can omit storage.
3. The screen owner controls layout, scrolling, safe areas, localization, keyboard and gamepad focus. The component owner controls press and release, motion, visual state and feedback. Keep one activation binding per action and one tween writer per property. A preview has no economic side effects.
4. Derive displayed state from an appropriate per-player view. Drop stale replies. On a failed request, show a recoverable error without changing the authoritative balance. Clear old state on account or session change.
5. Exercise duplicate input, rejoin after a lost reply, competing claims, a second isolated player, a missed release, the final scroll row and cleanup. Separate mocks from real sessions.

## Local client enumeration

With a trusted Codex CLI on PATH, run `python scripts/check_discovery.py` from the full checkout. The [optional check](../scripts/check_discovery.py) creates a temporary project and home, installs one skill and then the collection, starts a fresh local stdio app server for each and sends initialize and skills/list. It checks project scope, exact paths, enabled status, duplicate names and parser errors. It never starts a turn. This build may skip helper aliases in a temporary home. They are unnecessary for enumeration.

On Windows, codex-cli 0.180.0-alpha.5.1 reported **1/1** and **12/12**. Recheck the local app-server schema on other versions. Older clients may omit the experimental method.

## Recommendation versus observed activation

The [routing tests](../tests/test_route.py) check local rules and paths. For actual automatic discovery use a fresh unprompted client with a trace of loaded skill content, a matched no-skill baseline and a negative example. See [benchmark arms A–D](benchmarks.md#stage-a-comparison). Include the client version, available skill names and selection events. The [Codex skills guide](https://learn.chatgpt.com/docs/build-skills) describes explicit and implicit invocation. Picking a skill by name tests explicit use only.
