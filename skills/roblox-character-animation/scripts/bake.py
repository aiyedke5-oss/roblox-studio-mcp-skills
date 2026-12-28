"""Bake evaluated joint frames. No Roblox assets, credentials or uploads."""

import bpy as b
from mathutils import Matrix, Vector as V
from pathlib import Path
import json, struct, base64, sys

if not b.app.background or not b.data.filepath:
    raise RuntimeError("Open a saved rig in background mode")
s = b.context.scene
assert s.render.fps == 100 and s.render.fps_base == 1
rig = b.data.objects["Breakwater"]
out = Path(b.data.filepath).parent
P = rig.pose.bones
slots = [j.name for j in P if j.bone.use_deform]
conv = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))


def sample():
    root = P["Root"]
    pos = conv @ (root.head - root.bone.head_local)
    data = list(pos)
    for name in slots:
        j = P[name]
        m = j.matrix @ j.bone.matrix_local.inverted()
        if j.parent:
            m = j.parent.bone.matrix_local @ j.parent.matrix.inverted() @ m
        q = (conv @ m.to_3x3() @ conv.transposed()).to_quaternion().normalized()
        data.extend((q.x, q.y, q.z, q.w))
    return struct.pack("<" + "h" * len(data), *(round(x * 30000) for x in data))


clips = {}
for mark in s.timeline_markers:
    if not mark.name.startswith("clip/"):
        continue
    name = mark.name[5:]
    events = {
        m.name.split("/")[1]: m.frame - mark.frame
        for m in s.timeline_markers
        if m.name.startswith(name + "/")
    }
    end = events["End"]
    frames = sorted(set(range(0, end, 2)) | set(events.values()))
    raw = bytearray()
    plant = []
    for f in frames:
        s.frame_set(mark.frame + f)
        raw.extend(sample())
        dis = [
            (P[side + "Ankle"].head - P[side + "Sole"].head).length
            for side in ("Right", "Left")
        ]
        plant.append(max(dis))
    stride = 2 * (3 + 4 * len(slots))
    assert max(plant) < 0.002, (name, max(plant))
    if "Open" not in events:
        assert raw[:stride] == raw[-stride:], name
    clips[name] = dict(
        events=events, frames=frames, blob=base64.b64encode(raw).decode()
    )
    print(name, len(frames), "sole target error max", round(max(plant), 4))
payload = json.dumps(dict(slots=slots, clips=clips), separators=(",", ":"))
with (out / "Breakwater.luau").open("x", encoding="utf8", newline="\n") as dst:
    dst.write("return [=[" + payload + "]=]\n")
if "--review" in sys.argv:
    dest = Path(sys.argv[-1]).resolve()
    s.render.resolution_x = s.render.resolution_y = 360
    s.render.resolution_percentage = 100
    s.display.render_aa = "8"
    for i, (x, y, z) in enumerate([(0, 9, 3.6), (9, 0.1, 3.3), (-6, -9, 6)]):
        cam = s.camera
        cam.location = (x, y, z)
        cam.data.ortho_scale = 7
        cam.rotation_euler = (
            (V((0, 0, 2.7)) - cam.location).to_track_quat("-Z", "Y").to_euler()
        )
        for k, f in enumerate([18, 26, 35, 86, 140, 149, 200, 355, 640, 655, 665, 690]):
            s.frame_set(f)
            s.render.filepath = str(dest / f"m{i * 12 + k:02}.png")
            b.ops.render.render(write_still=True)
