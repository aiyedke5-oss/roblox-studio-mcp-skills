"""Build two contrasting local fixtures. Run in a new factory-startup Blender background session."""
import argparse
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from sections import Batch, ellipse, painted_material, rectangle


def portal(root, group):
    layout = (2, 64, 4)
    paint = painted_material("Slate", [(.21, .27, .32), (.41, .54, .57), (.91, .49, .31)], layout, wear=.15)
    parts = Batch()
    for x, width, z, height in [(-1, .4, 0, 2.2), (1, .4, 0, 2.2), (0, 2.4, 2.2, .45)]:
        rows = []
        for h, inset in [(0, .03), (.03, 0), (height-.03, 0), (height, .03)]:
            rows.append([(x+u, v, z+w) for u, v, w in rectangle(h, width-2*inset, .5-2*inset, .045)])
        parts.loft(rows, lambda j, i: 2 if j != 1 else i % 2, caps=(0, 1))
    return parts.build("Portal", group, parent=root, material=paint, atlas=layout)


def vessel(root, group):
    # Continuous wall, lip, inside and floor. Preserve a real cavity.
    parts = Batch()
    profile = [(0, .4), (.045, .46), (.16, .49), (.53, .65), (.95, .61),
               (1.3, .35), (1.46, .31), (1.54, .36), (1.56, .35), (1.56, .30),
               (1.53, .295), (1.46, .255), (1.3, .29), (.95, .55), (.53, .59),
               (.16, .43), (.085, .39)]
    parts.loft([ellipse(z, r, .88*r, 32) for z, r in profile])
    mat = bpy.data.materials.new("Porcelain")
    mat.diffuse_color = (.095, .34, .29, 1)
    mat.roughness = .27
    mat.use_nodes = True
    shader = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = mat.diffuse_color
    shader.inputs["Roughness"].default_value = mat.roughness
    obj = parts.build("Vessel", group, parent=root, material=mat, smooth=True)
    for face in obj.data.polygons:
        if len(face.vertices) > 4:
            face.use_smooth = False
    return obj


def main():
    if not bpy.app.background or bpy.data.filepath or "--factory-startup" not in sys.argv:
        raise RuntimeError("Use a new background session with --factory-startup")
    parser = argparse.ArgumentParser()
    parser.add_argument("example", choices=["portal", "vessel"])
    parser.add_argument("dest", type=Path)
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:])
    out = args.dest.resolve()
    out.mkdir(parents=True, exist_ok=False)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    group = bpy.data.collections.new("01 Geometry")
    scene.collection.children.link(group)
    root = bpy.data.objects.new("Asset", None)
    group.objects.link(root)
    obj = {"portal": portal, "vessel": vessel}[args.example](root, group)
    center = Vector((0, 0, obj.dimensions.z / 2))
    cam = bpy.data.cameras.new("Inspection")
    cam.type = "ORTHO"
    cam.ortho_scale = max(obj.dimensions) * 1.36
    eye = bpy.data.objects.new("Review", cam)
    scene.collection.objects.link(eye)
    eye.location = center + Vector((2, -5, 2.3))
    eye.rotation_euler = (center-eye.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = eye
    scene.render.resolution_x = scene.render.resolution_y = 900
    scene.world = bpy.data.worlds.new("Softbox")
    scene.world.use_nodes = True
    bg = next(n for n in scene.world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (.56, .60, .68, 1)
    bg.inputs["Strength"].default_value = .72
    for label, point, power in [("Key", (-3, -4, 5), 550), ("Rim", (3, 2, 4), 370)]:
        light = bpy.data.lights.new(label, "AREA")
        light.energy = power
        light.size = 3
        lamp = bpy.data.objects.new(label, light)
        scene.collection.objects.link(lamp)
        lamp.location = center + Vector(point)
        lamp.rotation_euler = (center-lamp.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 8
    for item in (obj, root):
        item.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.context.view_layer.update()
    result = bpy.ops.export_scene.gltf(filepath=str(out / "study.glb"), export_format="GLB",
                                       use_selection=True, export_current_frame=True,
                                       export_animations=False, export_lights=False, export_cameras=False)
    if "FINISHED" not in result:
        raise RuntimeError("Export failed")
    bpy.ops.wm.save_as_mainfile(filepath=str(out / "study.blend"))


if __name__ == "__main__":
    main()
