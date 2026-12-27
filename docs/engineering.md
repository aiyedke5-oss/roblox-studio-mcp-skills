# Follow one encounter from intent to frame

The [design study](reference-study.md) records the visual research. The links below separate engine guidance from choices made for [Tidebound](../demo/tidebound/README.md). Numbers are local parameters you can change and test. For the build and observations see the [engineering report](v0.4.0.md).

## Decide who owns a change

| Question | Owner | Evidence to collect |
| --- | --- | --- |
| Where may the player stand? | Server, World and Coast | Collision roles, crossings, headroom and arrival |
| May this character attack? | Server, Game and Encounter | Life, serial, equipped blade, monotonic window and contact |
| Which rewards are due? | Server, Expedition and Profile | Ledger before and after a replay plus the other player's state |
| How should it look? | One local Controls entry point | Screen bounds, pose time, animation cancellation and local resource counts |
| What happened after a disconnect? | Reviewer with a fresh Studio snapshot | Target identity, changed fields, independent readback and backup |

Use [routing](routing.md) to scope the task. Do not put two control scripts on a shared button. Start with one observed failure and add the smallest second skill that can check it.

## Establish a traversable silhouette

[Roblox's modular environment guide](https://create.roblox.com/docs/tutorials/use-case-tutorials/modeling/assemble-modular-environments) informed the decision to solve navigation before dressing. [World](../demo/tidebound/World.luau) builds the same main axes for both art passes. The gold beacon rings identify destinations against cool foliage. Warm stone draws the eye to the open arena. A repeated bridge section follows a sampled parabola. Evaluate its crossing at 1.25-stud spacing, then walk it. The [audit](../skills/safe-mcp-world-building/scripts/WorldAudit.luau) checks the entire character-width corridor between sampled locations. Broad-phase box overlaps can flag an empty corner of a rotated part. Examine the returned object in context.

The baseline scan caught the tester's own collidable character. Move that character off the route before evaluating static geometry. Keep the failure if a wall or NPC can actually trap a player. For [streaming](https://create.roblox.com/docs/workspace/streaming), track foliage additions and removals and reacquire the proxy. Restore local transparency on teardown. A fixed seed cannot guarantee which instances are currently replicated.

## Verify the hit before presenting a reward

The [client-server boundary guide](https://create.roblox.com/docs/scripting/security/client-server-boundary) motivates the separation in [Game](../demo/tidebound/Game.server.luau). After an inexpensive request budget, the server checks life, shape, order, distance and owned equipment. A player can request a move. Only a server-derived contact can damage the Regent. Only the server can issue Beacon and Win to [Expedition](../skills/roblox-datastore-profiles/assets/templates/Expedition.luau). The replay test includes a direct claim for a win.

A wave has a launch point **p**, unit forward **d** and target offset **v** from **p**. Its longitudinal coordinate is **v · d**. The lateral distance is the length of **v − (v · d)d**. At consecutive server samples compare the longitudinal coordinate against the two traveled distances and the configured contact padding. [Pulse](../skills/roblox-combat-hitbox/assets/templates/Pulse.luau) rejects late targets behind the wave. Also test [line of sight](https://create.roblox.com/docs/workspace/raycasting) and deduplicate targets per ticket. The [boundary suite](../tests/pulse.luau) covers advancing and stationary samples. This does not reconstruct a moving target's path between ticks.

[Encounter](../skills/roblox-combat-hitbox/assets/templates/Encounter.luau) uses one server clock for ticket windows. A 0.95-second Nova windup precedes a 0.26-second active period. The first 0.23 seconds of a well-timed guard can parry. The [timing suite](../tests/encounter.luau) includes the boundary. [Leash](../skills/roblox-npc-pathfinding/assets/templates/Leash.luau) uses a clear horizontal disk, pauses translation during casts and restores separation when crowded. For obstructed worlds use [pathfinding](https://create.roblox.com/docs/characters/pathfinding) with recovery and cancellation instead.

The session adapter exercises rejection and reconciliation in a disposable context. A persistent game must handle [DataStore failures and concurrent updates](https://create.roblox.com/docs/scripting/data/data-stores), use distinct owners and renew leases before expiry. Keep side effects outside transforms. Read [lifecycle](../skills/roblox-datastore-profiles/references/lifecycle.md) and test a lost write response before switching adapters.

## Keep the telegraph readable

The recording exposed a failure when the ray moved behind the courier. The local [arena camera](../demo/tidebound/Presentation.luau) holds the entry heading and limits horizontal focus lead to six studs. It uses a larger portrait distance and updates Focus each frame in Scriptable mode as described in the [camera guide](https://create.roblox.com/docs/workspace/camera). Check a crossover, an arena exit and a knockout. Test sight lines at walls separately.

[ActionPose](../skills/roblox-character-animation/assets/templates/ActionPose.luau) removes the previous owned delta before animation and blends onto the fresh base before simulation. It matches both Motor6D and AnimationConstraint slots. Cancellation restores owned transforms and trail state. The clock for replicated presentation is shared server time. Damage remains independent of [animation events](https://create.roblox.com/docs/animation/events). For an authored asset pipeline compare the [weighted Blender wing](../skills/roblox-character-animation/references/transfer.md) with the live ray's simpler jointed spars. The exported FBX is a separate experiment.

[Wake](../skills/roblox-vfx/references/wake.md) renders time-sampled arcs and radial strokes. If a cue arrives late, sample the elapsed age and discard it on expiry. Distance, a shared budget and exact release limit retained objects. Even when effects are refused, the encounter label can show the windup. Keep movement cues available to reduced-motion users. Verify the [sword trail](https://create.roblox.com/docs/effects/trails) switches off after an interrupted slash.

## Fit input and measure cost

The [Input Action System](https://create.roblox.com/docs/input/input-action-system) maps keyboard and gamepad actions in [Controls](../demo/tidebound/Controls.client.luau). Native buttons feed the same intent handler. [Interface](../demo/tidebound/Interface.luau) measures the [screen container](https://create.roblox.com/docs/ui/on-screen-containers) instead of assuming the viewport equals usable area. Short landscape moves the forge controls to the side. Portrait stacks them under the cards. Test a change in preferred input without resizing, rapid toggles and unavailable art. For larger inventories use [WindowGrid](../skills/roblox-ui-auto-layout/references/layout.md) and rebind by stable item key before accepting a selection.

[Studio measurements](qa.md) separate warm idle, launch and combat. [FrameStats](../skills/roblox-performance-optimizer/assets/templates/FrameStats.luau) reports nearest-rank percentiles over a bounded window. A low p95 can coexist with a long startup stall. Use the [performance design guide](https://create.roblox.com/docs/performance-optimization/design) to investigate load and replication costs. Repeat representative inputs on target hardware before making a shipping claim.
