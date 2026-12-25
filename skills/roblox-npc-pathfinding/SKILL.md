---
name: roblox-npc-pathfinding
description: Build and debug Roblox NPC navigation, patrol and chase behavior, blocked routes, moving targets and pathfinding load across crowds.
---

# Roblox NPC pathfinding

1. Measure the rig's swept clearance, jump/climb support and speed. Check the Studio navigation mesh for the intended route. Compare agent dimensions with doors, slopes and ceilings before adjusting path logic.
2. Choose a state and movement owner from [navigation decisions](references/navigation.md). Use the server for authoritative NPCs and goals. Clients may lack streamed destinations. Keep target selection separate from locomotion.
3. Adapt [Route](assets/templates/Route.luau) for path calculation and invalidation. Serialize per NPC, spread starts across a bounded queue and ignore obsolete results. No per-frame crowd recomputation.
4. Follow waypoints with progress deadlines. Replan on a relevant forward block, meaningful target displacement or measured lack of progress. Limit retries, then return to a reachable anchor. Cancel connections and invalidate pending tasks on death, removal or target replacement.
5. Test dynamic blockage, impossible routes, target loss and many agents. Track arrival, replans per NPC, worst queue delay and cleanup. Report path computations separately from actual movement. For limits consult [sources](references/sources.md).

Match the test place with `list_roblox_studios` and verify `get_studio_state` before measuring movement on Server. Without Studio, mark actual navigation NOT RUN.

**Example** — A guard gets stuck at a closing gate. Compare the blocked waypoint index with current progress, stop the old command and queue a single replacement. If the exit stays sealed, investigate the last safe position and return.
