"""Build a disposable local Studio place with a two-client inventory or combat probe."""

import argparse
from pathlib import Path
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
AUTH = ROOT / "skills/luau-server-authority/assets/templates"
CASES = {
    "stock": (
        "StockRace",
        "StockObserver",
        [AUTH / (name + ".luau") for name in
         ("InventoryService", "RateLimiter", "PurchaseValidator", "RemoteValidator")],
    ),
    "combat": (
        "CombatTrial",
        "CombatObserver",
        [
            AUTH / "RateLimiter.luau",
            ROOT / "skills/roblox-character-animation/assets/templates/CueGate.luau",
            ROOT / "skills/roblox-combat-hitbox/assets/templates/Melee.luau",
        ],
    ),
}


def build(case="stock"):
    server_name, client_name, modules = CASES[case]
    place = ET.Element("roblox", version="4")

    def item(parent, kind, name, script=None):
        node = ET.SubElement(parent, "Item", {"class": kind, "referent": "QA" + name})
        props = ET.SubElement(node, "Properties")
        ET.SubElement(props, "string", name="Name").text = name
        if script:
            ET.SubElement(props, "ProtectedString", name="Source").text = script.read_text(
                encoding="utf8"
            )
        return node

    item(place, "Workspace", "Workspace")
    services = item(place, "ServerScriptService", "ServerScriptService")
    server = item(services, "Script", server_name, ROOT / f"tests/qa_{case}.server.luau")
    for source in modules:
        item(server, "ModuleScript", source.stem, source)
    starter = item(place, "StarterPlayer", "StarterPlayer")
    client = item(starter, "StarterPlayerScripts", "StarterPlayerScripts")
    item(client, "LocalScript", client_name, ROOT / f"tests/qa_{case}.client.luau")
    return ET.tostring(place, encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--case", choices=CASES, default="stock")
    parser.add_argument("output", type=Path, help="New .rbxlx file in a trusted directory")
    args = parser.parse_args()
    if args.output.suffix != ".rbxlx":
        parser.error("Choose a new .rbxlx file")
    payload = build(args.case)
    try:
        with args.output.open("xb") as output:
            output.write(payload)
    except OSError:
        parser.error("Cannot create file. Existing files are never replaced.")
