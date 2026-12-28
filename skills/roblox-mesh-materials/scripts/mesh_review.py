"""Inspect one local scene and optionally re-import a trusted static GLB. Blender 5.2."""
import argparse
import json
import math
import sys
from collections import Counter
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def components(mesh, points, label, epsilon):
    """Face islands sharing positions. Return a bounding sphere and a surface BVH per island."""
    faces = [tuple(p.vertices) for p in mesh.polygons]
    incident = [set() for _ in points]
    for i, face in enumerate(faces):
        for v in face:
            incident[v].add(i)
    left = set(range(len(faces)))
    while left:
        todo = [left.pop()]
        ids, shell = {}, []
        while todo:
            face = faces[todo.pop()]
            for v in face:
                ids.setdefault(v, len(ids))
                more = incident[v] & left
                todo.extend(more)
                left.difference_update(more)
            shell.append([ids[v] for v in face])
        coords = [points[i] for i in ids]
        center = sum(coords, Vector()) / len(coords)
        radius = max((p - center).length for p in coords)
        yield label, center, radius, BVHTree.FromPolygons(coords, shell, epsilon=epsilon)


def clusters(shells, epsilon):
    """Candidate surface contact only. Skip distant pairs using a sweep in world X."""
    shells.sort(key=lambda s: s[1].x - s[2])
    parent = list(range(len(shells)))

    def find(i):
        while i != parent[i]:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for i, (_, center, radius, tree) in enumerate(shells):
        for j in range(i + 1, len(shells)):
            _, other, size, bvh = shells[j]
            reach = radius + size + 2 * epsilon
            if other.x - center.x > reach:
                break
            if (other - center).length <= reach and find(i) != find(j) and tree.overlap(bvh):
                parent[find(i)] = find(j)
    groups = {}
    for i, (name, center, _, _) in enumerate(shells):
        entry = groups.setdefault(find(i), {"shells": 0, "members": Counter(), "sample": list(center)})
        entry["shells"] += 1
        entry["members"][name] += 1
    return sorted(groups.values(), key=lambda g: -g["shells"])


def inspect(objects, epsilon=None):
    graph = bpy.context.evaluated_depsgraph_get()
    points, rows, shells = [], [], []
    for obj in sorted(objects, key=lambda o: o.name):
        ev = obj.evaluated_get(graph)
        m = ev.to_mesh(preserve_all_data_layers=True, depsgraph=graph)
        bm = bmesh.new()
        try:
            world = [ev.matrix_world @ v.co for v in m.vertices]
            if not m.polygons or any(not math.isfinite(n) for p in world for n in p):
                raise ValueError("Empty or non-finite geometry in " + obj.name)
            points.extend(world)
            m.calc_loop_triangles()
            bm.from_mesh(m)
            uv = m.uv_layers.active
            flat = zero_uv = 0
            counts = Counter()
            for tri in m.loop_triangles:
                a, b, c = (world[i] for i in tri.vertices)
                flat += (b - a).cross(c - a).length_squared == 0
                if uv:
                    x, y, z = (uv.data[i].uv for i in tri.loops)
                    zero_uv += abs((y - x).cross(z - x)) < 1e-12
                slot = ev.material_slots[tri.material_index] if tri.material_index < len(ev.material_slots) else None
                counts[slot.name if slot and slot.material else "(none)"] += 1
            rows.append(dict(name=obj.name, parent=obj.parent.name if obj.parent else None,
                             pivot=list(ev.matrix_world.translation), mirrored=ev.matrix_world.determinant() < 0,
                             vertices=len(m.vertices), faces=len(m.polygons), triangles=len(m.loop_triangles),
                             material_triangles=counts, uv_sets=len(m.uv_layers), collapsed_uv=zero_uv,
                             degenerate=flat, bad_edges=sum(not e.is_manifold or not e.is_contiguous for e in bm.edges),
                             loose_vertices=sum(not v.link_faces for v in bm.verts)))
            if epsilon is not None:
                shells.extend(components(m, world, obj.name, epsilon))
        finally:
            bm.free()
            ev.to_mesh_clear()
    if not rows:
        raise ValueError("Selection contains no meshes")
    totals = {k: sum(r[k] for r in rows) for k in
              ("vertices", "faces", "triangles", "bad_edges", "degenerate", "collapsed_uv", "loose_vertices")}
    totals["largest_mesh"] = max(r["triangles"] for r in rows)
    totals["objects"] = len(rows)
    totals["missing_uv"] = sum(not r["uv_sets"] for r in rows)
    images = [dict(name=i.name, size=list(i.size), packed=bool(i.packed_file))
              for i in bpy.data.images if i.type == "IMAGE"]
    result = dict(totals=totals, objects=rows, scene_images=images,
                  bounds=[[fn(p[i] for p in points) for i in range(3)] for fn in (min, max)])
    if epsilon is not None:
        result["contacts"] = clusters(shells, epsilon)
    return result


def wire(objects, path):
    """Render evaluated triangle edges from the active camera in a separate temporary scene."""
    scene = bpy.context.scene
    if not scene.camera:
        raise ValueError("Set a review camera before requesting --wire")
    graph = bpy.context.evaluated_depsgraph_get()
    tmp = bpy.data.scenes.new("Triangle inspection")
    tmp.render.engine = "CYCLES"
    tmp.cycles.samples = 2
    tmp.cycles.use_denoising = False
    tmp.render.resolution_x = 1400
    tmp.render.resolution_y = round(1400 * scene.render.resolution_y / scene.render.resolution_x)
    tmp.render.resolution_percentage = 100
    tmp.render.pixel_aspect_x = scene.render.pixel_aspect_x
    tmp.render.pixel_aspect_y = scene.render.pixel_aspect_y
    tmp.render.film_transparent = True
    tmp.view_settings.view_transform = "Standard"
    cam = scene.camera.evaluated_get(graph)
    tmp.camera = bpy.data.objects.new("Inspection", cam.data.copy())
    tmp.collection.objects.link(tmp.camera)
    tmp.camera.matrix_world = cam.matrix_world.copy()
    mat = bpy.data.materials.new("Triangle edges")
    mat.use_nodes = True
    tree = mat.node_tree
    tree.nodes.clear()
    node = tree.nodes.new
    connect = tree.links.new
    edges = node("ShaderNodeWireframe")
    edges.use_pixel_size = True
    edges.inputs[0].default_value = 1.15
    ramp = node("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (.66, .8, .89, 1)
    ramp.color_ramp.elements[1].color = (.007, .016, .035, 1)
    emit = node("ShaderNodeEmission")
    connect(edges.outputs[0], ramp.inputs[0])
    connect(ramp.outputs[0], emit.inputs[0])
    connect(emit.outputs[0], node("ShaderNodeOutputMaterial").inputs[0])
    for src in objects:
        ev = src.evaluated_get(graph)
        data = bpy.data.meshes.new_from_object(ev, depsgraph=graph)
        data.materials.clear()
        data.materials.append(mat)
        for p in data.polygons:
            p.material_index = 0
        obj = bpy.data.objects.new("Review", data)
        tmp.collection.objects.link(obj)
        obj.matrix_world = ev.matrix_world.copy()
    if tmp.camera.data.type == "ORTHO":
        # A second pose may extend beyond the saved hero camera. Fit the inspection copy.
        tmp.camera.data.shift_x = tmp.camera.data.shift_y = 0
        inverse = tmp.camera.matrix_world.inverted()
        coords = [inverse @ obj.matrix_world @ v.co for obj in tmp.objects
                  if obj.type == "MESH" for v in obj.data.vertices]
        low, high = [Vector([fn(p[i] for p in coords) for i in range(3)]) for fn in (min, max)]
        center = (low + high) / 2
        center.z = 0
        tmp.camera.location += tmp.camera.matrix_world.to_3x3() @ center
        frame = tmp.camera.data.view_frame(scene=tmp)
        factor = max((high[i] - low[i]) / (2 * abs(frame[0][i])) for i in range(2))
        tmp.camera.data.ortho_scale *= max(.001, factor * 1.1)
    tmp.render.image_settings.file_format = "PNG"
    tmp.render.image_settings.color_mode = "RGBA"
    tmp.render.filepath = str(path)
    bpy.ops.render.render(scene=tmp.name, write_still=True)


def main():
    if not bpy.app.background or not bpy.data.filepath:
        raise RuntimeError("Run in a fresh background process with a saved source file")
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--root", help="Only this object and its descendants")
    parser.add_argument("--exclude", action="append", default=[], help="Collection and children")
    parser.add_argument("--frames", type=int, nargs="+")
    parser.add_argument("--contacts", type=float, help="Surface tolerance in world units")
    parser.add_argument("--wire", action="store_true")
    parser.add_argument("--glb", type=Path)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
    if args.contacts is not None and (args.contacts < 0 or not math.isfinite(args.contacts)):
        parser.error("Use a non-negative finite tolerance")
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    scene = bpy.context.scene
    chosen = set(scene.objects)
    if args.root:
        root = scene.objects[args.root]
        chosen.intersection_update([root, *root.children_recursive])
    for name in args.exclude:
        chosen.difference_update(bpy.data.collections[name].all_objects)
    objects = [o for o in chosen if o.type == "MESH"]
    frames = args.frames or [scene.frame_current]
    report = {"source": {}, "comparison_frame": frames[0], "epsilon": args.contacts}
    for frame in frames:
        scene.frame_set(frame)
        record = inspect(objects, args.contacts)
        report["source"][frame] = record
        if args.wire:
            wire(objects, out / f"triangles-{frame}.png")
    mismatch = []
    if args.glb:
        path = args.glb.resolve(strict=True)
        if path.suffix.lower() != ".glb":
            parser.error("Expected a local GLB")
        bpy.ops.wm.read_factory_settings(use_empty=True)
        if "FINISHED" not in bpy.ops.import_scene.gltf(filepath=str(path), merge_vertices=False):
            raise RuntimeError("GLB import failed")
        actual = inspect([o for o in bpy.context.scene.objects if o.type == "MESH"])
        report["reimport"] = actual
        expected = report["source"][frames[0]]
        if actual["totals"]["triangles"] != expected["totals"]["triangles"]:
            mismatch.append("triangles")
        if any(not math.isclose(x, y, abs_tol=1e-5, rel_tol=1e-5)
               for a, b in zip(actual["bounds"], expected["bounds"]) for x, y in zip(a, b)):
            mismatch.append("bounds")
        if not expected["totals"]["missing_uv"] and actual["totals"]["missing_uv"]:
            mismatch.append("missing UVs")
    report["mismatch"] = mismatch
    (out / "review.json").write_text(json.dumps(report, indent=2, allow_nan=False), encoding="utf8")
    if mismatch:
        raise ValueError("Check static round trip: " + ", ".join(mismatch))


if __name__ == "__main__":
    main()
