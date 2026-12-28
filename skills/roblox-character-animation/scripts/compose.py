"""Blender 5.2. Run in a factory-startup background instance. Units are studs."""

import bpy as b
from mathutils import Vector as V, Matrix, Euler
from math import sin, cos, pi, radians as rad
from pathlib import Path
import sys

if "--dest" not in sys.argv:
    raise ValueError("Supply -- --dest <working directory>")
here = Path(sys.argv[sys.argv.index("--dest") + 1]).resolve()
if (here / "Breakwater.blend").exists():
    raise FileExistsError(here / "Breakwater.blend")
here.mkdir(exist_ok=True, parents=True)
scene = b.context.scene
if not b.app.background or b.data.filepath:
    raise RuntimeError("Use blender -b --factory-startup")
b.ops.wm.read_factory_settings(use_empty=True)
scene = b.context.scene
scene.render.fps = 100
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "MATERIAL"
scene.display.shading.show_cavity = True
scene.display.shading.cavity_type = "BOTH"
scene.display.shading.show_shadows = True
scene.display.shading.background_type = "WORLD"
scene.world = b.data.worlds.new("Sea glass")
scene.world.color = (0.044, 0.069, 0.118)
scene.view_settings.view_transform = "Standard"


def mat(name):
    m = b.data.materials.get(name)
    if m:
        return m
    m = b.data.materials.new(name)
    m.diffuse_color = (
        *(pow(int(name[i : i + 2], 16) / 255, 2.2) for i in (0, 2, 4)),
        1,
    )
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = m.diffuse_color
    bs.inputs["Roughness"].default_value = 0.31
    if name in ("FFC357", "BA6A39"):
        bs.inputs["Metallic"].default_value = 0.6
    return m


arm = b.data.armatures.new("Courier • articulated")
rig = b.data.objects.new("Breakwater", arm)
scene.collection.objects.link(rig)
b.context.view_layer.objects.active = rig
b.ops.object.mode_set(mode="EDIT")
bones = arm.edit_bones


def bone(name, start, end, parent=None, ctrl=False):
    j = bones.new(name)
    j.head = start
    j.tail = end
    if parent:
        j.parent = bones[parent]
    j.use_deform = not ctrl


bone("Root", (0, 0, 2.45), (0, 0, 3))
bone("Waist", (0, 0, 3), (0, 0, 4.37), "Root")
bone("Neck", (0, 0, 4.37), (0, 0, 5.48), "Waist")
for side, s in [("Right", 1), ("Left", -1)]:
    x = 1.37 * s
    bone(side + "Shoulder", (x, 0, 4.09), (x, 0, 3.17), "Waist")
    bone(side + "Elbow", (x, 0, 3.17), (x, 0, 2.38), side + "Shoulder")
    bone(side + "Wrist", (x, 0, 2.38), (x, 0, 1.99), side + "Elbow")
    x = 0.49 * s
    bone(side + "Hip", (x, 0, 2.45), (x, 0.07, 1.41), "Root")
    bone(side + "Knee", (x, 0.07, 1.41), (x, 0, 0.37), side + "Hip")
    bone(side + "Ankle", (x, 0, 0.37), (x, 0.55, 0.37), side + "Knee")
    bone(side + "Sole", (x, 0, 0.37), (x, 0.55, 0.37), ctrl=True)
b.ops.object.mode_set(mode="POSE")
P = rig.pose.bones
for j in P:
    j.rotation_mode = "XYZ"
for side in ("Left", "Right"):
    j = P[side + "Knee"]
    con = j.constraints.new("IK")
    con.name = "Heel lock"
    con.target = rig
    con.subtarget = side + "Sole"
    con.chain_count = 2
    con.use_stretch = False
    j.lock_ik_y = j.lock_ik_z = True
    P[side + "Hip"].rotation_euler.x = rad(19)
    j.rotation_euler.x = rad(-38)
    con = P[side + "Ankle"].constraints.new("COPY_ROTATION")
    con.target = rig
    con.subtarget = side + "Sole"
b.ops.object.mode_set(mode="OBJECT")
navy, blue, gold, ice, glow = "142044", "078598", "FFC357", "E1F6FF", "62FFF4"


def panel(name, loc, size, color, bevel=0.08, angle=0):
    b.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = b.context.object
    obj.name = name + " • " + color
    obj.dimensions = size
    b.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.rotation_euler.y = angle
    obj.data.materials.append(mat(color))
    mod = obj.modifiers.new("Machined edge", "BEVEL")
    mod.width = bevel
    mod.segments = 2
    mx = obj.matrix_world.copy()
    mx = Matrix.Translation(V(loc)) @ Matrix.Rotation(angle, 4, "Y")
    obj.parent = rig
    obj.parent_type = "BONE"
    obj.parent_bone = name
    obj.matrix_world = mx
    b.context.view_layer.update()


panel("Root", (0, 0, 2.65), (1.72, 0.88, 0.64), navy)
panel("Root", (0, 0, 2.84), (1.79, 0.95, 0.22), gold)
panel("Waist", (0, 0, 3.62), (1.92, 1, 1.36), blue, 0.18)
panel("Waist", (0, 0.53, 3.68), (0.56, 0.14, 0.56), gold, 0.05, 0.785)
panel("Waist", (0, 0.62, 3.68), (0.36, 0.08, 0.36), glow, 0.04, 0.785)
panel("Waist", (0, 0, 4.23), (1.71, 1.07, 0.31), "FF6748")
panel("Neck", (0, 0, 4.95), (1.27, 1.14, 1.2), ice, 0.24)
panel("Neck", (0, 0.46, 4.91), (1.19, 0.36, 0.57), navy, 0.12)
for side, s in [("Right", 1), ("Left", -1)]:
    panel("Neck", (0.28 * s, 0.651, 4.91), (0.13, 0.04, 0.26), glow, 0.018, 0.14 * s)
    for j, x, y, z, w, d, h, m in [
        ("Hip", 0.49, 0, 1.95, 0.84, 0.81, 1.05, navy),
        ("Knee", 0.49, 0, 0.92, 0.76, 0.76, 1.05, blue),
        ("Knee", 0.49, 0, 1.33, 0.84, 0.86, 0.23, gold),
        ("Ankle", 0.49, 0.16, 0.26, 0.81, 1.14, 0.51, navy),
        ("Shoulder", 1.37, 0, 3.74, 0.74, 0.84, 0.9, ice),
        ("Shoulder", 1.37, 0, 4.05, 0.87, 0.95, 0.4, blue),
        ("Elbow", 1.37, 0, 2.8, 0.71, 0.76, 0.79, navy),
        ("Elbow", 1.37, 0, 2.54, 0.76, 0.8, 0.21, gold),
        ("Wrist", 1.37, 0, 2.19, 0.65, 0.62, 0.48, ice),
    ]:
        panel(side + j, (s * x, y, z), (w, d, h), m)


def key(name, f, angles, delta=None):
    j = P[name]
    rest = j.bone.matrix_local.to_3x3()
    # Author in anatomical axes. Blender forward +Y, right +X, up +Z.
    q = rest.transposed() @ Euler(tuple(map(rad, angles)), "XYZ").to_matrix() @ rest
    j.rotation_euler = q.to_euler("XYZ", j.rotation_euler)
    j.keyframe_insert("rotation_euler", frame=f, group=name)
    if delta is not None:
        j.location = rest.transposed() @ V(delta)
        j.keyframe_insert("location", frame=f, group=name)


def start(at, name, length, marks):
    scene.timeline_markers.new("clip/" + name, frame=at)
    for label, frame in marks.items():
        scene.timeline_markers.new(name + "/" + label, frame=at + frame)
    scene.timeline_markers.new(name + "/End", frame=at + length)


# Hip offset, compression, bow, twist, side lean, sword reach, fan, bend, wrist, balancing arm.
ready = (0, 0, 0.10, 7, -12, 1, 12, -24, 24, -9, 20, 16, 42)


def pose(f, a, feet=None):
    x, y, d, bow, yaw, tilt, lift, fan, bend, wrist, off, spread, curl = a
    if feet:
        basis = Euler(
            tuple(map(rad, (-bow * 0.27, tilt * 0.42, yaw * 0.32))), "XYZ"
        ).to_matrix()
        for i, s in enumerate((1, -1)):
            dx, dy, dz, *_ = feet[i]
            offset = basis @ V((s * 0.49, 0, 0))
            horizontal = (x + offset.x - s * 0.49 - dx) ** 2 + (y + offset.y - dy) ** 2
            d = max(d, 2.08 + offset.z - dz - (2.065**2 - horizontal) ** 0.5)
    key("Root", f, (-bow * 0.27, tilt * 0.42, yaw * 0.32), (x, y, -d))
    key("Waist", f, (-bow * 0.73, tilt * 0.58, yaw * 0.68))
    key("Neck", f, (bow * 0.72, -tilt * 0.63, -yaw * 0.76))
    key("RightShoulder", f, (lift, min(fan, 0) * 0.54, fan))
    key("RightElbow", f, (bend, 0, 0))
    key("RightWrist", f, (wrist, fan * 0.15, -fan * 0.12))
    key("LeftShoulder", f, (off, spread * 0.69, spread))
    key("LeftElbow", f, (curl, 0, 0))
    key("LeftWrist", f, (-curl * 0.23, 0, 0))
    for i, (side, s) in enumerate([("Right", 1), ("Left", -1)]):
        dx, dy, dz, heel, turn = (
            feet[i] if feet else (0.12 * s, -0.26 * s, 0, 0, -8 * s)
        )
        key(side + "Sole", f, (heel, 0, turn), (dx, dy, dz))


def action(at, name, length, hit, release, keys):
    start(at, name, length, {"Open": hit, "Release": release, "Set": keys[0][0]})
    pose(at, ready)
    for frame, *values in keys:
        pose(at + frame, values)
    pose(at + length, ready)


action(
    10,
    "Slash1",
    47,
    14,
    32,
    [
        (8, 0.16, -0.17, 0.33, 14, -49, -9, 48, -52, 58, 9, 44, -12, 63),
        (12, 0.05, -0.04, 0.28, 11, -27, -5, 62, -44, 32, 17, 47, -3, 59),
        (16, -0.09, 0.24, 0.31, 22, 13, 7, 100, -4, 8, -7, -4, 27, 36),
        (20, -0.15, 0.31, 0.36, 26, 42, 10, 69, 33, 12, -26, -39, 34, 18),
        (26, -0.16, 0.26, 0.33, 24, 53, 14, 42, 41, 23, -33, -47, 32, 23),
        (35, -0.08, 0.08, 0.2, 15, 21, 5, 32, 19, 38, -17, 0, 24, 32),
    ],
)
action(
    70,
    "Slash2",
    47,
    14,
    32,
    [
        (7, -0.13, 0.07, 0.41, 28, 37, 13, 31, 38, 68, -28, -24, 36, 25),
        (12, -0.11, 0.13, 0.38, 28, 29, 10, 40, 36, 49, -26, -19, 26, 30),
        (16, 0.07, 0.19, 0.24, 9, -9, 1, 83, 10, 17, -8, 9, 18, 48),
        (21, 0.15, 0.02, 0.14, -7, -42, -11, 117, -36, 16, 6, 41, 9, 62),
        (28, 0.14, -0.08, 0.15, -6, -53, -14, 123, -52, 34, 16, 57, -8, 66),
        (37, 0.08, -0.09, 0.18, 1, -28, -6, 69, -33, 39, 0, 42, 0, 56),
    ],
)
action(
    130,
    "Slash3",
    47,
    14,
    32,
    [
        (6, 0.12, -0.16, 0.29, 4, -32, -9, 106, -27, 68, 11, 41, 10, 68),
        (10, 0.03, -0.18, 0.12, -21, -14, -4, 159, -5, 36, 24, 87, -11, 32),
        (13, -0.01, 0.06, 0.14, -3, 0, 0, 147, 8, 18, 12, 56, 6, 22),
        (17, -0.08, 0.34, 0.46, 37, 16, 8, 82, 11, 6, -8, -21, 32, 13),
        (21, -0.1, 0.36, 0.57, 43, 24, 9, 51, 14, 9, -22, -49, 42, 19),
        (29, -0.09, 0.26, 0.49, 39, 18, 7, 45, 16, 18, -16, -35, 38, 26),
        (38, -0.04, 0.09, 0.26, 22, 4, 3, 36, 1, 29, -10, -2, 25, 44),
    ],
)
action(
    190,
    "Wave",
    130,
    32,
    116,
    [
        (12, 0.17, -0.16, 0.36, 21, -34, -9, 60, 21, 73, -25, 67, -19, 81),
        (25, 0.12, -0.27, 0.32, -9, -54, -14, 111, -45, 46, 7, 104, 26, 32),
        (30, 0.07, -0.16, 0.22, -15, -38, -8, 126, -37, 36, 19, 116, 28, 24),
        (35, -0.12, 0.28, 0.36, 25, 29, 5, 96, 10, 12, -14, -4, 45, 22),
        (41, -0.13, 0.38, 0.46, 32, 47, 10, 75, 27, 6, -26, -57, 48, 16),
        (57, -0.1, 0.24, 0.32, 21, 38, 8, 72, 26, 18, -19, -36, 43, 22),
        (87, 0, 0.09, 0.21, 17, 24, 2, 48, 14, 32, -12, -13, 25, 35),
        (112, 0.05, -0.03, 0.13, 7, -4, -2, 21, -13, 37, -8, 12, 15, 43),
    ],
)
action(
    340,
    "Dash",
    50,
    7,
    31,
    [
        (5, 0.11, -0.24, 0.51, 28, -29, -17, -21, -37, 45, -17, 61, 18, 79),
        (10, -0.01, 0.29, 0.37, 48, -16, -9, -45, -20, 8, -28, 92, -19, 81),
        (21, -0.12, 0.34, 0.31, 52, 8, 9, -48, -23, 9, -38, 98, -26, 62),
        (31, -0.17, 0.26, 0.5, 37, 26, 15, -19, -32, 18, -24, 75, -4, 55),
        (38, -0.11, 0.12, 0.32, 14, 8, 6, 23, -18, 33, -13, 31, 19, 39),
    ],
)
block = (0.08, -0.16, 0.32, 9, -33, -5, 34, 33, 65, 24, 57, -19, 68)
action(
    410,
    "Guard",
    99,
    0,
    87,
    [
        (5, *block),
        (13, 0.12, -0.24, 0.4, 15, -38, -8, 38, 35, 63, 19, 61, -17, 70),
        (35, *block),
        (62, 0.04, -0.12, 0.28, 8, -31, -3, 32, 32, 67, 21, 56, -18, 69),
        (87, *block),
    ],
)
action(
    530,
    "Parry",
    32,
    5,
    14,
    [
        (3, *block),
        (8, -0.07, 0.12, 0.19, -4, 29, 6, 79, -32, 34, 5, 26, 43, 47),
        (16, -0.06, 0.07, 0.22, 9, 38, 10, 66, -41, 26, -8, 8, 36, 39),
    ],
)
action(
    580,
    "Recoil",
    32,
    9,
    11,
    [
        (4, 0.04, -0.05, 0.21, 12, -8, -7, 27, -22, 34, -7, 36, 7, 51),
        (9, 0.1, -0.28, 0.28, -27, 19, 6, -24, -52, 21, -23, -21, 43, 22),
        (17, 0.05, -0.23, 0.38, -14, 27, 9, -18, -43, 15, -28, -16, 39, 28),
    ],
)
for n, (name, ux, uy, span) in enumerate(
    [
        ("Run", 0, 1, 7.2),
        ("East", 1, 0, 5.4),
        ("West", -1, 0, 5.4),
        ("Back", 0, -1, 5.6),
        ("Walk", 0, 1, 3.5),
    ]
):
    at = 640 + n * 80
    start(at, name, 60, {"RightPlant": 0, "LeftPlant": 30})
    slow = name == "Walk"
    support = 26 if slow else 16
    for k in range(0, 61, 2):
        feet = []
        for side in (0, 30):
            t = (k + side) % 60
            u = max(0, (t - support) / (60 - support))
            stride = (
                span * (support / 2 - t) / 60
                if t <= support
                else -span * support / 120 * cos(pi * u)
                - (0.11 if slow else 0.27) * sin(2 * pi * u)
            )
            lift = (0.33 if slow else 0.78) * sin(pi * u) ** 2
            feet.append(
                (
                    ux * stride,
                    uy * stride,
                    lift,
                    -29 * sin(2 * pi * u) * sin(pi * u),
                    -6 * ux,
                )
            )
        a = 2 * pi * (k - 8) / 60
        swing = cos(a + 1.08) * (-1 if uy < 0 else 1)
        power = 0.42 if slow else 1
        pose(
            at + k,
            (
                0.09 * cos(a),
                0,
                0.165 + power * (0.117 * cos(2 * a) + 0.04),
                6 + power * (10 * uy + 2 * sin(2 * a)),
                12 * swing * power,
                9 * ux + 4 * cos(a),
                -7 - 27 * swing * power,
                -22,
                30 + 9 * swing,
                -16,
                6 + 42 * swing * power,
                18,
                44 + 18 * swing,
            ),
            feet,
        )
start(1050, "Idle", 240, {"Inhale": 100})
for t in range(0, 241, 20):
    v = sin(2 * pi * t / 240)
    pose(
        1050 + t,
        (
            0.045 * v,
            0,
            0.13 + 0.046 * v,
            7 + 2 * v,
            -12 + 3 * v,
            1 - 2 * v,
            12 + 3 * v,
            -24,
            24 - 2 * v,
            -9 + 3 * cos(2 * pi * t / 240),
            20 - 3 * v,
            16,
            42 + 3 * v,
        ),
    )
act = rig.animation_data.action
act.name = "Surf • edit between labelled markers"
for fc in act.layers[0].strips[0].channelbags[0].fcurves:
    for k in fc.keyframe_points:
        k.interpolation = "BEZIER"
        k.handle_left_type = k.handle_right_type = "AUTO_CLAMPED"
    fc.update()
scene.render.resolution_x = scene.render.resolution_y = 900
scene.frame_start = 10
scene.frame_end = 1290
scene.frame_set(26)
b.ops.object.camera_add(location=(6, 9, 5))
cam = b.context.object
scene.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = 7.7
cam.rotation_euler = (
    (V((0, 0, 2.65)) - cam.location).to_track_quat("-Z", "Y").to_euler()
)
b.ops.object.select_all(action="DESELECT")
rig.select_set(True)
b.context.view_layer.objects.active = rig
arm.display_type = "OCTAHEDRAL"
b.context.preferences.filepaths.save_version = 0
b.ops.wm.save_as_mainfile(filepath=str(here / "Breakwater.blend"), compress=True)
