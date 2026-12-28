---
name: roblox-mesh-materials
description: Design, build, revise or diagnose Roblox 3D models from short briefs, reference images, turnarounds or existing assets. Use for Blender modeling, characters, creatures, vehicles, architecture, props, MeshParts, EditableMesh, topology, UVs, PBR textures, SurfaceAppearance, MaterialVariant, LOD, collision and OBJ, FBX or glTF transfers. Includes visual review and Studio handoff.
---

# Build and verify a 3D asset

## Start from the brief

Identify the subject, style, intended view, size, interaction, motion, reuse count, target devices and deliverables. Inspect references, source files and any existing hierarchy first. Distinguish the requested subject from screenshot controls, labels and alternate poses. For a short prompt infer reversible details from the project and state important assumptions. Ask only about unresolved decisions that materially change the result. Keep an editable original and a recoverable copy.

Use [production decisions](references/production.md) to turn evidence into proportions, construction, surface treatment and a performance budget. The four [production studies](references/studies.md) illustrate specific decisions. Choose the style and detail level anew for each asset.

## Choose a working route

- Check actual Blender access and version. Use it actively when shape, UVs, deformation, shading, baking or inspection benefit. Use Python for repeatable structure and measured checks, direct editing for shapes that need judgment, or both. See [Blender workflow and scripts](references/blender.md).
- Without Blender, use a suitable available DCC, an existing Three.js project or native modeling. Keep Parts for useful primitives, kit pieces and collision proxies. For complex forms use real mesh surfaces. Disclose any unexecuted steps and deliver what you can verify.
- For procedural Studio geometry start with the [template options and examples](references/templates.md). For the construction details read [topology and lathe](references/geometry.md) or [swept curves](references/sweep.md). Both feed [MeshPreview](assets/templates/MeshPreview.luau). For an optional hero weapon, palette decoder or urn see [existing studies](references/atelier.md). For UVs, atlases, baking and surface transfer see [materials](references/materials.md).

## Iterate to acceptance

1. Block the largest masses, ground contacts, openings and pivot locations. Match front and profile before details. Check an oblique view, the back and the normal gameplay distance.
2. Refine form, edge treatment, materials and purposeful variation. Preserve editable units and motion clearances. Inspect the actual scene, render matched angles and compare with the brief. Record the largest visible defect, fix its cause and repeat those views. Inspect without presentation effects too.
3. Review wireframe, normals, UVs, material boundaries, poses and cost. Count evaluated vertices, faces and triangles separately, per component and in total. Check [current specifications](references/sources.md) for the asset class. Never pad geometry to a sample count.
4. Save the editable source and export only intended dependencies. Reopen the actual deliverables. Follow [transfer](references/import.md) and, when integration is requested, [Studio acceptance](references/studio.md). Keep cloud upload and publication separate from local work.
5. Report files, preview, measured counts, checked views, remaining differences, untested stages and engine-only work. Distinguish rigid presentation poses, a weighted rig and a tested animation. Reserve claims of optimization or game readiness for measured results in the intended environment.
