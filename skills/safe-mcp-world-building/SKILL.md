---
name: safe-mcp-world-building
description: Plan, build, inspect or recover Roblox Studio maps through MCP, including greyboxes, modular placement, Terrain, lighting and scoped Workspace cleanup.
---

# Safe MCP world building

## Textured map production

For a full environment, inspect the references from above and from a player camera. Mark the routes and silhouette landmarks before detail. Use Blender for focal curved assets and Studio for scale, collision, lighting and repeatable placement. [Glaze](assets/templates/Glaze.luau) contains seamless paving, stud relief, wood, water and radial mosaic generators. Adapt the world name and part-name groups at the top of the binding. Call the returned function with the HUD root and keep its cleanup callback.

Share each EditableImage among Texture.ColorMapContent layers. Set a common physical tile size and align offsets across adjacent surfaces. Render an alpha-masked circular motif on the top face of a transparent, non-query plane one tile wide. Leave a solid ground surface below it. Check seams, distance shimmer, the fallbacks and the shadow direction in Play.

The optional Flora attributes use one string per name and six-digit color. Each record has 15 little-endian floats for size and CFrame components. Generate only inert decorations this way. Verify both server parts and total client geometry, measure stream-in and remove local instances and texture layers on teardown. Run the route sweep before and after the art pass.

Group static map models, spawn points, live NPCs and interactions separately in Workspace. Keep unused maps and NPC templates in ServerStorage. Audit Sky, Atmosphere and global effects in Lighting and MaterialVariant in MaterialService. Keep passive world UI attached to the relevant part and interactive views in PlayerGui with Adornee. Before creating or moving instances, check audience, authority, clone lifetime and Edit ownership. For uncertain placement or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

## Establish the edit boundary

1. Use `list_roblox_studios`. Match the requested file or place ID, resolve ambiguity and pass `studio_id` to subsequent calls. Follow the connected server's guidance. Check `get_studio_state` for **Edit mode** before writing. Leave other runs intact. Without MCP, limit work to supplied files and a plan.
2. Explore `Workspace` with `search_game_tree` and narrow incomplete results. Record map bounds, pivots, spawns, Terrain, Lighting, gameplay zones, tags, constraints and important paths. Use `inspect_instance` for target and parent. Paths can match multiple instances. Corroborate names with class, attributes, ancestry and IDs where available.
3. Search Script, LocalScript and ModuleScript consumers with `script_grep` and `script_read`. Follow tags, object references, requires, positional triggers and spawn or quest links. Mark unresolved dynamic references. Preserve these interfaces during replacement.
4. Produce a before-state and proposed change list by target, action, count, bounds, overlaps, protected neighbors and recovery method. Preview requests stay read-only. Resolve ambiguity or missing destructive authorization before proceeding. Never clear a map, Terrain, scripts, lighting or systems as incidental setup.

## Choose the relevant design pass

- For a new area use [level design](references/level-design.md) to choose the loop, route tests and greybox. For surface, grid, connector or procedural placement, read [geometry](references/geometry.md) and adapt [Geometry](assets/templates/Geometry.luau).
- For repeatable structures and stream boundaries see [the dock workflow](references/dock.md) and [Boardwalk](assets/templates/Boardwalk.luau).
- For a seeded coastal kit with a part limit, see [Coast](references/coast.md). Measure a stationary layout in Edit or Server with the [read-only world audit](references/world-audit.md). Check declared collision roles, supports and route clearance before Play.
- For voxel work use [terrain recovery](references/terrain.md) and [TerrainTile](assets/templates/TerrainTile.luau). Block risky writes until the precise region has a verified restorable backup.
- For art, physics or finish use [assets and lighting](references/art.md). For capabilities and limits consult [sources](references/sources.md).

## Apply, verify and recover

Use `execute_luau` only when available and authorized. Keep a record **outside the running call** with place, operation ID, stable target identity, old and intended values, snapshot location and batch status. Before writing, enumerate siblings and require exactly one verified target or a confirmed empty destination. On retry, skip matching completed output and stop on conflicts.

Build small named Models off-tree under purpose-specific Folders. Mark new roots with the operation ID. Parent one bounded subtree at a time. Check the first batch before repeating, yield between heavy chunks with `task.wait()` and recheck preconditions after yielding. For removal audit every descendant and external constraint. Prefer a reversible move when safe. Never infer ownership from a tag or name alone.

Read back counts, transforms, collision flags, terrain and protected neighbors. Check the player route from spawn, camera, seams and frame cost. Report paths, observed results and untested cases. Saving or publishing needs separate scope.

On failure, timeout or lost connection, halt and reconcile even the unfinished batch before retrying. Reverse changes in reverse order only where current state matches your writes. Restore captured values and tiles. Remove only verified new objects without foreign descendants. Re-read and report conflicts. Without durable snapshots recovery after disconnect is uncertain. Treat ChangeHistoryService as optional plugin support, never assume MCP undo.

**Example** — Replace the east bridge rails while preserving the deck and west bridge. If either rail holds a quest script or the same path resolves twice, isolate the dependency before changing it.
