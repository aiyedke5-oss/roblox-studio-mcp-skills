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
