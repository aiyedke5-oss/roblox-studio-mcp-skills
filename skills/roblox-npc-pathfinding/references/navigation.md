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
2. Put Route in ServerScriptService as a ModuleScript. Use one controller per NPC. Its `plan` yields, returns status and waypoints, and calls the supplied invalidation callback on a forward block. The callback must enqueue recovery, never compute recursively. Use `advance` for the next index, `cancel` when changing goals, and `destroy` on teardown. A busy result means wait for the outstanding computation. Do not retry an invalid request until inputs change.
3. Validate PathStatus.Success and nonempty waypoints. Start from the first unreached point. Handle Jump before the step and dispatch custom labels explicitly. For standard humanoids use Humanoid:MoveTo with MoveToFinished plus independent distance progress and timeout checks. Verify the index and goal generation again on completion. Disconnect listeners and stop motion on cancellation. A failed movement or lack of decreasing distance triggers one queued replan. Never use an unbounded event wait.
4. Maintain a fair queue with at most one pending goal per NPC. Limit starts per update and concurrent computations separately. Stagger sensing and chasing and prioritize active nearby agents without starving distant ones. Coalesce blocked notifications. Example policy for profiling is two retries with increasing delays, then Return. Split distant goals at reachable landmarks. Tune with measurements.

## Test an isolated navigation scene

- Add a wall ahead with one side passage. Assert no traversal through the wall, a new route and arrival. A block behind the current index must not restart movement.
- Seal a goal. Assert non-success or bounded fallback with no tight retry loop.
- Remove or switch a target during computation. No stale action, connection or movement command should survive teardown.
- Increase agents in repeatable waves and compare completed plans, active work, queue latency, server heartbeat and movement success. A queue-only simulation cannot establish physical crowd behavior.
