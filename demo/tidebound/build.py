"""Build a new local Studio place from tracked source. No account, network or plugins."""
import argparse
import base64
import hashlib
import struct
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
SKILLS = HERE.parents[1] / "skills"
SERVER = {
    "luau-server-authority": ("RateLimiter",),
    "roblox-datastore-profiles": ("Profile",),
    "roblox-combat-hitbox": ("Encounter","Pulse"),
    "roblox-npc-pathfinding": ("Leash",),
    "safe-mcp-world-building": ("Coast",),
}
SHARED = {
    "roblox-datastore-profiles": ("Expedition",),
    "roblox-gui-design": ("Surface", "Motion"),
    "roblox-ui-auto-layout": ("WindowGrid",),
    "roblox-character-animation": ("Dancer",),
    "roblox-vfx": ("BurstBudget", "Brush"),
    "safe-mcp-world-building": ("Glaze",),
    "roblox-mesh-materials": ("Lathe", "Sweep", "MeshPreview", "Inlay"),
    "roblox-performance-optimizer": ("FrameStats",),
}


def pixels():
    """Extract the fixed, unfiltered 432px RGBA atlas. Reject other formats."""
    data = (HERE / "Icons.png").read_bytes()
    if hashlib.sha256(data).hexdigest() != "0eaf7774db498f45ac9b912dafd3dce3d8d687f95be9c4105d96512821ce61b7":
        raise ValueError("Reviewed icon atlas changed")
    pos, packed = 8, bytearray()
    while pos < len(data):
        size, kind = struct.unpack_from(">I4s", data, pos)
        if kind == b"IDAT":
            packed.extend(data[pos+8:pos+8+size])
        pos += 12 + size
    raw = zlib.decompress(packed)
    stride = 432 * 4 + 1
    if len(raw) != stride * 432 or any(raw[::stride]):
        raise ValueError("Expected unfiltered RGBA rows")
    return b"".join(raw[i+1:i+stride] for i in range(0, len(raw), stride))


def build():
    place = ET.Element("roblox", version="4")
    serial = 0

    def item(parent, kind, name, source=None, **props):
        nonlocal serial
        serial += 1
        element = ET.SubElement(parent, "Item", {"class": kind, "referent": f"T{serial}"})
        node = ET.SubElement(element, "Properties")
        ET.SubElement(node, "string", name="Name").text = name
        for k, v in props.items():
            if isinstance(v, bool):
                ET.SubElement(node, "bool", name=k).text = str(v).lower()
            else:
                ET.SubElement(node, "string", name=k).text = v
        if source is not None:
            ET.SubElement(node, "ProtectedString", name="Source").text = source.read_text("utf8")
        return element

    item(place, "Workspace", "Workspace", StreamingEnabled=True)
    storage = item(place, "ReplicatedStorage", "ReplicatedStorage")
    shared = item(storage, "Folder", "Tide")
    item(shared, "RemoteEvent", "Signal")
    server = item(item(place, "ServerScriptService","ServerScriptService"), "Folder", "Tide")
    for parent, modules in ((shared, SHARED), (server, SERVER)):
        for skill, keys in modules.items():
            for name in keys:
                item(parent, "ModuleScript", name, SKILLS / skill / "assets/templates" / (name + ".luau"))
    for name in ("World",):
        item(server, "ModuleScript", name, HERE / (name + ".luau"))
    item(server, "Script", "ExpeditionServer", HERE / "Game.server.luau")
    for name in ("Interface", "Presentation", "Warden", "Breakwater", "Enamel"):
        item(shared, "ModuleScript", name, HERE / (name + ".luau"))
    gui = item(item(place, "StarterGui", "StarterGui"), "ScreenGui", "Tidebound", ResetOnSpawn=False)
    item(gui, "LocalScript", "Controls", HERE / "Controls.client.luau")
    atlas = item(shared, "Folder", "Icons")
    raw = pixels()
    for i in range(12):
        item(atlas, "StringValue", f"Band{i}", Value=base64.b64encode(raw[i*62208:(i+1)*62208]).decode())
    return ET.tostring(place, encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if args.output.suffix.lower() != ".rbxlx":
        parser.error("Choose a new .rbxlx path")
    payload = build()
    with args.output.open("xb") as file:
        file.write(payload)
    print(f"Tidebound built, {len(payload)} bytes, SHA256 {hashlib.sha256(payload).hexdigest()}")
