# Art, asset and collision review

Start with the existing palette, value range, silhouette language, architecture, trim scale and lighting. Translate references into original proportions and material decisions. Avoid imposing an unrelated theme.

## Choose a representation

| Need | Starting point | Verification |
| --- | --- | --- |
| Simple repeatable solid, greybox or invisible proxy | Part | Anchoring, seams, surface alignment |
| Curved, sculpted or UV-specific silhouette | MeshPart | Import scale, origin, collision hull and LOD |
| Repeated building bays | Modular kit with common sockets | One corner, mirrored orientation, grid closure |
| Continuous land, caves and shore | Terrain | Voxel resolution, water and navigation clearance |
| Retopology, authored UVs, baked detail or intricate profiles | External DCC such as Blender | Export one known-size sample, inspect winding, normals and material boundaries |

The general import guide currently lists 20,000 triangles per individual mesh and texture support up to 4096×4096. Check the current asset category, avatar rules and importer before exporting. These ceilings do not size a scene. Budget visible copies, draw calls and texture memory from a representative device and camera distance. Spend silhouette detail on focal objects. Remove hidden faces only if never exposed and avoid thin slivers, broken normals and needless subdivisions.

Pack UV islands with mip-safe padding. Match texels per stud among adjacent surfaces and check with a checkerboard. Tile common surfaces and reuse texture and mesh IDs. For unique UVs use SurfaceAppearance color (unlit albedo), normal (tangent-space relief), roughness (highlight spread) and metalness (conductor mask). Avoid baking directional lighting into color. Compare under grazing and diffuse light. Prefer a shared MaterialVariant for repeating custom materials. Avoid global overrides for a local change. Compare RenderFidelity and CollisionFidelity separately on representative copies. Some properties must be set during authoring.

If available, `search_asset` provides metadata and `insert_asset` accepts an asset ID in Edit. Review creator, permission, cost, contents and scripts in an isolated place. Generation tools require their own capability and authorization. A texture job may replace its source. Copy the reviewed original first. If unavailable, use a library or labeled proxy and document the required import.

## Composition and lighting

Compose from spawn, the first fork and the objective. Reserve high contrast for action cues. Give each district a readable landmark and repeat architectural rules with intentional variations. Cluster vegetation by water, altitude, slope and use, leaving routes open. Stage evidence of use such as worn steps beside a loading dock. Check repetition from player height.

Snapshot Lighting and relevant camera effects. Test time of day and shadows first, then Sky and Atmosphere for distance separation. Balance entrances with local fill before raising global brightness. Apply Bloom or color correction sparingly and compare with effects disabled. Verify readable targets in dark rooms and bright exits and avoid changing other districts accidentally.

## Physical pass

- Anchor static assemblies intentionally. Separate movable doors, vehicles and physics props. Give complex shapes simple invisible colliders where appropriate and avoid duplicate blocking shells.
- CanCollide blocks movement, CanTouch controls contact events and CanQuery controls spatial queries (disabling query requires collision off). Check collision-group pairs and ray filters for players, NPCs, pickups and weapons before changing any flag.
- Slide along walls, climb stairs at angles, traverse doorway thresholds and push against map boundaries. Verify camera, NPC, projectile and interaction rays as well as the avatar. Remove coplanar decorative faces that flicker, seal unintended gaps and keep invisible barriers predictable.
