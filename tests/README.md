# Creative workflow checks

Start with the [offline suite](../docs/testing.md). Use an isolated unpublished place for live checks. Stop Play and remove the temporary test content afterwards.

- **GUI** — Bundle [Input](Input.client.luau) and [Play](Play.client.luau) separately with [bundle.py](../skills/roblox-gui-design/scripts/bundle.py). Run one LocalScript at a time. Verify focus, repeated input, cancellation, resizing and teardown.
- **VFX** — Place the six [template modules](../skills/roblox-vfx/SKILL.md) together in ReplicatedStorage.TestKit. Run [qa_vfx](qa_vfx.luau) as a client-required module and pass the folder and a short hold time to its returned function. [Wake](qa_wake.luau) checks reuse. Review the actual effect separately in motion.
- **Modeling** — Follow the [mesh fixture](studio/mesh.luau) in Edit mode. Check silhouette, seams, UVs, scale and cleanup. The [modeling guide](../skills/roblox-mesh-materials/SKILL.md) covers Blender transfer.

Record the Studio build, device, viewport, inputs and observed results. Offline success alone does not establish visual quality or device performance.
