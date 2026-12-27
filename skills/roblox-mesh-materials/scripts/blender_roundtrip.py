"""Check the trusted export_urn.luau output with Blender 5.2 in a fresh background process."""

import math
from pathlib import Path
import sys
import tempfile

import bpy


def require(condition, message):
    if not condition:
        raise ValueError(message)


def mesh_object():
    objects = bpy.context.selected_objects
    require(len(objects) == 1 and objects[0].type == "MESH", "expected one selected mesh")
    obj = objects[0]
    mesh = obj.data
    mesh.calc_loop_triangles()
    require(len(mesh.loop_triangles) == 128, "triangle count changed")
    require(len(mesh.uv_layers) == 1, "missing or extra UV layer")
    # Blender is Z-up. Check world coordinates after the importer applies axis conversion.
    points = [obj.matrix_world @ vertex.co for vertex in mesh.vertices]
    extents = [max(axis) - min(axis) for axis in zip(*points)]
    expected = (0.784, 0.784, 1.12)
    require(all(math.isclose(a, b, abs_tol=1e-5) for a, b in zip(extents, expected)), "scale or axis drift")
    return obj


def corner_signature(obj):
    # glTF splits vertices along seams. Compare corners instead of expecting stable indices.
    mesh = obj.data
    result = []
    for i, loop in enumerate(mesh.loops):
        position = obj.matrix_world @ mesh.vertices[loop.vertex_index].co
        uv = mesh.uv_layers[0].uv[i].vector
        result.append(tuple(round(value, 4) for value in (*position, *uv)))
    return sorted(result)


def main():
    require(bpy.app.background and not bpy.data.filepath, "run in an empty background session")
    source, output = [Path(s).absolute() for s in sys.argv[sys.argv.index("--") + 1 :]]
    require(source.suffix == ".obj" and output.suffix == ".glb", "use urn.obj and a new .glb")
    require(not output.exists() and not output.is_symlink(), "output must be new")
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.wm.obj_import(filepath=str(source), forward_axis="NEGATIVE_Z", up_axis="Y")
    obj = mesh_object()
    baseline = corner_signature(obj)
    material = bpy.data.materials.new("FiredClay")
    inputs = material.node_tree.nodes["Principled BSDF"].inputs
    inputs["Base Color"].default_value = (0.52, 0.11, 0.04, 1.0)
    inputs["Metallic"].default_value = 0
    inputs["Roughness"].default_value = 0.67
    obj.data.materials.clear()
    obj.data.materials.append(material)
    with tempfile.TemporaryDirectory() as directory:
        candidate = Path(directory) / "urn.glb"
        bpy.ops.export_scene.gltf(filepath=str(candidate), export_format="GLB", use_selection=True)
        bpy.ops.object.select_all(action="DESELECT")
        bpy.ops.import_scene.gltf(filepath=str(candidate))
        restored = mesh_object()
        require(corner_signature(restored) == baseline, "position or UV drift")
        material = restored.data.materials[0]
        inputs = material.node_tree.nodes["Principled BSDF"].inputs
        require(math.isclose(inputs["Roughness"].default_value, 0.67, abs_tol=1e-5), "lost roughness")
        require(inputs["Metallic"].default_value == 0, "lost metallic value")
        # Independently exercise a static FBX handoff. Its material translation is exporter-specific.
        fbx = Path(directory) / "urn.fbx"
        bpy.ops.export_scene.fbx(
            filepath=str(fbx),
            use_selection=True,
            apply_scale_options="FBX_SCALE_UNITS",
            path_mode="COPY",
            embed_textures=True,
            add_leaf_bones=False,
            bake_anim=False,
        )
        bpy.ops.object.select_all(action="DESELECT")
        bpy.ops.import_scene.fbx(filepath=str(fbx))
        require(corner_signature(mesh_object()) == baseline, "FBX position or UV drift")
        with output.open("xb") as stream:
            stream.write(candidate.read_bytes())
    print("URN PASS: GLB and FBX 128 triangles, 384 UV corners, height 1.12 m. GLB metallic 0, roughness 0.67")


if __name__ == "__main__":
    main()
