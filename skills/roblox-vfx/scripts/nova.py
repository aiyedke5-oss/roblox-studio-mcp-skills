"""Build a local, unpublished Tool study. No network or source-place edits."""

import argparse
import base64
from math import pi, cos, sin
from pathlib import Path
import xml.etree.ElementTree as ET
import numpy as np

try:
    import zstandard
except ImportError:
    zstandard = None


def noise(x, y, k):
    x = x * k + 1300
    y = y * k + 1300
    i = x.astype(int)
    j = y.astype(int)
    a = x - i
    b = y - j
    a = a * a * (3 - 2 * a)
    b = b * b * (3 - 2 * b)
    m = np.random.normal(size=(512, 512))
    return (1 - b) * (
        (1 - a) * m[i % 512, j % 512] + a * m[(i + 1) % 512, j % 512]
    ) + b * ((1 - a) * m[i % 512, (j + 1) % 512] + a * m[(i + 1) % 512, (j + 1) % 512])


def fb(x, y, k=1):
    return sum(noise(x, y, k * 2**i) * 0.53**i for i in range(7))


def sat(x):
    return np.clip(x, 0, 1)


def gauss(x, scale):
    return np.exp(-((x / scale) ** 2))


def mix(a, b, u):
    return a + (b - a) * sat(u)[..., None]


def add(a, c, u):
    return a + np.array(c) * u[..., None]


# Blender's generator used top-first byte rows for Studio and reversed rows for Blender.
images = {}


def pack(name, col, alpha, quant=4, qa=2):
    a = (sat(alpha) * 255 / qa).round() * qa
    im = (
        np.dstack([(col.clip(0, 255) / quant).round() * quant, a])
        .clip(0, 255)
        .astype("uint8")
    )
    im[im[:, :, 3] == 0] = 0
    images[name] = im.tobytes()


def grid(w, h):
    y, x = np.mgrid[1 : -1 : complex(h), -1 : 1 : complex(w)]
    return x, y, np.hypot(x, y), np.arctan2(y, x)


def sparks(a, x, y, power, width, tail=0, angle=0, ratio=1):
    h, w = a.shape
    x = (1 + x) * w * 0.5
    y = (1 - y) * h * 0.5
    d = int(1 + 3 * width * max(1, ratio) + tail)
    i = max(0, int(x) - d)
    j = max(0, int(y) - d)
    if i >= w or j >= h or x < -d or y < -d:
        return
    box = a[j : int(y) + d + 1, i : int(x) + d + 1]
    v, u = np.mgrid[j : j + box.shape[0], i : i + box.shape[1]]
    t = (u - x) * cos(angle) - (v - y) * sin(angle)
    r = (u - x) * sin(angle) + (v - y) * cos(angle)
    box += (
        power
        * np.exp(
            -(((t - np.clip(t, 0, tail)) / width) ** 2) - (r / (width * ratio)) ** 2
        )
        * (1 - 0.8 * np.clip(t / max(0.01, tail), 0, 1))
    )


def angle(r):
    return 2.52 * np.log((r + 0.086) / 0.87) + 0.23


def galaxy():
    x, y, r, th = grid(1024, 1024)
    a = th - angle(r)
    b = r * np.cos(a)
    c = r * np.sin(a)
    gas = fb(b, c, 6)
    fine = fb(b, c, 31)
    hot = gauss(r - 0.19, 0.194)
    cold = gauss(r - 0.64, 0.29)
    d = 2 * np.sin(a / 2)
    ridge = (
        gauss(d + 0.04 * gas, 0.12 + 0.05 * r) * 0.64
        + gauss(d, 0.41) * 0.42
        + gauss(d, 0.84) * 0.17
    )
    f = hot * 0.52 + ridge * (0.91 * hot + 0.76 * cold + 0.44 * gauss(r - 0.45, 0.18))
    f *= np.clip(0.78 + gas * 0.24 + 0.125 * fine, 0.15, 1.5)
    f += 0.2 * cold * gauss(d, 0.68) + 0.25 * gauss(r - 0.19, 0.098)
    f += 0.14 * gauss(d, 0.18) * np.sin(200 * r + 2.6 * gas + 2 * th) ** 2
    dots = np.zeros_like(r)
    for i in range(20500):
        u = np.random.uniform(0.045, 0.91)
        theta = angle(u) + np.random.normal(0, [0.16, 0.08, 0.32, 1.65, 0.065][i % 5])
        q = np.random.rand() ** 4
        width = 0.45 + q * 0.84
        tail = np.random.rand() ** 3 * (u * 16 + 3)
        sparks(
            dots,
            u * cos(theta),
            u * sin(theta),
            0.36 + q * 2,
            width,
            tail,
            theta + pi * 0.5,
        )
        if q > 0.61:
            sparks(dots, u * cos(theta), u * sin(theta), 0.47 * q, 3.45)
    f += dots * 0.99
    fade = sat((1 - r) / 0.17) * sat((r - 0.016) / 0.04)
    col = mix(np.array([255, 137, 65]), np.array([255, 193, 134]), hot)
    col = mix(col, np.array([130, 76, 172]), (r - 0.25) * 5)
    col = mix(col, np.array([41, 75, 255]), (r - 0.36) * 5)
    col = mix(col, np.array([224, 222, 255]), (f - 0.33) * 1.2)
    col = mix(col, np.array([255, 253, 245]), (dots - 0.16) * 1.4 + hot * 0.37)
    pack("Whirlpool", col, fade * sat(f), 12, 6)


def heaven():
    x, y, r, a = grid(1024, 512)
    y = (1 + y) / 2
    d = fb(3 * x, 1.7 * y, 3)
    v = fb(x, y * 0.5, 22)
    gas = sat(0.39 + 0.22 * d + 0.14 * v) * gauss(y - 0.43 + 0.12 * np.sin(x * 6), 0.27)
    st = np.zeros_like(y)
    for i in range(4100):
        u, v = np.random.uniform(-1, 1, 2)
        p = np.random.rand() ** 7
        sparks(st, u, v, 0.34 + 1.9 * p, 0.47 + 0.81 * p)
        if p > 0.34:
            sparks(st, u, v, 0.31 * p, 1.6 + p * 3.7)
    col = mix(np.array([74, 94, 190]), np.array([192, 114, 86]), 0.16 + d * 0.23)
    col = mix(col, np.array([180, 191, 255]), st * 3)
    col = mix(col, np.array([255, 202, 156]), (d - 0.35) * 1.4)
    col = mix(col, np.array([255, 251, 245]), st)
    pack("Vault", col, gas**2 * 0.48 + st, 12, 5)
    x, y, r, a = grid(32, 512)
    y = (y + 1) * 0.5
    col = mix(np.array([2, 2, 10]), np.array([19, 17, 43]), np.exp(-y * 7))
    col = add(col, [81, 49, 16], np.exp(-y * 38))
    col = add(col, [61, 36, 19], np.exp(-y * 160))
    pack("Dusk", col, 1 + y * 0, 1, 1)
    col = mix(np.array([3, 10, 28]), np.array([129, 81, 91]), np.exp(-y * 4.8))
    col = add(col, [140, 82, 31], np.exp(-y * 10))
    pack("Dawn", col, 1 + y * 0, 1, 1)


def horizon():
    x, y, r, th = grid(320, 320)
    u = r + 0.004 * np.sin(7 * th)
    f = (
        gauss(u - 0.52, 0.019)
        + gauss(u - 0.57, 0.016) * 0.35
        + gauss(u - 0.6, 0.14) * 0.33
    )
    f += gauss(u - 0.54, 0.07) * 0.46
    f *= 0.95 + 0.44 * y + 0.25 * np.cos(2 * th - 2)
    f += gauss(u - 0.505, 0.009) * 1.1
    col = mix(np.array([255, 136, 35]), np.array([245, 207, 255]), 0.4 + y * 0.7)
    col = mix(col, np.array([255, 255, 234]), f * 1.2)
    col *= sat((u - 0.486) * 64)[..., None]
    pack("Umbra", col, np.where(u < 0.50, 1, f), 5, 3)
    x, y, r, th = grid(256, 256)
    f = gauss(r, 0.34) * 0.41 + gauss(r, 0.119) + gauss(r, 0.18) * 0.51
    f += (
        0.14 * gauss(r, 0.65)
        + gauss(x, 0.009) * gauss(y, 0.55) * 0.35
        + gauss(y, 0.006) * gauss(x, 0.53) * 0.36
    )
    f += gauss(r, 0.33) * (0.5 + 0.5 * np.cos(th * 21 + r * 2)) ** 9 * 0.21
    col = mix(np.array([255, 126, 41]), np.array([255, 255, 224]), f * 0.81)
    pack("Beacon", col, f * sat((1 - r) * 5))
    x, y, r, th = grid(448, 448)
    cloud = fb(x, y, 4)
    c = fb(x + cloud * 0.13, y - cloud * 0.075, 5)
    val = 1 - r * 1.25 + 0.25 * cloud + 0.19 * c + 0.14 * fb(x, y, 15)
    f = sat(val * 0.89 + 0.18) * sat((1 - r) * 3.6)
    col = mix(np.array([117, 131, 231]), np.array([251, 253, 255]), 0.22 + 0.6 * val)
    pack("Plume", col, f, 10, 6)
    x, y, r, th = grid(512, 256)
    streak = fb(x, y * 18, 8)
    pack(
        "Glass",
        np.zeros((*r.shape, 3)),
        sat(0.51 + 0.24 * streak) * sat((1 - abs(y)) * 8) * sat((1 - abs(x)) * 6),
        10,
        12,
    )


def build(output, textures, seed=731):
    if output.suffix.lower() != ".rbxmx" or output.exists():
        raise ValueError("Choose a new .rbxmx path")
    sources = Path(__file__).resolve().parents[1] / "assets" / "studies"
    root = ET.Element("roblox", version="4")

    def prop(item, kind, key):
        return ET.SubElement(item.find("Properties"), kind, name=key)

    def add(parent, kind, name):
        item = ET.SubElement(
            parent,
            "Item",
            {"class": kind, "referent": f"RBX{len(list(root.iter('Item')))}"},
        )
        props = ET.SubElement(item, "Properties")
        ET.SubElement(props, "string", name="Name").text = name
        return item

    tool = add(root, "Tool", "NovaStudy")
    prop(tool, "bool", "RequiresHandle").text = "false"
    prop(tool, "bool", "CanBeDropped").text = "false"
    preview = add(tool, "LocalScript", "Preview")
    lib = add(tool, "ModuleScript", "VFX")
    for obj, filename in [(preview, "Preview.client.luau"), (lib, "Nova.luau")]:
        prop(obj, "ProtectedString", "Source").text = (sources / filename).read_text(
            encoding="utf8"
        )
    slots = {"Glow", "Cinder", "Star", "Vortex", "Corona", "Mist"}
    if textures.keys() - slots:
        raise ValueError("Unknown texture slot")
    for slot in sorted(slots):
        emitter = add(lib, "ParticleEmitter", slot)
        prop(emitter, "bool", "Enabled").text = "false"
        texture = "rbxasset://textures/particles/" + (
            "smoke_main.dds" if slot == "Mist" else "sparkles_main.dds"
        )
        if slot in textures:
            number = int(textures[slot])
            if number <= 0:
                raise ValueError("Expected a positive texture ID")
            texture = f"rbxassetid://{number}"
        ET.SubElement(prop(emitter, "Content", "Texture"), "url").text = texture
    np.random.seed(seed)
    galaxy()
    heaven()
    horizon()
    if zstandard is None:
        add(lib, "BoolValue", "RawRGBA")
    for name, raw in images.items():
        packed = zstandard.ZstdCompressor(level=12).compress(raw) if zstandard else raw
        payload = base64.b64encode(packed).decode("ascii")
        chunks = [payload[j : j + 128000] for j in range(0, len(payload), 128000)]
        prop(add(lib, "IntValue", name + "Count"), "int", "Value").text = str(
            len(chunks)
        )
        for i, chunk in enumerate(chunks, 1):
            prop(add(lib, "StringValue", name + str(i)), "string", "Value").text = chunk
    with output.open("xb") as stream:
        ET.ElementTree(root).write(stream, encoding="utf-8")
    print(output, len(images), "maps", output.stat().st_size, "bytes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--seed", type=int, default=731)
    parser.add_argument(
        "--texture",
        action="append",
        default=[],
        metavar="SLOT=ID",
        help="Supply only cleared textures",
    )
    args = parser.parse_args()
    build(args.output, dict(s.split("=", 1) for s in args.texture), args.seed)
