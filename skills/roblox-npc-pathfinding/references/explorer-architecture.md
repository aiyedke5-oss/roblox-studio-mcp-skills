# Explorer placement and audit

Use this reference when introducing, moving or debugging a hierarchy. Inspect the existing service tree, object classes, scripts, tags, package boundaries and source sync (including Rojo) first. Change the authoritative source. Create only used paths.

## Choose an owner before creating an instance

Record **what it represents / who can see and write it / Edit source / clone trigger / runtime owner and cleanup / private data**. A shared value is inspectable. Keep credentials out of source, attributes, logs and client payloads. Use `game:GetService("...")` to access services in application code.

| Need | Authored owner → runtime lifetime |
| --- | --- |
| Live space | Workspace.Map → group Architecture, Decorations, TerrainDetails and SpawnPoints when useful. Keep actual Terrain under Workspace. Separate active rigs, vehicles, interactables, constraints, attachments and world effects. A door's own Script can live on it. Keep global services elsewhere. |
| World UI | Passive SurfaceGui on a BasePart or BillboardGui on a part/Attachment. For interaction use a StarterGui template → PlayerGui and resolve Adornee locally. Check SurfaceGui face, Active, CanQuery, streaming and range. Unbind on loss. Recheck permissions server-side. |
| Editable screen | StarterGui → PlayerGui at spawn. Author native named screens in Edit. Update live values in the player's copy. A persistent ScreenGui needs ResetOnSpawn=false **and direct parent StarterGui**. A nested copy still resets. Reacquire reset views and disconnect old handlers. Dynamic rows/toasts may clone templates. |
| Public dependencies | ReplicatedStorage.Remotes, Shared, Assets.VFX or UI for common endpoints, safe types, templates, theme and icon registry. Use the same replicated RemoteEvent/Function instance on both sides. Avoid sending private state or unused heavy models. A client-created remote is not a server endpoint. |
| Server systems | ServerScriptService → one server bootstrap plus service and security ModuleScripts for profiles, inventory, economy, combat, NPC, quest, matchmaking and permissions. ServerStorage → inactive maps, tools, reward models and NPC templates. Require private modules explicitly. Activate stored assets by a vetted server clone. |
| Session and character | StarterPlayer.StarterPlayerScripts LocalScripts → PlayerScripts once per join for camera, UI, input and VFX controllers. StarterCharacterScripts → character every spawn. Dispose old character listeners. A LocalScript can run inside its owning player's character. |
| Earliest load | ReplicatedFirst → minimal client loader and immediate dependencies. Install a working fallback screen **before** removing the default. Stop waiting at a deadline, offer retry or ordinary play and dispose the loader even on failure. |
| Player state | Players → runtime Player, PlayerGui, PlayerScripts and Backpack. Use server-created lowercase `leaderstats` Folder under Player for public scores. Keep private profiles off replicated objects. StarterPack supplies all players' spawn Tools. Player.StarterGear supplies individual respawns. Grant restricted Tools on the server from ServerStorage and reconcile duplicates in Backpack and character. |
| Presentation | Lighting → global light, Sky, Atmosphere and post effects. Preserve existing settings. MaterialService → MaterialVariant for 3D surfaces. For 2D use ImageLabel. SoundService → global audio and SoundGroups. Use locally played UI feedback and position 3D sounds on BaseParts or Attachments. |
| Teams and communication | Teams → Team. Check unique TeamColor against non-neutral SpawnLocations and assignment before respawn. Use TextChatService channels and platform filtering. Never relay raw player chat through a custom remote. |

**Execution is independent of naming.** Legacy Scripts normally start in Workspace or ServerScriptService. A Server-context Script can run in ReplicatedStorage, which still exposes the container. Use private server containers instead. ServerStorage does not auto-start scripts. LocalScripts do not start in ReplicatedStorage. Choose a single Script with RunContext.Client in ReplicatedStorage or ReplicatedFirst **or** a copied LocalScript as appropriate. A Client Script in a starter hierarchy can run both before and after cloning. Trace actual activations. A ModuleScript needs a caller and does not share runtime tables across the network.

Use API services for their operations. DataStoreService handles persistence on Server, PathfindingService computes paths, PhysicsService manages collision groups, CollectionService tags instances, RunService identifies context and frame lifecycle. Use TweenService for interpolation, UserInputService for modality, GuiService for focus and accessibility, ContentProvider for fetching and LocalizationService for translations. Respect existing ContextActionService bindings and prefer Input Actions for new cross-platform actions. None of these is a default home for a feature folder.

## Read-only inspection

Use [ExplorerAudit](../scripts/ExplorerAudit.luau) for a placement review or unexplained startup issue. In Studio MCP read its source and **wrap it in memory** in one scoped `execute_luau` call. Prefix with `local audit = (function()` and a newline, append a newline and `end)()`, then add the invocation below. Do not write a ModuleScript into the user's place to perform an audit. Select one DataModel explicitly. Start with existing roots, use smaller subtrees on large places and keep results private.

```luau
local starter = assert(game:FindFirstChildOfClass("StarterGui"))
local shared = assert(game:FindFirstChildOfClass("ReplicatedStorage"))
return audit({starter, shared}, {limit = 1500, maxIssues = 30})
```

The invocation above expects the wrapper. For a controlled fixture, a required ModuleScript also returns the function. Supply optional evidence maps keyed by **existing Instance references**, never by an ambiguous name.

- `expected = {{parent = ui, name = "Controller", className = "ModuleScript"}}` checks a direct dependency. Declare actual template/controller contracts only. `icons = {[label] = true}` marks required static art. Verify loading separately.
- `entry = {[a] = "client:join", [b] = "client:join"}` groups enabled entry points expected to be unique on the **same side and lifetime**. `persistent` flags runtime targets intended as authored changes. `private` marks known sensitive instances. Both use instance-to-true maps.
- `templates` marks known dormant subtrees, `characters` identifies actual player character roots to avoid misclassifying LocalScripts. Both map instances to true. Never suppress a live system to silence a finding.
- Each finding includes the actual path, severity, reason, proposed owner and plan. `high` requires stopping the affected operation. `warning` needs verification before a change. `review` is a hypothesis. Names and attribute keys are clues. No source scanning, reliable secret detection, dynamic dependency inference or proof of execution. Inspect equivalent routes, Enabled and Output separately. `partial` means incomplete coverage. The traversal bounds visited instances and findings, not the cost of retrieving an individual node's children. Omit huge roots and narrow by district first.

For ambiguous duplicate names inspect siblings by reference and class. Never automate moves from a path string. Trace `require`, `script.Parent`, string paths, WaitForChild, tags, ObjectValues, Adornee, constraints, controller startup and remote listeners. Record old parent, properties and a recoverable copy. Stage an authorized migration on a copy with one live owner. Rewire, check Edit, Play, respawn and Stop, then rerun the audit. On conflict stop and restore only verified changes.

## Sources checked 2026-12-25

[Data model](https://create.roblox.com/docs/projects/data-model) · [Replication](https://create.roblox.com/docs/projects/client-server) · [Locations](https://create.roblox.com/docs/scripting/locations) · [RunContext](https://create.roblox.com/docs/reference/engine/enums/RunContext) · [Services](https://create.roblox.com/docs/scripting/services) · [Screens](https://create.roblox.com/docs/ui/on-screen-containers) · [World UI](https://create.roblox.com/docs/ui/in-experience-containers) · [Loading](https://create.roblox.com/docs/players/loading-screens) · [Leaderboard](https://create.roblox.com/docs/players/leaderboards) · [StarterGear](https://create.roblox.com/docs/reference/engine/classes/StarterGear) · [Team](https://create.roblox.com/docs/reference/engine/classes/Team) · [MaterialService](https://create.roblox.com/docs/reference/engine/classes/MaterialService) · [Sound](https://create.roblox.com/docs/sound/objects) · [Text chat](https://create.roblox.com/docs/chat/in-experience-text-chat) · [Studio MCP](https://create.roblox.com/docs/studio/mcp).
