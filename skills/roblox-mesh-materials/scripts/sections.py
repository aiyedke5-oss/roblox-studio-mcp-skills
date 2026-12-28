"""Reusable local-space geometry. The plan and UV functions also work outside Blender."""
from math import cos, isfinite, pi, sin


def ellipse(z, rx, ry, sides, exponent=1.0, offset=0.0):
    """Counterclockwise XY section. Exponents below one square the silhouette."""
    if sides < 3 or min(rx, ry, exponent) <= 0:
        raise ValueError("Use positive radii, exponent and at least three sides")

    def signed(x):
        return 0.0 if abs(x) < 1e-14 else (-1 if x < 0 else 1) * abs(x) ** exponent

    return [(rx * signed(cos(t)), ry * signed(sin(t)), z)
            for t in (offset + 2 * pi * i / sides for i in range(sides))]


def rectangle(z, width, depth, corner=0):
    x, y, c = width / 2, depth / 2, corner
    if not 0 <= c < min(x, y):
        raise ValueError("Corner would collapse the rim")
    if c == 0:
        return [(-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)]
    return [(-x+c, -y, z), (x-c, -y, z), (x, -y+c, z), (x, y-c, z),
            (x-c, y, z), (-x+c, y, z), (-x, y-c, z), (-x, -y+c, z)]


def tile_uv(index, uv, grid, pixels, gutter):
    """Map normalized corner coordinates into a square cell with a pixel inset."""
    if not 0 <= index < grid * grid or grid < 1 or not 0 <= 2 * gutter < pixels:
        raise ValueError("Invalid cell or gutter")
    if len(uv) != 2 or not all(0 <= n <= 1 for n in uv):
        raise ValueError("Corner outside tile")
    return tuple((cell + (gutter + t * (pixels - 2 * gutter)) / pixels) / grid
                 for t, cell in zip(uv, (index % grid, index // grid)))


class Batch:
    """Accumulate independent solids sharing one pivot. No welding or global scene reset."""
    def __init__(self):
        self.vertices = []
        self.faces = []
        self.tags = []

    def loft(self, rings, tag=0, *, loop=False, caps=None):
        """Supply consistent ring order. A closed profile loops to its first ring without caps."""
        rows = [[tuple(p) for p in ring] for ring in rings]
        n = len(rows[0]) if rows else 0
        if len(rows) < (3 if loop else 2) or n < 3 or any(len(r) != n for r in rows):
            raise ValueError("Need aligned rings of equal size")
        if caps is not None and (loop or len(caps) != 2):
            raise ValueError("Use two cap labels for a solid, none for a loop")
        for ring in rows:
            if len(set(ring)) != n or any(len(p) != 3 or not all(map(isfinite, p)) for p in ring):
                raise ValueError("Invalid or repeated ring point")
        start = len(self.vertices)
        faces, tags = [], []
        for j in range(len(rows) if loop else len(rows) - 1):
            k = (j + 1) % len(rows)
            for i in range(n):
                h = (i + 1) % n
                if rows[j][i] == rows[k][i]:
                    raise ValueError("Zero-length rail")
                faces.append(tuple(start + r*n + c for r, c in ((j, i), (j, h), (k, h), (k, i))))
                tags.append(tag(j, i) if callable(tag) else tag)
        if not loop:
            end = start + (len(rows) - 1)*n
            faces.extend([tuple(reversed(range(start, start+n))), tuple(range(end, end+n))])
            tags.extend(caps if caps is not None else (tags[0], tags[-1]))
        self.vertices.extend(p for ring in rows for p in ring)
        self.faces.extend(faces)
        self.tags.extend(tags)

    def build(self, name, collection, *, parent=None, material=None, atlas=None, smooth=False):
        """Create a closed Blender mesh. Optional atlas tuple is (grid, cell pixels, gutter)."""
        import bpy
        import bmesh

        if not self.faces:
            raise ValueError("Empty batch")
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        try:
            mesh.from_pydata(self.vertices, [], self.faces)
            mesh.update()
            if mesh.validate():
                raise ValueError("Mesh needed repairs")
            if material:
                mesh.materials.append(material)
            if atlas:
                uv = mesh.uv_layers.new(name="Tiles")
                for face, tag in zip(mesh.polygons, self.tags):
                    axes = sorted(range(3), key=lambda a: abs(face.normal[a]))[:2]
                    xy = [tuple(self.vertices[i][a] for a in axes) for i in face.vertices]
                    low, high = [list(map(fn, zip(*xy))) for fn in (min, max)]
                    if any(a == b for a, b in zip(low, high)):
                        raise ValueError("Collapsed projection")
                    for idx, point in zip(face.loop_indices, xy):
                        local = [(p-a)/(b-a) for p, a, b in zip(point, low, high)]
                        uv.data[idx].uv = tile_uv(tag, local, *atlas)
            bm.from_mesh(mesh)
            bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
            if any(not e.is_manifold or not e.is_contiguous for e in bm.edges):
                raise ValueError("Check winding or open edges")
            for face in bm.faces:
                face.smooth = smooth
            bm.to_mesh(mesh)
            mesh.update()
            if any(t.area <= 0 for t in mesh.loop_triangles):
                raise ValueError("Degenerate triangle")
        except Exception:
            bpy.data.meshes.remove(mesh)
            raise
        finally:
            bm.free()
        obj = bpy.data.objects.new(name, mesh)
        collection.objects.link(obj)
        obj.parent = parent
        return obj


def painted_material(name, colors, layout, seed=220, grain=0.04, wear=0.0):
    """Small repeat palette. Supply sRGB triples in [0,1]. Return a packed base-color material."""
    import bpy
    import numpy as np

    grid, pixels, gutter = layout
    if not colors:
        raise ValueError("Empty palette")
    tile_uv(len(colors)-1, (0, 0), *layout)
    if pixels - 2*gutter < 2:
        raise ValueError("Too few interior texels")
    size = grid * pixels
    rgba = np.ones((size, size, 4), dtype=np.float32)
    rng = np.random.default_rng(seed)
    h = pixels - 2*gutter
    u, v = np.meshgrid(np.linspace(0, 1, h), np.linspace(0, 1, h))
    edge = np.minimum.reduce([u, v, 1-u, 1-v])
    for index, color in enumerate(colors):
        rgb = np.asarray(color)
        if rgb.shape != (3,) or not np.all((0 <= rgb) & (rgb <= 1)):
            raise ValueError("Expected sRGB triples")
        coarse = rng.normal(size=(7, 11))[(v*6.99).astype(int), (u*10.99).astype(int)]
        fine = rng.normal(size=u.shape)
        factor = 1 + grain*(coarse + .4*fine) + wear*(edge < .06)*(fine > .6)
        tile = np.clip(rgb * factor[:, :, None], 0, 1)
        row, col = divmod(index, grid)
        y, x = row*pixels, col*pixels
        rgba[y:y+pixels, x:x+pixels, :3] = np.pad(tile, ((gutter, gutter), (gutter, gutter), (0, 0)), mode="edge")
    image = bpy.data.images.new(name, width=size, height=size, alpha=False)
    image.pixels.foreach_set(rgba.ravel())
    image.update()
    image.pack()
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    tree = mat.node_tree
    tex = tree.nodes.new("ShaderNodeTexImage")
    tex.image = image
    shader = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    tex.location = (shader.location.x - 330, shader.location.y)
    tree.links.new(tex.outputs["Color"], shader.inputs["Base Color"])
    return mat
