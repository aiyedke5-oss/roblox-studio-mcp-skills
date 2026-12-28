"""Extract an editable hero prop and bake a portable colour/ORM pair in Blender 5.2."""

from pathlib import Path

import bpy as b
from mathutils import Vector

if not b.app.background or not b.data.filepath:
    raise RuntimeError("Open a copy of Regent.blend in background mode")
out = Path(b.data.filepath).parent
for file in ("Riptide.blend", "Riptide_Color.png", "Riptide_ORM.png"):
    if (out / file).exists():
        raise FileExistsError(file)
scene = b.context.scene
if "Midnight leather" not in scene.objects:
    raise ValueError("Expected the sabre study")
origin = scene.objects["Midnight leather"].location.copy()
pieces = [
    o
    for o in scene.objects
    if o.type == "MESH" and (o.location - origin).length < 0.0001
]
assert len(pieces) >= 15
for ob in list(scene.objects):
    if ob.type == "MESH" and ob not in pieces:
        b.data.objects.remove(ob, do_unlink=True)
b.ops.object.select_all(action="DESELECT")
for ob in pieces:
    ob.location = (0, 0, 0)
    ob.hide_render = False
    ob.select_set(True)
b.context.view_layer.objects.active = pieces[0]
# Keep the separated source pieces. Join only a UV/transport copy.
b.ops.object.duplicate()
b.ops.object.join()
prop = b.context.object
prop.name = "Riptide | packed UVs"
source = b.data.collections.new("01 | Editable components")
scene.collection.children.link(source)
for ob in pieces:
    source.objects.link(ob)
    scene.collection.objects.unlink(ob)
source.hide_render = source.hide_viewport = True
b.ops.object.mode_set(mode="EDIT")
b.ops.mesh.select_all(action="SELECT")
b.ops.uv.smart_project(island_margin=0.004, scale_to_bounds=True)
b.ops.object.mode_set(mode="OBJECT")
scene.render.engine = "CYCLES"
scene.cycles.samples = 1
scene.render.bake.margin = 3
scene.render.bake.use_clear = True
maps = []
for suffix in ("Color", "ORM"):
    img = b.data.images.new("Riptide_" + suffix, width=1024, height=1024, alpha=False)
    if suffix == "ORM":
        img.colorspace_settings.name = "Non-Color"
    for mat in set(prop.data.materials):
        nodes = mat.node_tree.nodes
        bsdf = nodes.get("Principled BSDF")
        color = bsdf.inputs["Base Color"].default_value
        orm = (
            1,
            bsdf.inputs["Roughness"].default_value,
            bsdf.inputs["Metallic"].default_value,
            1,
        )
        emit = nodes.new("ShaderNodeEmission")
        emit.inputs[0].default_value = color if suffix == "Color" else orm
        mat.node_tree.links.new(emit.outputs[0], nodes.get("Material Output").inputs[0])
        target = nodes.new("ShaderNodeTexImage")
        target.image = img
        nodes.active = target
    b.ops.object.bake(type="EMIT")
    img.file_format = "PNG"
    img.filepath_raw = str(out / (img.name + ".png"))
    img.save()
    img.pack()
    maps.append(img)
    for mat in set(prop.data.materials):
        nodes = mat.node_tree.nodes
        mat.node_tree.links.new(
            nodes.get("Principled BSDF").outputs[0],
            nodes.get("Material Output").inputs[0],
        )
        for node in list(nodes):
            if node.type in ("TEX_IMAGE", "EMISSION"):
                nodes.remove(node)
# Single material for interchange. Red is unoccluded, green roughness, blue metal.
mat = b.data.materials.new("Riptide | painted steel")
mat.use_nodes = True
nodes, links = mat.node_tree.nodes, mat.node_tree.links
bsdf = nodes.get("Principled BSDF")
for index, img in enumerate(maps):
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.location = (-720, 260 - index * 340)
    if index == 0:
        links.new(tex.outputs[0], bsdf.inputs["Base Color"])
    else:
        split = nodes.new("ShaderNodeSeparateColor")
        split.location = (-370, -120)
        links.new(tex.outputs[0], split.inputs[0])
        links.new(split.outputs[1], bsdf.inputs["Roughness"])
        links.new(split.outputs[2], bsdf.inputs["Metallic"])
prop.data.materials.clear()
prop.data.materials.append(mat)
# A non-destructive modifier for checking the effect of soft normals on the rolled hilt.
graph = b.data.node_groups.new("Riptide | finish", "GeometryNodeTree")
graph.interface.new_socket(
    name="Geometry", in_out="INPUT", socket_type="NodeSocketGeometry"
)
graph.interface.new_socket(
    name="Geometry", in_out="OUTPUT", socket_type="NodeSocketGeometry"
)
src = graph.nodes.new("NodeGroupInput")
dst = graph.nodes.new("NodeGroupOutput")
smooth = graph.nodes.new("GeometryNodeSetShadeSmooth")
src.location = (-440, 40)
dst.location = (280, 40)
graph.links.new(src.outputs[0], smooth.inputs[0])
graph.links.new(smooth.outputs[0], dst.inputs[0])
modifier = prop.modifiers.new("Compare smooth normals", "NODES")
modifier.node_group = graph
modifier.show_viewport = modifier.show_render = False
cam = scene.camera
cam.location = (1.6, 10, 3.3)
cam.rotation_euler = (
    (Vector((0, 0, 1.96)) - cam.location).to_track_quat("-Z", "Y").to_euler()
)
cam.data.ortho_scale = 9.65
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.color_type = "TEXTURE"
nodes.active = next(n for n in nodes if n.type == "TEX_IMAGE" and n.image == maps[0])
for area in b.context.screen.areas:
    if area.type == "VIEW_3D":
        area.spaces.active.shading.color_type = "TEXTURE"
        area.spaces.active.region_3d.view_perspective = "CAMERA"
scene.render.filepath = str(out / "Riptide.png")
b.ops.wm.save_as_mainfile(filepath=str(out / "Riptide.blend"), compress=True)
b.ops.render.render(write_still=True)
