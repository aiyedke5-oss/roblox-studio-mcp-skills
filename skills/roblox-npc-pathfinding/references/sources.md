# Navigation sources

Checked 2026-12-25 against Roblox Creator Hub. These are API and documentation checks. Verify the current runtime before relying on a feature.

- [Pathfinding](https://create.roblox.com/docs/characters/pathfinding), [PathfindingService](https://create.roblox.com/docs/reference/engine/classes/PathfindingService), [Path](https://create.roblox.com/docs/reference/engine/classes/Path), [PathfindingLink](https://create.roblox.com/docs/reference/engine/classes/PathfindingLink), [Humanoid](https://create.roblox.com/docs/reference/engine/classes/Humanoid). CreatePath, ComputeAsync, GetWaypoints, Blocked, link labels, MoveTo and MoveToFinished. Segment routes before the 3,000-stud distance cap. A path can exhaust the 20,000-node budget earlier.
- [Streaming](https://create.roblox.com/docs/workspace/streaming), [Network ownership](https://create.roblox.com/docs/scripting/security/network-ownership). Stream-in/out and network ownership. Client visibility is incomplete. Check movement and contacts on the server.

Rechecked 2026-12-27. [Path.Blocked](https://create.roblox.com/docs/reference/engine/classes/Path#Blocked) reports a one-based waypoint and can fire behind the agent. [Pathfinding](https://create.roblox.com/docs/characters/pathfinding) demonstrates continuous movement and waypoint crossing. [MoveToFinished](https://create.roblox.com/docs/reference/engine/classes/Humanoid#MoveToFinished) describes the eight-second timeout. Passing the waypoint array back to Route is a local guard against callbacks from earlier plans.
