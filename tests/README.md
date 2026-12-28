# Creative workflow checks

Start with the [offline suite](../docs/testing.md). Use an isolated unpublished place for live checks. Stop Play and remove the temporary test content afterwards.

- **GUI** — Bundle [Input](Input.client.luau) and [Play](Play.client.luau) separately with [bundle.py](../skills/roblox-gui-design/scripts/bundle.py). Run one LocalScript at a time. Verify focus, repeated input, cancellation, resizing and teardown.
- **VFX** — Place the six [template modules](../skills/roblox-vfx/SKILL.md) together in ReplicatedStorage.TestKit. Run [qa_vfx](qa_vfx.luau) as a client-required module and pass the folder and a short hold time to its returned function. [Wake](qa_wake.luau) checks reuse. Review the actual effect separately in motion.
- **Modeling** — Follow the [mesh fixture](studio/mesh.luau) in Edit mode. Check silhouette, seams, UVs, scale and cleanup. The [modeling guide](../skills/roblox-mesh-materials/SKILL.md) covers Blender transfer.

For the [five-module integration test](studio/mesh_templates.luau), run this command from the repository root with Blender 5.2 in a fresh work folder.

```sh
blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P skills/roblox-mesh-materials/scripts/forge.py -- --dest .scratch/mesh-fixture
```

Copy the five [templates](../skills/roblox-mesh-materials/references/templates.md) and the generated Enamel.luau into ServerStorage.TestKit as ModuleScripts. Run the fixture in unpublished Studio Edit with editable mesh and image access. It checks the original seven entries, a custom selection, re-centering, four pixel buffers, cancellation and cleanup. Expect one deliberate Inlay warning for a truncated entry named Bad. The offline Lathe and Sweep tests also run through scripts/validate.py.

Record the Studio build, device, viewport, inputs and observed results. Offline success alone does not establish visual quality or device performance.
