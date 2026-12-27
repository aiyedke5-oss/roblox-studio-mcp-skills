"""Wrap the local Tidebound demo with an isolated Studio integration test."""
import argparse
from pathlib import Path
import runpy
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def build():
    demo = runpy.run_path(str(ROOT / "demo/tidebound/build.py"))
    original = ET.fromstring(demo["build"]())
    server = original.find("Item[@class='ServerScriptService']")
    storage = original.find("Item[@class='ReplicatedStorage']")
    if server is None or storage is None or original.find("Item[@class='StarterPlayer']") is not None:
        raise ValueError("Review the new demo layout before running this test")

    def add(parent, kind, name, suffix=None):
        child = ET.SubElement(parent, "Item", {"class": kind, "referent": "QA" + name})
        properties = ET.SubElement(child, "Properties")
        ET.SubElement(properties, "string", {"name": "Name"}).text = name
        if suffix:
            file = ROOT / "tests" / ("qa_tidebound." + suffix + ".luau")
            ET.SubElement(properties, "ProtectedString", {"name": "Source"}).text = file.read_text("utf8")
        return child

    add(storage, "RemoteEvent", "TideProbe")
    add(server, "Script", "TideCheck", "server")
    players = add(original, "StarterPlayer", "StarterPlayer")
    scripts = add(players, "StarterPlayerScripts", "StarterPlayerScripts")
    add(scripts, "LocalScript", "TideObserver", "client")
    return ET.tostring(original, encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if args.output.suffix.lower() != ".rbxlx":
        parser.error("Choose a new .rbxlx file")
    data = build()
    try:
        with args.output.open("xb") as destination:
            destination.write(data)
    except OSError:
        parser.error("Cannot create file. Existing files are never replaced.")
