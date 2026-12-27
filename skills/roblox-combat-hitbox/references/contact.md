# Contact decisions

## Query the swept volume you intend

| Attack | Candidate query | Follow-up |
| --- | --- | --- |
| Melee or M1 | Oriented GetPartBoundsInBox in front of the accepted pose | Resolve a registered hurtbox to one combatant. Test precise reach and cover. Sample across fast arcs |
| Area damage | GetPartBoundsInRadius | Check actual distance to the chosen damage point and explicit cover/falloff rules |
| Thin projectile | Raycast from previous to proposed position, direction equals displacement | Stop at first blocker. Bound lifetime, distance and work per step |
| Thick projectile or dash | Spherecast or Blockcast along displacement, Shapecast for a supported part | Check initial overlaps separately. Split long travel and rotations. Stop at walls before resolving impact |
| Precise persistent zone | GetPartsInPart with probe in the same WorldRoot | Use actual collision geometry and a deliberate tick interval per target |

Box and radius results use bounds. Even detailed collision may differ from the visible mesh. Configure OverlapParams and RaycastParams with tested collision groups and exclusions. Include cover and Terrain in visibility checks. Queryable triggers, cosmetics and accessories can give false blockers. A truncated MaxParts result can omit targets. Bound the query volume and candidate population, then order by a stable server ID for deterministic target caps.

## Resolve one server action

- Use a server ID and an absolute timeline for windup, active, recovery and cooldown. Advance M1 only on a legal transition within the combo window. A missed strike consumes its cooldown. Define whether invulnerability consumes contact. Resolve i-frame, parry window and facing, sustained block, damage and bounded knockback in explicit priority order. Recheck before committing. Guard against duplicate effects on resimulation.
- A client can start an animation immediately. Use Animator and AnimationTrack:GetMarkerReachedSignal for local cues. A marker, client position or Touched event cannot authorize damage. Disconnect signals on cancel. Compute knockback from validated direction and assembly mass, cap speed and check walls. Client network ownership weakens position evidence.
- Begin with current server poses. If replay is required, retain a short server history with a measured upper bound on sample age. Map requests into that clock, reject stale, future and reordered inputs, and clamp tolerance by attack speed and design budget. Never rewind the live world. Evaluate historical cover consistently or reject uncertain hits. Test high jitter and a moving door.
- Draw temporary nonqueryable, nontouching and noncolliding boxes only under a Studio guard and an opt-in debug flag. Clear on completion. Never expose a production debug remote.

## Example integration

Melee returns a sampler. Call it only inside an admitted attack on the server. Supply the validated origin CFrame, the attacker's Model, and a map from registered direct-child hurtbox parts to Humanoids. Pass the same seen table to every sample of this swing. The synchronous eligibility callback must verify authoritative life, team, phase, block, parry, immunity and position evidence. Process returned targets immediately, without yielding. Do not run the sampler once per frame for idle actors.

The sampler requires a hurtbox center inside both the box and the radial reach `size.Z`. The ray to that point must hit the sampled part first. Each registered limb gets its own test until a contact succeeds. A grazed limb may miss. A queryable shield attached to the target rig blocks the covered limb. If an accessory should be transparent to this attack, adjust the query groups or exclude the specific cosmetic consistently. Avoid excluding the entire defending rig.

Reproduce shield errors by registering one chest, placing a queryable shield under the **same** Model between origin and chest, and making the eligibility callback return true. The first sample must produce zero contacts and leave the hit set empty. Remove the shield and sample twice in the same active window. Expect one contact followed by zero. Repeat with a new hit set, a separate wall and a dead target. Record damage separately from the returned contact list.

## Timed encounter

Copy [Encounter](../assets/templates/Encounter.luau) into a private server folder as a ModuleScript named `Encounter`. It has no service or package dependencies. Drive one Fighter per living combatant from one scheduler. This small test runs in a sibling server Script. In the standalone Luau CLI, put the two files beside each other and use `require("./Encounter")` instead.

```luau
local E = require(script.Parent.Encounter)
local attacker, defender = E.new(3), E.new(9)
local ticket = assert(E.start(attacker, 3, 1, "Slash", 10))
local sample = { id = "target-life-9", distance = 14, visible = true, allied = false, shield = false }
local damage, reason = E.resolve(attacker, ticket, defender, sample, ticket.opens)
assert(damage == 18 and reason == "hit")
local again, duplicate = E.resolve(attacker, ticket, defender, sample, ticket.opens)
assert(again == 0 and duplicate == "duplicate")
assert(E.phase(attacker, ticket.closes) == "recovery")
assert(E.phase(attacker, ticket.ends) == "idle")
```

The contact above is synthetic. In play, validate the caller, rate, life, ability access, equipment and move-specific cost before starting. Use a server-owned serial or validate a bounded integer sequence for this life. `start` accepts increasing positive serials up to 2147483647. An otherwise valid request rejected as `busy` still consumes its serial. Keep boss-only moves out of the player allowlist. Use one nondecreasing server time source in seconds for both fighters. Retain the actual ticket reference for resolution.

| Move | Default behavior | Caller responsibility |
| --- | --- | --- |
| Slash | Third accepted cut in a chain adds 12 damage. Each next cut must start before the 1.1 second chain deadline. | Validate weapon state and sample a forward swing. An admitted miss can still advance the chain. |
| Wave | Damage is eligible during the active interval up to 52 studs. | Capture launch pose and direction. Sweep the front from previous to current progress, clamp to reach, reject behind-front and off-axis targets and stop at cover. A radius test alone hits targets outside the wave. |
| Dash | Active defenders dodge eligible contacts. The same move can deliver damage. | Validate movement and clearance separately. Check initial overlap and the full displacement. |
| Guard | The first 0.23 seconds parry and stun the attacker for 1.25 seconds. The rest of the active interval blocks. | The template treats defense as all-around. Add a validated facing rule if the design requires it. |
| Nova | An area opportunity opens after a 0.95 second wind-up. | Sample every eligible combatant separately, including cover and vertical separation. |

For Wave, [Pulse](../assets/templates/Pulse.luau) is an optional pure helper. Project the offset from the accepted origin onto the fixed unit direction to get `along`. The magnitude of the remaining vector is `perpendicular`. Call `Pulse.crosses(previous, current, along, perpendicular)` with distances in studs. The swept interval uses a 2-stud longitudinal tolerance and a 4.5-stud radial gate. Use the same pair of progress values for every target in a step. Always advance progress, even on a miss or with no target. The caller still checks reach, line of sight and the active interval.

Read the authoritative durations from `E.moves` and follow this sequence on each simulation tick.

1. Sample one time for all interacting fighters. Check `E.phase(fighter, t)`. Active means `ticket.opens <= t and t < ticket.closes`. A retained `current` field alone does not establish activity. Recovery and the per-move cooldown can end at different times. Avoid retroactive hits if a long frame misses an entire active window.
2. Derive contacts from the registered server geometry. Identify each defender by one stable, nonempty ID for that life. If using [Melee](../assets/templates/Melee.luau) for candidates, its keys are Humanoids. Use a separate scratch set per sample when Encounter owns the whole-ticket decision. Passing the ticket's string-keyed set to Melee would mix key types and policies.
3. Resolve synchronously, stopping if the attacker is interrupted. Unseen eligible IDs consume contact even when dodged, blocked or parried. A failed visibility or reach check leaves the ID available. Apply damage in one server writer only on `hit`. Replicate accepted action IDs and outcomes to presentation. The module never moves a character or writes health.
4. Cancel on `death`, `unequip` or `stun` with trusted timing. Cancellation clears the current ticket and combo while preserving cooldowns. Only rearm after server equipment verification. On respawn create a new Fighter with a new life and retire the old callbacks. Test a delayed ticket, a repeated serial, a stale life and one target with several limbs.

The pure checks cover state transitions and caller-provided contacts. A Studio check still needs real overlap, cover, pose and life transitions, independent client views and evidence that legitimate hits apply once. Record the game-specific policy for simultaneous contacts and delayed frames.
