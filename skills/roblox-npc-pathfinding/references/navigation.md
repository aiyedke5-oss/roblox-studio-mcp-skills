# Navigation decisions

## State and goal ownership

| State | Goal and transition |
| --- | --- |
| Idle | Hold a safe anchor. On a scheduled perception tick, patrol or investigate |
| Patrol | Advance to reachable route markers. Investigate a verified stimulus |
| Investigate | Visit the last known point for a bounded time. Acquire a visible target or return |
| Chase | Follow an eligible living target. Refresh beyond a displacement threshold and minimum interval. On loss, investigate |
| Attack | Stop the follower, recheck line of sight, range and cooldown. Resume chase if separated |
| Return | Navigate to a known reachable home. If blocked, stop safely and back off before retrying |

Invalidate the old goal generation before changing target or state. Never continue using a destroyed root. A delayed ComputeAsync completion must still match the generation, target and living NPC. A streamed-out character on the client does not establish death. Avoid teleporting through barriers as a recovery strategy.

## Plan and follow

1. In Studio enable Navigation mesh and Pathfinding modifiers in visualization options. Use PathfindingService:CreatePath with integer AgentRadius and AgentHeight covering the moving rig, supported AgentCanJump and AgentCanClimb, and measured waypoint spacing. Assign material or PathfindingModifier label costs for hazards. PassThrough does not open a door. A PathfindingLink needs a dedicated traversal handler and failure timeout.
2. Put Route in ServerScriptService as a ModuleScript. Use one controller per NPC. Its `plan` yields, returns status and waypoints, and calls the supplied invalidation callback on a forward block. The callback must enqueue recovery, never compute recursively. Use `cancel` when changing goals and `destroy` on teardown. A busy result means wait for the outstanding computation. Do not retry an invalid request until inputs change.
3. Validate PathStatus.Success and nonempty waypoints. Start from the first unreached point. Before issuing movement call `driver.advance(i, points)` with the exact array from this plan. Stop the callback if it returns false. The single-argument form cannot identify a callback from a replaced plan. Handle Jump before the step and dispatch custom labels explicitly.
4. For continuous steering use `Humanoid:Move()` with a measured waypoint crossing plane and a lateral tolerance. For a point follower using `MoveTo`, monitor `MoveToFinished` and actual distance. Its eight-second timeout can occur before slow agents arrive. Set an independent progress deadline. Verify the index, goal generation and living rig on completion. Disconnect listeners and stop motion on cancellation. A failed movement or lack of decreasing distance triggers one queued replan.
5. Maintain a fair queue with at most one pending goal per NPC. Limit starts per update and concurrent computations separately. Stagger sensing and chasing and prioritize active nearby agents without starving distant ones. Coalesce blocked notifications. Example policy for profiling is two retries with increasing delays, then Return. Split distant goals at reachable landmarks. Tune with measurements.

## Flat arena controller

Use one [Leash](../assets/templates/Leash.luau) per NPC. Check the whole arena for clear space, including the rig's footprint at the radius limit. This controller returns a position on the home plane. The caller owns the model, movement and cleanup.

For wide actors set optional `spacing` between zero and the smaller of `stop` and `radius`. If a target crowds the actor, it backs away at the same bounded speed, using an inward goal when backing out would cross the leash. This cannot prevent a fast player crossing a frozen actor. The default zero preserves ordinary stop behavior.

```luau
local leash = require(script.Parent.Leash)
local home = Vector3.new(0, 5, 0)
local agent = leash.new(home, { Vector3.new(-8, 5, 0), Vector3.new(8, 5, 0) },
    { radius = 24, aggro = 18, speed = 7, stop = 4 })
local position, state, index = agent:step(0.05, { Vector3.new(10, 5, 0) }, false)
assert(state == "Chase" and index == 1 and position.X > 0)
```

Pass elapsed seconds, a dense array of up to 256 eligible world positions and a boolean to freeze motion during a cast. Filter on the server for living actors, floor, sight and team. Vertical separation is ignored. Acquisition uses distance from the NPC and the leash radius uses distance from home. Ties favor the first entry. Map the resulting index back to the same array before any yield. Revalidate the actor at impact.

The NPC advances up to one quarter second per update and stops at the requested gap. An absent target after a chase triggers Return. A new eligible target can interrupt it. Otherwise the NPC reaches home and resumes Patrol at its previous waypoint. Empty patrols allow Idle. Frozen never advances the patrol. Apply any cosmetic hover separately. If obstructions, hazards or moving platforms enter the route, switch to a checked follower. Test target loss, ties, huge time steps and casting near the edge.

## Test an isolated navigation scene

- Add a wall ahead with one side passage. Assert no traversal through the wall, a new route and arrival. A block behind the current index must not restart movement.
- Seal a goal. Assert non-success or bounded fallback with no tight retry loop.
- Remove or switch a target during computation. No stale action, connection or movement command should survive teardown.
- Plan A→B and then B→A. Deliver an old callback with the first array, then a fractional index and an index past the final waypoint of the new route. All must be rejected. Validate that advancing the live route still works, then cancel it and expect a rejection.
- Increase agents in repeatable waves and compare completed plans, active work, queue latency, server heartbeat and movement success. A queue-only simulation cannot establish physical crowd behavior.
