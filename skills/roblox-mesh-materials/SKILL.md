---
name: roblox-mesh-materials
description: Create or diagnose Roblox MeshParts, procedural EditableMesh geometry, UV seams, normals, PBR textures, SurfaceAppearance, MaterialVariant, LOD, collision and Blender or Three.js asset transfers through OBJ, FBX or glTF.
---

# Build and verify a 3D asset

1. Define the asset's silhouette at gameplay distance, dimensions in studs, pivot, moving pieces, expected collisions and target hardware. Inspect an existing asset's source, owner, hierarchy, dependencies and units. Establish a restorable version before edits. Keep a backup outside the session. A preview can stay local.
2. Choose the least complex representation that carries the silhouette and motion. For a surface of revolution use [Lathe](assets/templates/Lathe.luau) and [geometry](references/geometry.md). For a curved horn, root, cable or tail use [Sweep](assets/templates/Sweep.luau) and [curve construction](references/sweep.md). Both produce indexed plans for [MeshPreview](assets/templates/MeshPreview.luau). For sculpted surfaces, deforming rigs or artist-authored bevels use [external modeling and transfer](references/import.md). An optional [OBJ export](scripts/export_urn.luau) and [Blender round trip](scripts/blender_roundtrip.py) exercise the lathe profile outside Studio.
3. For original textures, atlases, baked maps, tiling, alpha and map transfer use [materials](references/materials.md). For a local four-map example attach [Glaze](assets/templates/Glaze.luau) to a detached Lathe preview. Identify which channels and UV islands carry each detail before generating art.
4. In Studio call `list_roblox_studios`, match the requested file, then check `get_studio_state`. Use the current schemas and Roblox guidance. In Edit inspect the destination and dependencies, build a detached candidate and recheck after yielding. Distinguish a local preview, an authorized permanent upload and a published game. Keep unreviewed content out of Play.
5. Verify expected versus observed dimensions, triangle and material counts, orientation, visible seams, silhouette, movement clearances and frame cost. Check the closest interaction, the normal camera and a far shot. Record changes, cleanup and any missing evidence. Recheck [sources](references/sources.md) for changing limits. Without Studio run the applicable file checks and leave rendering, collision and replication unverified.

For a four-stud glazed urn, generate the closed profile first. Verify its proportions and hard rim, place a tileable band across the side strip, then check the join at +X under grazing light. An open pot needs an inner wall, rim and floor.
