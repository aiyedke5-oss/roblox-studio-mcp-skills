---
name: roblox-npc-pathfinding
description: Build and debug Roblox NPC navigation, patrol and chase behavior, blocked routes, moving targets and pathfinding load across crowds.
---

# Roblox NPC pathfinding

Clone rigs from ServerStorage into a named active group in Workspace. Keep AI and route scheduling in ServerScriptService. Parent passive health BillboardGui displays to a head or Attachment. Put interactive ones under PlayerGui with Adornee. Disconnect listeners, discard the old route and remove per-player displays on despawn or stream-out. Before creating or moving instances, check audience, authority, clone lifetime and Edit ownership. For uncertain placement or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

1. Measure the rig's swept clearance, jump/climb support and speed. Check the Studio navigation mesh for the intended route. Compare agent dimensions with doors, slopes and ceilings before adjusting path logic.
2. Choose a state and movement owner from [navigation decisions](references/navigation.md). Use the server for authoritative NPCs and goals. Clients may lack streamed destinations. Keep target selection separate from locomotion.
3. Adapt [Route](assets/templates/Route.luau) for path calculation and invalidation. Serialize per NPC, spread starts across a bounded queue and ignore obsolete results. No per-frame crowd recomputation.
4. Follow waypoints with progress deadlines. Pass the exact waypoint list to `advance(index, points)` to reject stale callbacks. Replan on a relevant forward block, meaningful target displacement or measured lack of progress. Limit retries, then return to a reachable anchor. Cancel connections and invalidate pending tasks on death, removal or target replacement.
5. Test dynamic blockage, impossible routes, target loss and many agents. Track arrival, replans per NPC, worst queue delay and cleanup. Report path computations separately from actual movement. For limits consult [sources](references/sources.md).

For a verified, unobstructed horizontal arena use [Leash](assets/templates/Leash.luau) to advance a patrol or chase within a fixed radius. The [arena example](references/navigation.md#flat-arena-controller) covers target loss and casting.

Match the test place with `list_roblox_studios` and verify `get_studio_state` before measuring movement on Server. Without Studio, mark actual navigation NOT RUN.

**Example** — A guard gets stuck at a closing gate. Compare the blocked waypoint index with current progress, stop the old command and queue a single replacement. If the exit stays sealed, investigate the last safe position and return.
