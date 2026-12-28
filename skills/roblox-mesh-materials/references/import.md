# Model transfer and verification

## Choose a route

1. Keep the original Blender or Three.js scene intact. Work on a copy. Record selected objects, world-space landmark distances, positive scale, facing and an asymmetric detail, expected parts and pivots, triangles after modifiers, material names and source image files. Export only the required selection and rig dependencies.
2. **OBJ** carries static geometry, normals and UVs here. Document units and axes. Inspect any MTL and image dependencies separately. Use **FBX** or **glTF** for hierarchy, PBR or rigs. For Blender FBX use Copy with embedded textures, FBX Unit Scale, disable Add Leaf Bones and bake animation only for the intended clip. Test one clip at a time. For glTF prefer a self-contained GLB. Verify external image and buffer paths for loose glTF.
3. **Three.js** provides external tooling. In an existing trusted browser project, wait for texture loads, update the selected hierarchy's world matrices and use `GLTFExporter` from `three/addons/exporters/GLTFExporter.js`. Export a dedicated scene with `await new GLTFExporter().parseAsync(scene, {binary: true, onlyVisible: true})`. Save the resulting ArrayBuffer as GLB. Bake unsupported shader logic to images. Reopen it with a separate loader and compare mesh counts, bounds, UVs and materials. A browser render does not verify Studio.
4. **Studio Importer** accepts local OBJ, FBX and glTF. Inspect warnings and scale units before importing. Check **Upload to Roblox**, which can be on by default. Disable inventory upload for local iteration. If a fully offline workflow is required, keep the test in external tools. Look for nested Models and one MeshPart per glTF primitive. Match descendants by identity and expected hierarchy.
5. **Studio MCP** can offer optional `generate_mesh` for new geometry, `segment_mesh` for moving pieces or `generate_procedural_model` for parameterized structures. Check the current schema, cost and authorization. Poll an existing async job before retrying. Inspect the result and any scripts before running it. `insert_asset` consumes an asset ID. Passing a local filename as its ID cannot import a model.
6. **Authorized uploads only**. Load current `rbx-import-asset`, `rbx-open-cloud-usage` and `rbx-permissions` guidance if available. Check target creator, account or group, file rights, approved path, formats, sizes and scopes. The observed `open_cloud_invoke` upload list included GLB, glTF and FBX and omitted OBJ. For supported exports, use the current Assets API multipart contract and approved local file. Preserve the operation ID, poll to completion, inspect moderation, then insert by the returned asset ID in isolated Edit. Reconcile timeouts before retry. Never bypass denied paths, send keys or grant access to force a preview.
7. Compare source and target dimensions, pivot, hierarchy, handedness, normal orientation and material maps. Verify a near view, distant silhouette, moving components and collision in Play. A scaled model with misplaced attachments or a blank color map fails the handoff even when the upload succeeded.

## Reproduce the urn transfer locally

Use a new empty working directory. Point `SKILL` to the absolute path of this skill. Run the [OBJ generator](../scripts/export_urn.luau) using Luau CLI and the [round-trip check](../scripts/blender_roundtrip.py) using Blender 5.2 from PATH. Only give the Blender script the supplied exporter's OBJ output. It starts with factory defaults, assigns a solid clay material to the imported selection, exports a temporary GLB and compares its re-import with the OBJ. It repeats geometry and UV checks through a temporary static FBX before retaining the GLB. It refuses an existing GLB destination. The commands below use a POSIX shell.

```sh
luau "$SKILL/scripts/export_urn.luau" > urn.obj &&
blender --background --factory-startup --disable-autoexec --python-exit-code 1 \
  --python "$SKILL/scripts/blender_roundtrip.py" -- urn.obj urn.glb
```

In PowerShell use an empty directory and set `$SKILL` to the folder path.

```powershell
luau "$SKILL/scripts/export_urn.luau" | Set-Content -Encoding ascii urn.obj
if ($LASTEXITCODE) { throw "Export failed" }
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python "$SKILL/scripts/blender_roundtrip.py" -- urn.obj urn.glb
if ($LASTEXITCODE) { throw "Round trip failed" }
```

The example uses 0.28 meters per stud and checks 128 triangles, 384 corner positions and UVs, height 1.12 m and the GLB's metallic 0 and roughness 0.67. It flips texture V once when writing OBJ. It carries scalar PBR values only. To test image transfer, map the actual images in Blender and inspect the exported texture references separately.

## Inspect the GLB in Three.js

In that same scratch directory, optionally install `three@0.188.0` using `npm install --ignore-scripts --save-exact three@0.188.0`. Save this as `check.mjs` and run `node check.mjs`. This Node example targets the image-free fixture. Use a browser with image decoders for textured GLBs.

```js
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { Box3, Vector3 } from "three";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";

const bytes = await readFile("urn.glb");
const data = bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
const { scene } = await new GLTFLoader().parseAsync(data, "");
const meshes = [];
scene.traverse(o => { if (o.isMesh) meshes.push(o); });
assert.equal(meshes.length, 1);
const { geometry: g, material: m } = meshes[0];
assert.equal((g.index ?? g.attributes.position).count / 3, 128);
assert.equal(g.attributes.uv.count, g.attributes.position.count);
assert.equal(g.attributes.normal.count, g.attributes.position.count);
assert.equal(m.metalness, 0);
assert(Math.abs(m.roughness - 0.67) < 1e-5);
const size = new Box3().setFromObject(scene, true).getSize(new Vector3());
assert(Math.abs(size.y - 1.12) < 1e-5);
console.log("GLB PASS", size.toArray(), g.attributes.position.count);
```

Expect one mesh with 128 triangles. The tested GLB had 136 position entries for 66 welded source positions due to per-corner attributes. Inspect the UV and normal splits before welding any duplicates. No step here uploads an asset.
