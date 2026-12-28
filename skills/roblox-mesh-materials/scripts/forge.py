"""Build editable Regent, wave-edged sabre, shrine and crescent. Blender coordinates X,-Z,Y."""

import bpy as b, bmesh
from mathutils import Vector as V
from math import sin, cos, pi, tau
import sys, struct, json, base64
from pathlib import Path

if not b.app.background or b.data.filepath:
    raise RuntimeError("Run in a clean background process")
b.ops.wm.read_factory_settings(use_empty=True)
s = b.context.scene
if "--dest" not in sys.argv:
    raise ValueError("Supply -- --dest <working directory>")
folder = Path(sys.argv[sys.argv.index("--dest") + 1]).resolve()
folder.mkdir(exist_ok=True, parents=True)
if (folder / "Regent.blend").exists():
    raise FileExistsError(folder / "Regent.blend")
s.render.engine = "BLENDER_WORKBENCH"
s.display.shading.color_type = "MATERIAL"
s.display.shading.show_cavity = True
s.display.shading.cavity_type = "BOTH"
s.display.render_aa = "16"
s.world = b.data.worlds.new("Indigo")
s.world.color = (0.035, 0.062, 0.138)
s.view_settings.view_transform = "Standard"
s.render.resolution_x = 840
s.render.resolution_y = 600
s.render.resolution_percentage = 100
ink, mid, teal, sea, gold, amber, ivory, glow, pink, white = (
    "0D173C 233063 006485 0CABB5 FFB337 B4562C FFE9B3 57FFF4 FF3267 FFFFFF".split()
)


def material(c):
    if b.data.materials.get(c):
        return b.data.materials[c]
    m = b.data.materials.new(c)
    m.diffuse_color = (*(pow(int(c[i : i + 2], 16) / 255, 2.2) for i in (0, 2, 4)), 1)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = m.diffuse_color
    p.inputs["Roughness"].default_value = 0.31
    p.inputs["Metallic"].default_value = 0.62 if c in (amber, gold) else 0.13
    if c in (glow, pink):
        p.inputs["Emission Color"].default_value = m.diffuse_color
        p.inputs["Emission Strength"].default_value = 1.8
    return m


def xyz(p):
    return V((p[0], -p[2], p[1]))


assets = {}


def solid(name, rings, colors, edge=0):
    vs = [xyz(v) for row in rings for v in row]
    n = len(rings[0])
    m = len(rings)
    faces = [tuple(reversed(range(n)))]
    for i in range(m - 1):
        for j in range(n):
            a = i * n + j
            c = i * n + (j + 1) % n
            faces.append((a, c, c + n, a + n))
    faces.append(tuple(range((m - 1) * n, m * n)))
    me = b.data.meshes.new(name)
    me.from_pydata(vs, [], faces)
    me.update()
    for col in colors:
        me.materials.append(material(col))
    for p in me.polygons:
        p.material_index = (p.index - 1) % n % len(colors)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    if bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges)
    bm.to_mesh(me)
    bm.free()
    obj = b.data.objects.new(name, me)
    s.collection.objects.link(obj)
    assets.setdefault(group, []).append(obj)
    if edge:
        mod = obj.modifiers.new("Light catch", "BEVEL")
        mod.width = edge
        mod.segments = 1
        mod.limit_method = "ANGLE"
    return obj


def loft(name, rows, cols, axis="x", n=8, edge=0):
    def ring(x, y, z, w, h):
        pts = []
        for j in range(n):
            a = j * tau / n
            u = w * cos(a)
            v = h * sin(a)
            pts.append(
                (x, y + v, z + u)
                if axis == "x"
                else (x + u, y, z + v)
                if axis == "y"
                else (x + u, y + v, z)
            )
        return pts

    return solid(name, [ring(*p) for p in rows], cols, edge)


def plate(name, path, z, width, colors, edge=0.03):
    return solid(
        name, [[(x, y, z + q * width) for x, y in path] for q in (-1, 1)], colors, edge
    )


group = "Mantle"
loft(
    "Keel",
    [
        (0, -0.09, -4, 0.45, 0.3),
        (0, 0, -3.35, 2.01, 1.13),
        (0, 0.05, -2, 2.82, 1.52),
        (0, 0, 0, 2.73, 1.67),
        (0, 0.06, 2.18, 1.72, 1.13),
        (0, 0, 3.55, 0.47, 0.46),
    ],
    [
        teal,
        mid,
        ink,
        mid,
        mid,
        ink,
        mid,
        teal,
        mid,
        ivory,
        ivory,
        ivory,
        ivory,
        ivory,
        mid,
        teal,
    ],
    "z",
    16,
)
for side in (-1, 1):

    def along(name, points, colors, n=8):
        loft(name, [(x * side, y, z, w, h) for x, y, z, w, h in points], colors, "z", n)

    along(
        "Tusk",
        [
            (1.6, 0.8, -5.56, 0.034, 0.024),
            (2.18, 0.01, -4.77, 0.24, 0.26),
            (2.39, -0.49, -3.66, 0.55, 0.39),
            (2.17, -0.33, -2.42, 0.49, 0.57),
            (1.87, 0.05, -1.74, 0.35, 0.23),
        ],
        [gold, ivory, gold, amber, ink, teal, sea, gold],
    )
    along(
        "Orbital",
        [
            (0.54, 0.19, -3.92, 0.12, 0.06),
            (1.47, 0.38, -3.68, 0.93, 0.37),
            (1.81, 0.76, -3.18, 1.12, 0.58),
            (1.79, 0.85, -2.34, 0.88, 0.52),
            (1.19, 1.16, -1.24, 0.37, 0.28),
        ],
        [amber, gold, ivory, gold, ink, ink, mid, amber],
    )
    along(
        "Diadem",
        [
            (1.67, 0.71, -0.68, 0.78, 0.35),
            (2.06, 1.67, 0.24, 0.58, 0.52),
            (2.45, 2.57, 1.14, 0.32, 0.36),
            (2.58, 3.4, 2.09, 0.024, 0.026),
        ],
        [teal, gold, ivory, gold, amber, ink, teal, sea],
    )
    for j in range(3):
        z = -1.85 + j * 1.16
        along(
            "Gorget",
            [
                (0.66, 1.29, z - 0.65, 0.19, 0.08),
                (1.21, 1.43 - j * 0.1, z, 0.99, 0.29),
                (1.47, 1.42 - j * 0.13, z + 0.54, 0.85, 0.36),
                (1.97, 1.63 - j * 0.12, z + 1.47, 0.03, 0.024),
            ],
            [gold, sea, teal, mid, ink, mid, teal, gold],
        )
        along(
            "Gill",
            [
                (1.02, 1.68 - j * 0.1, z, 0.17, 0.045),
                (1.49, 1.81 - j * 0.13, z + 0.56, 0.28, 0.04),
                (1.86, 1.75 - j * 0.1, z + 1.04, 0.02, 0.02),
            ],
            [glow],
        )
    for j in range(4):
        x = side * (2.05 + j * 0.13)
        y = -0.18 + j * 0.13
        z = -2.86 + j * 0.38
        loft(
            "Pearl",
            [
                (x, y - 0.13, z, 0.08, 0.07),
                (x, y, z, 0.175, 0.17),
                (x, y + 0.15, z, 0.07, 0.07),
            ],
            [glow],
            "y",
            6,
        )
loft(
    "Crown",
    [
        (0, 0.4, -3.85, 0.1, 0.1),
        (0, 1.13, -3.43, 0.87, 0.89),
        (0, 1.36, -2.43, 1.35, 1.01),
        (0, 1.81, -0.84, 0.76, 0.63),
        (0, 2.34, 1, 0.42, 0.82),
        (0, 3.06, 2.46, 0.04, 0.02),
    ],
    [gold, ivory, gold, amber, teal, mid, mid, teal, amber, gold],
    "z",
    10,
)
loft(
    "Sigil",
    [
        (0, 1.19, -4.07, 0.12, 0.12),
        (0, 1.19, -3.86, 0.56, 0.72),
        (0, 1.19, -3.36, 0.67, 0.84),
    ],
    [glow, white, sea, glow],
    "z",
    4,
)
for side in [-1, 1]:
    for segment in range(2):
        group = ("Port" if side < 0 else "Starboard") + str(segment)

        def fin(name, pts, colors, n=8):
            loft(
                name, [(side * x, y, z, w, h) for x, y, z, w, h in pts], colors, "x", n
            )

        if not segment:
            points = [
                (-0.56, 0, 0.05, 3.21, 0.75),
                (0.82, 0.24, -0.24, 3.77, 0.79),
                (2.45, 0.37, -0.58, 3.46, 0.63),
                (4.32, 0.05, -0.89, 2.83, 0.4),
            ]
        else:
            points = [
                (-0.32, 0.04, -0.18, 2.91, 0.44),
                (1.73, -0.23, -0.33, 2.15, 0.35),
                (3.32, -0.34, -0.98, 1.29, 0.23),
                (5.1, 0.19, -2, 0.065, 0.045),
            ]
        fin("Sail", points, [mid, teal, sea, mid, ink, mid, teal, ink])
        fin(
            "Leading edge",
            [
                (x, y + 0.07, z - w, 0.19 + 0.19 * h, h * 0.65)
                for x, y, z, w, h in points
            ],
            [amber, gold, ivory, gold, amber, ink],
        )
        fin(
            "Inlay",
            [
                (x, y + h * 0.83, z - w * 0.38, 0.17, h * 0.18)
                for x, y, z, w, h in points
            ],
            [glow, glow, sea],
        )
        for j in range(4):
            x = 0.25 + j * 1.03
            y = (0.13 + 0.27 * sin(0.9 * x)) if not segment else -0.07 - 0.1 * x
            z = -x * 0.24 if not segment else -x * 0.23
            length = (4.65 - j * 0.38) if not segment else 3.27 - j * 0.82
            fin(
                "Scallop",
                [
                    (x - 0.56, y, z, 0.84, 0.32),
                    (x + 0.24, y + 0.09, z + length * 0.4, length * 0.48, 0.42),
                    (x + 0.76, y - 0.24, z + length, 0.06, 0.07),
                ],
                [mid, teal, mid, ink, gold, teal],
            )
            fin(
                "Star",
                [
                    (x - 0.26, y + 0.56, z, 0.04, 0.03),
                    (x + 0.17, y + 0.56, z, 0.54, 0.21),
                    (x + 0.5, y + 0.52, z, 0.03, 0.04),
                ],
                [gold if j % 2 else glow],
                4,
            )
group = "Blade"
# Riptide. Section curves from the flat icon, with a scalloped back, a polished
# double grind and three scrolls sunk into the blue fuller. +Y is guard to point.
navy, lapis, blue, ice, pearl, light, bronze, honey = (
    "092555 1047B4 118AF0 92F1FA E5FAFF FFF199 8C3E18 E58319".split()
)


def spline(ctrl, steps=4):
    # Cardinal tangents. Keep endpoints exactly at their original position.
    p = [V(v) for v in ctrl]
    for i in range(len(p) - 1):
        a, c = p[i : i + 2]
        b1 = (c - p[max(0, i - 1)]) * 0.5
        b2 = (p[min(len(p) - 1, i + 2)] - a) * 0.5
        for k in range(steps):
            t = k / steps
            yield (
                a
                + (c - a) * (3 - 2 * t) * t * t
                + b1 * t * (1 - t) ** 2
                - b2 * t * t * (1 - t)
            )
    yield p[-1]


def ribbon(name, points, depth, colors, n, flat=1):
    rings = []
    for k, (x, y, w) in enumerate(points):
        tangent = (
            points[min(len(points) - 1, k + 1)] - points[max(k - 1, 0)]
        ).xy.normalized()
        rings.append(
            [
                (
                    x - tangent.y * w * cos(j * tau / n),
                    y + tangent.x * w * cos(j * tau / n),
                    depth + flat * w * sin(j * tau / n),
                )
                for j in range(n)
            ]
        )
    return solid(name, rings, colors)


# Each row is (spine, height, cutting edge). The highlights follow the curved section.
curve = [
    (-0.20, 0.72, 0.22),
    (-0.31, 1.19, 0.31),
    (-0.37, 1.51, 0.40),
    (-0.22, 1.53, 0.41),
    (-0.14, 1.88, 0.51),
    (-0.19, 2.27, 0.57),
    (-0.34, 2.53, 0.59),
    (-0.44, 2.60, 0.59),
    (-0.33, 2.68, 0.59),
    (-0.26, 3.03, 0.58),
    (-0.32, 3.39, 0.55),
    (-0.53, 3.74, 0.48),
    (-0.64, 3.83, 0.45),
    (-0.51, 3.92, 0.42),
    (-0.41, 4.26, 0.29),
    (-0.44, 4.62, 0.075),
    (-0.50, 4.89, -0.215),
    (-0.536, 5.055, -0.526),
]
section = [
    (0, 0),
    (0.055, 0.055),
    (0.135, 0.081),
    (0.30, 0.102),
    (0.49, 0.124),
    (0.77, 0.068),
    (0.86, 0.048),
    (1, 0),
    (0.86, -0.048),
    (0.77, -0.068),
    (0.49, -0.124),
    (0.30, -0.102),
    (0.135, -0.081),
    (0.055, -0.055),
]
rings = []
for left, y, right in spline(curve, 3):
    rings.append(
        [
            (left + (right - left) * t, y, d * min(1, (right - left) * 2 + 0.05))
            for t, d in section
        ]
    )
solid(
    "Pearl grind",
    rings,
    [
        navy,
        pearl,
        ice,
        "47D9EE",
        "078EA3",
        "05B9C6",
        pearl,
        pearl,
        "05B9C6",
        "078EA3",
        "47D9EE",
        ice,
        pearl,
        navy,
    ],
)
# Gilded countercurved quillons with a bright rolled rim.
for sign in (-1, 1):
    ctrl = [
        (0.05, 0.78, 0.165),
        (0.34, 0.784, 0.128),
        (0.63, 0.70, 0.21),
        (0.88, 0.72, 0.171),
        (1.06, 0.90, 0.094),
        (1.085, 1.08, 0.009),
    ]
    ribbon(
        "Crescent",
        list(spline([(x * sign, 0.78 + (y - 0.78) * sign, w) for x, y, w in ctrl], 4)),
        0,
        [
            bronze,
            honey,
            gold,
            light,
            gold,
            honey,
            bronze,
            honey,
            gold,
            light,
            gold,
            honey,
        ],
        12,
        0.82,
    )
    for side in (-1, 1):
        trim = [
            (0.22, 0.90, 0.022),
            (0.53, 0.891, 0.053),
            (0.77, 0.87, 0.044),
            (0.964, 0.937, 0.02),
            (1.085, 1.08, 0.006),
        ]
        ribbon(
            "Chased line",
            list(
                spline([(x * sign, 0.78 + (y - 0.78) * sign, r) for x, y, r in trim], 3)
            ),
            0.063 * side,
            [light, gold, honey],
            5,
        )
    for i, (x, y, scale) in enumerate(
        [(0.053, 1.98, 0.70), (0.145, 2.97, 0.9), (0.059, 3.92, 0.77)]
    ):
        curl = [
            (-0.16, -0.37, 0.012),
            (0.116, -0.212, 0.051),
            (0.218, 0.016, 0.063),
            (0.091, 0.181, 0.049),
            (-0.099, 0.143, 0.038),
            (-0.128, -0.006, 0.027),
            (-0.025, -0.043, 0.006),
        ]
        ribbon(
            "Sea scroll",
            list(
                spline(
                    [(x + a * scale, y + b * scale, r * scale) for a, b, r in curl], 3
                )
            ),
            0.108 * sign,
            [teal, ice, glow, sea, teal, ice],
            6,
            0.63,
        )


def setting(name, x, y, rows, n, colors):
    for sign in [-1, 1]:
        rings = [
            [
                (x + rx * cos(j * tau / n), y + ry * sin(j * tau / n), sign * d)
                for j in range(n)
            ]
            for d, rx, ry in rows
        ]
        solid(name, rings, colors)


setting(
    "Compass mount",
    0,
    0.827,
    [
        (0.003, 0.49, 0.55),
        (0.175, 0.486, 0.57),
        (0.238, 0.4, 0.463),
        (0.245, 0.29, 0.34),
    ],
    4,
    [honey, light, gold, bronze],
)
setting(
    "Cobalt",
    0,
    0.827,
    [(0.244, 0.301, 0.354), (0.294, 0.221, 0.259), (0.352, 0.083, 0.096)],
    4,
    [blue, ice, lapis, navy],
)
loft(
    "Midnight leather",
    [(0, -0.85, 0, 0.14, 0.14), (0, 0.58, 0, 0.14, 0.14)],
    [navy, lapis, navy],
    "y",
    12,
)
for i in range(7):
    y = -0.64 + i * 0.169
    solid(
        "Cord",
        [
            [
                (
                    r * cos(j * tau / 12),
                    y + k + 0.066 * cos(j * tau / 12),
                    r * sin(j * tau / 12),
                )
                for j in range(12)
            ]
            for k, r in [
                (-0.077, 0.14),
                (-0.046, 0.159),
                (0.055, 0.156),
                (0.077, 0.142),
            ]
        ],
        [lapis, blue, lapis, navy, lapis, blue],
    )
for y in [-0.67, 0.46]:
    loft(
        "Ferrule",
        [
            (0, y + k, 0, r, r)
            for k, r in [(-0.083, 0.16), (-0.045, 0.196), (0.054, 0.19), (0.08, 0.156)]
        ],
        [honey, gold, light, gold, honey, bronze],
        "y",
        12,
    )
setting(
    "Pommel",
    0,
    -0.894,
    [(0.002, 0.256, 0.256), (0.12, 0.24, 0.24), (0.175, 0.179, 0.179)],
    16,
    [gold, honey, gold, light, gold, honey],
)
setting(
    "Pommel stone",
    0,
    -0.894,
    [(0.174, 0.167, 0.167), (0.21, 0.128, 0.128), (0.24, 0.064, 0.064)],
    12,
    [blue, ice, blue, lapis, navy, lapis],
)
group = "Shrine"
for i in range(6):
    a = i * pi / 3
    loft(
        "Petal",
        [
            (r * cos(a), h, r * sin(a), w, w)
            for r, h, w in [
                (0, 0, 0.4),
                (0.76, 0.6, 0.61),
                (1.43, 1.27, 0.4),
                (1.64, 2.33, 0.043),
            ]
        ],
        [gold, amber, teal, sea, gold, ivory],
        "y",
        6,
    )
loft(
    "Orb stand",
    [
        (0, -0.12, 0, 1.6, 1.6),
        (0, 0.15, 0, 1.7, 1.7),
        (0, 0.35, 0, 1.37, 1.37),
        (0, 0.88, 0, 0.81, 0.81),
    ],
    [mid, teal, gold, sea],
    "y",
    12,
)
group = "Vertebra"
loft(
    "Joint",
    [
        (0, 0, -0.42, 0.62, 0.45),
        (0, 0, 0.35, 1, 0.81),
        (0, 0.04, 1.52, 0.76, 0.59),
        (0, 0, 2.14, 0.53, 0.43),
    ],
    [sea, mid, ink, mid, teal, mid, ink, teal],
    "z",
)
loft(
    "Cuff",
    [(0, 0, 0.25, 0.99, 0.79), (0, 0, 0.44, 1.04, 0.83), (0, 0, 0.69, 0.98, 0.79)],
    [gold, ivory, gold, amber],
    "z",
)
loft(
    "Barb",
    [
        (0, 0.54, 0.54, 0.36, 0.12),
        (0, 0.77, 0.86, 0.46, 0.31),
        (0, 1.42, 1.91, 0.015, 0.015),
    ],
    [gold, sea, glow, sea],
    "z",
    4,
)
group = "Trident"
for x in (-1, 0, 1):
    loft(
        "Lance",
        [
            (0, 0, 0, 0.42, 0.45),
            (0.64 * x, 0, 0.91, 0.59, 0.48),
            (1.45 * x, 0, 3.84 - abs(x) * 1.47, 0.014, 0.015),
        ],
        [gold, ivory, teal, glow],
        "z",
        4,
    )
group = "Mask"
for sign in [-1, 1]:
    for i, (c, offset, amount) in enumerate(
        [(ink, 0, 1.22), (pink, -0.055, 0.94), (ivory, -0.09, 0.49)]
    ):
        plate(
            "Gaze",
            [
                (sign * (1.46 + amount * x), 0.04 + amount * y)
                for x, y in [
                    (-0.7, 0.04),
                    (-0.38, -0.27),
                    (0.28, -0.18),
                    (0.72, 0.39),
                    (0.04, 0.19),
                ]
            ],
            -3.71 + offset,
            0.065,
            [c],
            0.014,
        )
    plate(
        "Brow",
        [
            (sign * x, y)
            for x, y in [
                (0.5, 0.28),
                (1.04, 0.12),
                (2.13, 0.42),
                (2.83, 1.12),
                (1.59, 0.77),
            ]
        ],
        -3.66,
        0.19,
        [gold, ivory, gold],
        0.05,
    )
    for i in range(3):
        x = sign * (0.49 + i * 0.48)
        plate(
            "Fang",
            [
                (x - 0.19, -0.51 + i * 0.05),
                (x + 0.19, -0.51 + i * 0.05),
                (x + sign * 0.13, -0.95 + i * 0.09),
            ],
            -3.65,
            0.16,
            [ivory],
            0.026,
        )
loft(
    "Maw",
    [
        (0, -0.46, -3.79, 0.64, 0.14),
        (0, -0.56, -3.55, 1.97, 0.52),
        (0, -0.49, -2.84, 2.18, 0.66),
    ],
    [ink],
    "z",
)


# Store the evaluated vertices relative to each joint, before staging the turntable.
def bake():
    out = {}
    for key, items in assets.items():
        vs = []
        fs = []
        cs = []
        if key in ("Port1", "Starboard1", "Mask"):
            continue
        extension = (
            assets[key[:-1] + "1"]
            if key.endswith("0")
            else assets["Mask"]
            if key == "Mantle"
            else []
        )
        for obj in items + extension:
            evaluated = obj.evaluated_get(b.context.evaluated_depsgraph_get())
            mesh = evaluated.to_mesh()
            mesh.calc_loop_triangles()
            off = len(vs)
            for vertex in mesh.vertices:
                x, y, z = vertex.co
                if obj in extension and key != "Mantle":
                    x += 4.1 if key == "Starboard0" else -4.1
                    y += 0.7
                vs.append((x, z, -y))
            for t in mesh.loop_triangles:
                c = mesh.materials[t.material_index].name
                if c not in cs:
                    cs.append(c)
                if t.area > 1e-7:
                    fs.append((*[off + i for i in t.vertices], cs.index(c)))
            evaluated.to_mesh_clear()
        assert len(fs) < (6000 if key == "Blade" else 2400)
        print(key, len(vs), len(fs))
        raw = b"".join(
            struct.pack("<hhh", *(round(f * 2048) for f in p)) for p in vs
        ) + b"".join(struct.pack("<HHHB", *f) for f in fs)
        out[key] = [len(vs), cs, base64.b64encode(raw).decode()]
    with (folder / "Enamel.luau").open("x", encoding="utf8", newline="\n") as dst:
        dst.write("return [=[" + json.dumps(out, separators=(",", ":")) + "]=]\n")


bake()
for key, items in assets.items():
    for obj in items:
        if key.startswith(("Port", "Starboard")):
            sign = 1 if key.startswith("Starboard") else -1
            obj.location = xyz((sign * (2.25 + 4.1 * int(key[-1])), 0, 0))
        elif key in ("Blade", "Shrine", "Vertebra", "Trident"):
            obj.location = xyz(
                ({"Blade": -7, "Shrine": 0, "Vertebra": 4, "Trident": 8}[key], 0, 10)
            )
            obj.hide_render = True
b.ops.object.select_all(action="SELECT")
b.context.view_layer.objects.active = assets["Mantle"][0]
b.ops.object.mode_set(mode="EDIT")
b.ops.mesh.select_all(action="SELECT")
b.ops.uv.smart_project(island_margin=0.008)
b.ops.object.mode_set(mode="OBJECT")
b.ops.object.camera_add()
cam = b.context.object
s.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = 27


def aim(p, t):
    cam.location = xyz(p)
    cam.rotation_euler = (xyz(t) - cam.location).to_track_quat("-Z", "Y").to_euler()


aim((14, 17, -29), (0, 0, 0))
b.context.preferences.filepaths.save_version = 0
b.ops.wm.save_as_mainfile(filepath=str(folder / "Regent.blend"), compress=True)
if "--sabre" in sys.argv:
    for key, items in assets.items():
        for obj in items:
            obj.hide_render = key != "Blade"
    cam.data.ortho_scale = 9.9
    for i, (x, y, z) in enumerate([(-7, 2, -11), (-2, 5, 18), (-1, 1, 5)]):
        aim((x, y, z), (-7, 1.95, 10))
        s.render.filepath = str(Path(sys.argv[-1]).resolve() / f"sabre{i}.png")
        b.ops.render.render(write_still=True)
if "--review" in sys.argv:
    dest = Path(sys.argv[-1]).resolve()

    def render(k):
        s.render.filepath = str(dest / f"g{k:02}.png")
        b.ops.render.render(write_still=True)

    for i, view in enumerate([(14, 17, -29), (0, 3, -30), (-5, 35, 3), (-17, 6, 25)]):
        aim(view, (0, 0, 0))
        render(i)
    for i, item in enumerate(["Blade", "Shrine", "Vertebra", "Trident"]):
        for key, items in assets.items():
            for obj in items:
                obj.hide_render = key != item
        t = assets[item][0].location
        cam.data.ortho_scale = [7.8, 6, 10, 10][i]
        for j in range(2):
            aim(
                (t.x + 5 * j, 3 + 6 * i, -1),
                (t.x, [2.5, 1, 0, 0][i], 10 if i < 2 else 12),
            )
            render(4 + 2 * i + j)
