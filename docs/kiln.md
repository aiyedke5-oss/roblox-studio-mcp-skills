# Kiln · procedural mesh and material study

![Three patterned glazed vessels in the Studio Edit viewport](images/kiln.jpg)

This local study uses three closed profiles, 48 radial segments and 3,744 triangles across the vessels. Each mesh has separate position, normal and UV indices. Its four 512 × 512 maps share a pattern mask for clay, slip and metallic trim. The dark mouths are painted on solid caps. A usable interior would need an inner wall and a separate floor.

## Reproduce the capture

1. Open a fresh unpublished local file with no valuable content. Inspect [the fixture builder](../scripts/studio_fixture.py), [mesh adapter](../skills/roblox-mesh-materials/assets/templates/MeshPreview.luau), [profile generator](../skills/roblox-mesh-materials/assets/templates/Lathe.luau) and [glaze generator](../skills/roblox-mesh-materials/assets/templates/Glaze.luau).
2. Run `python3 scripts/studio_fixture.py kiln` in the checkout. Send the printed source to Studio's Edit command bar or authorized execute_luau in Edit. It creates three ModuleScripts under ServerStorage.TestKit. With a full test kit already installed, skip this step.
3. Optionally run [mesh assertions](../tests/studio/mesh.luau). Then run [Kiln](../demo/Kiln.luau) as a single Edit command. Expect 10 parts including two light sources, 3,744 vessel faces and 12 in-memory images. On denial or exhaustion stop and discard this file. Never publish to bypass access checks.
4. Focus Workspace.KilnStudy. For the recorded 1583 × 764 frame set the test camera's vertical field of view to 38°, position to (0, 107.3, 15.05) and look at (0, 103.2, 0). Wait for textures and lighting. Check the foot of each vessel, cap edges, diamond alignment, reverse side seam and highlights. Discard the file after inspection.

The first rendering revealed a gap between each base and its pedestal. The editable vertices retained their profile origin. Recentring before building collision corrected the placement. The regression uses a raised profile and seven segments to check all three axes. The capture verifies local Edit appearance. There was no upload or published-client test. For the separate OBJ, GLB and FBX transfer exercise see [model transfer](../skills/roblox-mesh-materials/references/import.md).
