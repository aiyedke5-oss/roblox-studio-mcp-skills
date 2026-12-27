---
name: roblox-combat-hitbox
description: Implement or diagnose server-resolved Roblox melee hitboxes, combos, projectiles, dash impacts, area attacks, block and parry timing.
---

# Roblox combat hitboxes

Keep damage, clocks and eligibility in ServerScriptService. Put reviewed animation and VFX templates in ReplicatedStorage, client playback in a single client controller and cooldown art in StarterGui. Drive the PlayerGui copy from accepted state. Prefer queries over replicated physical hitboxes. Confine debug geometry to disposable tests and clean it up. Before creating or moving instances, check audience, authority, clone lifetime and Edit ownership. For uncertain placement or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

1. Specify attack shape, local origin, active window, range, cover rule and per-target hit policy. Trace client input → server admission → simulation → damage → presentation. Keep prediction cosmetic unless the project explicitly uses Roblox prediction and resimulation.
2. Reject untrusted origins, hit lists, damage, timing and state. Verify the equipped weapon, living attacker, accepted pose, cooldown and action sequence on the server. Apply admission limits before spatial work.
3. Choose a query and reconciliation policy from [contact decisions](references/contact.md). For a box attack use [Melee](assets/templates/Melee.luau) in ServerScriptService. Supply trusted server combatants and a fresh hit set per accepted attack. For action timing, combos, interrupts and defense, install [Encounter](assets/templates/Encounter.luau) separately and follow the [server loop](references/contact.md#timed-encounter). It takes verified contacts from the caller.
4. Recheck reach, visibility, team, life, defenses and active window at resolution. For a traveling wave, [Pulse](assets/templates/Pulse.luau) checks whether the front crossed a target during the current step. Advance progress even with no target. Cancel stale attacks on stun, weapon loss, death or respawn. Apply damage once per permitted target and replicate the outcome. Keep VFX responsive locally.
5. Test multi-limb contact, exact range, world cover, a shield parented to the target rig, allied and dead targets, simultaneous defenses, replay and delayed inputs. Compare server health deltas with visual feedback. Report simulation vs network evidence. Read [sources](references/sources.md) for query limits.

For MCP tests identify the isolated place with `list_roblox_studios` and check `get_studio_state` before sampling Server and Client. Without a live server, exercise the pure timeline offline and label spatial, replication and input tests NOT RUN.

**Example** — A sword damages one rig four times. Deduplicate the resolved combatant across samples for the entire swing. Keep independent hit records for subsequent accepted combo steps.
