---
name: safe-mcp-world-building
description: Plan, apply, verify, or roll back scoped Roblox Studio map edits through MCP when building with Parts, changing Terrain, or cleaning up Workspace objects.
---

# Safe MCP world building

## Establish the edit boundary

1. Call `list_roblox_studios`. Match the requested place by file or place ID and pass its `studio_id` to subsequent calls. Resolve ambiguity before writing. If disconnected, provide a plan only. Follow the connected server's skill and best-practice instructions when available.
2. Check `get_studio_state`. Use `datamodel_type: "Edit"` for the authored map. During Play, leave the session alone unless the user requested otherwise. Changes in Edit can survive Stop without reaching the current simulation.
3. Explore `Workspace` with `search_game_tree`. Narrow the path if depth or result limits hide children. Use `inspect_instance` to check each target and parent, including class, attributes, transforms, descendants and IDs when available. A path can match multiple objects. Resolve duplicate names before mutation.
4. For bulk work, compute a read-only preview with exact bounds, expected counts by action, protected objects, overlaps and recovery method. Check spawns, paths and nearby builds. Stay read-only for a preview request. Clarify any destructive scope the user has not authorized.

## Apply bounded changes

Use `execute_luau` only if exposed and permitted. Recheck target identity and preconditions inside the write. For duplicate names, enumerate siblings and require a unique match on verified attributes or other stable evidence. Stop on drift.

For risky batches, keep a recovery record outside the running call. For example, record the place, operation ID, target IDs or tile bounds, snapshot location and expected changes before each write. Mark a batch verified only after readback. Treat an interrupted batch as potentially applied.

- **Parts** — Build small batches off-tree. Set size, CFrame, material, anchoring and collision intentionally before parenting. Mark new roots with a unique operation attribute. Validate the first batch before repeating. Yield between expensive chunks with `task.wait()` and recheck after yielding. One huge parent assignment can still stall Studio.
- **Existing objects** — Record original and intended property values. For removal, verify the exact instance and its entire subtree, including scripts and constraints. Prefer a recoverable move when appropriate. A shared name, tag or bounding box alone never establishes ownership. Avoid blanket clears. Require a tested recovery path before irreversible work.
- **Terrain** — Compute the affected Region3 on the 4-stud voxel grid. Check expansion against authorized bounds and mask off excluded cells. Snapshot each tile before writing. For [voxel channels](https://create.roblox.com/docs/reference/engine/classes/Terrain), preserve solid occupancy, liquid occupancy and material, using `SolidMaterialIndex` where supported to retain custom slots. Write with the same bounds and resolution. Avoid global material changes for local edits. If lossless recovery is uncertain, work on a disposable copy or pause that edit.

## Verify or recover

Read back counts, transforms, collision flags and affected voxel channels. Compare protected neighbors against the preview. Report changed paths, deviations and remaining checks. Saving or publishing requires its own scope.

On error, timeout or disconnect, halt the batch. Reconnect and inspect partial effects before any retry. Reverse completed changes in reverse order only where the current state still matches this operation's writes. Restore captured properties and tiles, and remove only verified new objects with no foreign descendants. Re-read the result. Report conflicts or missing snapshots instead of overwriting intervening work. Luau locals alone cannot support recovery after a lost call.

**Example** — For “replace the east bridge railings,” preview the exact rails and keep the deck and west bridge protected. If a railing contains an unexpected script, leave it intact and report the conflict.
