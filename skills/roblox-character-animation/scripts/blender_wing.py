"""Build a weighted tidal wing, then verify one FBX action in fresh Blender data."""

import json
import math
from pathlib import Path
import sys
import tempfile

import bmesh
import bpy


FPS = 30
FRAMES = range(1, FPS + 2)
PARENTS = {"Root": None, "Spar": "Root", "Fan": "Spar"}


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def make_rig():
    data = bpy.data.armatures.new("WingSkeleton")
    rig = bpy.data.objects.new("TidalRig", data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    start = 0
    for name, end in zip(PARENTS, (0.14, 1.18, 2.38)):
        bone = data.edit_bones.new(name)
        bone.head, bone.tail = (0, start, 0), (0, end, 0)
        if PARENTS[name]:
            bone.parent = data.edit_bones[PARENTS[name]]
            bone.use_connect = True
        start = end
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig


def make_wing(rig):
    # Each station specifies span, swept center, half chord and half thickness in meters.
    profiles = [
        (.14, 0, .09, .05), (.28, -.04, .21, .073), (.58, -.08, .30, .089),
        (.85, -.07, .34, .080), (1.00, -.03, .32, .070), (1.09, -.01, .30, .060),
        (1.18, 0, .285, .055), (1.27, .025, .31, .049), (1.36, .05, .35, .045),
        (1.62, .15, .38, .042), (1.94, .30, .29, .037), (2.23, .43, .15, .023),
        (2.38, .53, .028, .010),
    ]
    points, faces, colors = [], [], []
    sides = 8
    for ring, (span, center, chord, height) in enumerate(profiles):
        for index in range(sides):
            angle = index * math.tau / sides
            camber = .5 * height * math.sin(angle) ** 2
            points.append((center + chord * math.cos(angle), span, camber + height * math.sin(angle)))
            if ring:
                a = (ring - 1) * sides + index
                b = (ring - 1) * sides + (index + 1) % sides
                faces.append((a, a + sides, b + sides, b))
                colors.append(2 if ring in (1, 7, 12) else (1 if index in (0, 7) else 0))
    for offset, span, x in ((0, .14, 0), (len(points) - sides, 2.38, .53)):
        middle = len(points)
        points.append((x, span, 0))
        for index in range(sides):
            edge = (offset + index, offset + (index + 1) % sides)
            faces.append((middle, *(reversed(edge) if offset else edge)))
            colors.append(2)

    data = bpy.data.meshes.new("Fin")
    data.from_pydata(points, [], faces)
    data.update()
    require(not data.validate(), "invalid geometry")
    obj = bpy.data.objects.new("TidalWing", data)
    bpy.context.collection.objects.link(obj)
    obj.parent = rig
    obj.modifiers.new("Skin", "ARMATURE").object = rig
    spar, fan = [obj.vertex_groups.new(name=name) for name in ("Spar", "Fan")]
    for i, (_, span, _) in enumerate(points):
        t = min(1, max(0, (span - 1.0) / .36))
        w = t * t * (3 - 2 * t)
        if w < 1:
            spar.add([i], 1 - w, "REPLACE")
        if w > 0:
            fan.add([i], w, "REPLACE")

    palette = [(0.02, .41, .51, 1), (.025, .055, .15, 1), (1, .52, .075, 1)]
    tint = data.color_attributes.new(name="Enamel", type="BYTE_COLOR", domain="CORNER")
    for face, color in zip(data.polygons, colors, strict=True):
        for corner in face.loop_indices:
            tint.data[corner].color = palette[color]
    obj.select_set(True)
    return obj


def animate(rig):
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.render.fps_base = 1
    scene.frame_start, scene.frame_end = FRAMES[0], FRAMES[-1]
    for frame in FRAMES:
        phase = math.tau * (frame - 1) / FPS
        # A sharper downstroke, a delayed outer fan and a small change in pitch.
        poses = {
            "Spar": (32 * math.cos(phase) - 5 * math.sin(2 * phase), 4 * math.sin(phase), 0),
            "Fan": (17 * math.cos(phase - .68), 9 * math.sin(phase - .43), 5 * math.sin(phase)),
        }
        for name, rotation in poses.items():
            bone = rig.pose.bones[name]
            bone.rotation_mode = "XYZ"
            bone.rotation_euler = tuple(map(math.radians, rotation))
            bone.keyframe_insert(data_path="rotation_euler", frame=frame)
    rig.animation_data.action.name = "TideStroke"
    scene.frame_set(1)


def inspect(rig, obj):
    hierarchy = {b.name: b.parent.name if b.parent else None for b in rig.data.bones}
    require(hierarchy == PARENTS, f"skeleton changed {hierarchy}")
    require(any(m.type == "ARMATURE" and m.object == rig for m in obj.modifiers), "no skin")
    require(rig.animation_data and rig.animation_data.action, "no action")
    require(len(bpy.data.actions) == 1, "expected one animation")
    require("Enamel" in obj.data.color_attributes, "missing vertex color layer")
    hull = bmesh.new()
    try:
        hull.from_mesh(obj.data)
        require(all(edge.is_manifold for edge in hull.edges), "open or non-manifold wing")
        require(hull.calc_volume(signed=True) > 0, "inside-out winding")
    finally:
        hull.free()
    scene = bpy.context.scene
    span = tuple(rig.animation_data.action.frame_range)
    require(all(abs(a - b) < .001 for a, b in zip(span, (1, 31))), f"wrong keys {span}")
    require(abs(scene.render.fps / scene.render.fps_base - FPS) < .001, "wrong FPS")
    shared = 0
    for point in obj.data.vertices:
        weights = {obj.vertex_groups[g.group].name: g.weight for g in point.groups if g.weight > 0}
        require(set(weights) <= {"Spar", "Fan"}, "unexpected influence")
        require(abs(sum(weights.values()) - 1) < 1e-5, "weights do not sum to one")
        shared += len(weights) == 2
    require(shared > 0, "hinge has no blended weights")
    obj.data.calc_loop_triangles()
    require(len(obj.data.loop_triangles) == 208, "triangle count changed")

    samples, hinge = [], []
    for frame in FRAMES:
        scene.frame_set(frame)
        evaluated = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
        vertices = [evaluated.matrix_world @ v.co for v in evaluated.data.vertices]
        samples.append(vertices)
        require((rig.matrix_world @ rig.pose.bones["Root"].head).length < .0001, "root drift")
        hinge.append((rig.matrix_world @ rig.pose.bones["Fan"].head).z)
    expected = 1.04 * math.sin(math.radians(32))
    require(abs(hinge[0] - expected) < .0001 and abs(hinge[15] + expected) < .0001,
            "wrong stroke direction or amplitude")
    require(max((p - q).length for p, q in zip(samples[0], samples[-1])) < .0001, "open loop")
    return samples, shared


def compare(source, restored):
    # Match geometry even if FBX reordered vertex IDs. Preserve multiplicity per frame.
    error = 0
    for original, imported in zip(source, restored, strict=True):
        remaining = imported.copy()
        require(len(remaining) == len(original), "vertex count changed")
        for point in original:
            index = min(range(len(remaining)), key=lambda k: (point - remaining[k]).length_squared)
            error = max(error, (point - remaining.pop(index)).length)
    require(error < .0001, f"deformation drift {error:.8f} meters")
    return error


def main():
    require(bpy.app.background and not bpy.data.filepath, "use an empty background session")
    output, = sys.argv[sys.argv.index("--") + 1:]
    output = Path(output).absolute()
    require(output.suffix == ".fbx" and not output.exists() and not output.is_symlink(),
            "supply a new .fbx output path")
    bpy.ops.object.select_all(action="DESELECT")
    rig = make_rig()
    obj = make_wing(rig)
    animate(rig)
    original, shared = inspect(rig, obj)
    with tempfile.TemporaryDirectory() as temp:
        fbx = Path(temp) / "Wing.fbx"
        bpy.ops.export_scene.fbx(
            filepath=str(fbx), use_selection=True, object_types={"MESH", "ARMATURE"},
            apply_scale_options="FBX_SCALE_UNITS", add_leaf_bones=False, bake_anim=True,
            bake_anim_use_nla_strips=False, bake_anim_use_all_actions=False,
            bake_anim_step=1, bake_anim_simplify_factor=0, use_metadata=False,
        )
        # The source action must not supply the playback being tested.
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.fbx(filepath=str(fbx), anim_offset=0, use_image_search=False)
        imported_rig, = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
        imported_obj, = [o for o in bpy.context.scene.objects if o.type == "MESH"]
        restored, after = inspect(imported_rig, imported_obj)
        require(shared == after, "mixed influence count changed")
        drift = compare(original, restored)
        with output.open("xb") as stream:
            stream.write(fbx.read_bytes())
    print(json.dumps({
        "blender": bpy.app.version_string, "result": "PASS", "samples": len(restored),
        "vertices": len(restored[0]), "mixed": shared, "max_error_m": drift, "studio": "NOT RUN",
    }, sort_keys=True))


if __name__ == "__main__":
    main()
