"""Print a reviewed, self-contained Edit command for a fresh disposable Studio file."""

import argparse
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
SERVER = "ServerStorage"
SHARED = "ReplicatedStorage"
PACKS = {
    "world": [(SERVER, "safe-mcp-world-building", ("Geometry", "TerrainTile", "Boardwalk"))],
    "kiln": [(SERVER, "roblox-mesh-materials", ("Lathe", "MeshPreview", "Glaze"))],
    "combat": [(SERVER, "roblox-combat-hitbox", ("Melee",)),
               (SERVER, "roblox-npc-pathfinding", ("Route",))],
    "animation": [(SHARED, "roblox-character-animation", ("CueGate", "PlayCue")),
                  (SHARED, "roblox-vfx", ("BurstBudget", "Impact"))],
    "ui": [(SHARED, "roblox-ui-auto-layout", ("FitGrid",))],
    "performance": [(SHARED, "roblox-performance-optimizer", ("FrameStats", "FrameSample"))],
}

HEADER = """-- Test modules only. Run once in Edit in a new local file, then discard the file.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsEdit() and game.PlaceId == 0 and game.GameId == 0)
local kits = {}
local function stage(service, name, source)
    local kit = kits[service]
    if not kit then
        assert(not service:FindFirstChild("TestKit"), "existing TestKit")
        kit = Instance.new("Folder")
        kit.Name = "TestKit"
        kits[service] = kit
    end
    assert(not kit:FindFirstChild(name))
    local module = Instance.new("ModuleScript")
    module.Name = name
    module.Source = source
    assert(module.Source == source)
    module.Parent = kit
end"""
FOOTER = """local count = 0
for service, kit in kits do
    assert(not service:FindFirstChild("TestKit"))
    count += #kit:GetChildren()
end
for service, kit in kits do
    kit.Parent = service
end
return count"""


def build(pack):
    chunks = [HEADER]
    for name in PACKS if pack == "all" else (pack,):
        for store, skill, modules in PACKS[name]:
            for module in modules:
                path = ROOT / "skills" / skill / "assets/templates" / (module + ".luau")
                body = path.read_text(encoding="utf8")
                if "]====]" in body or not body.startswith("--!strict"):
                    raise ValueError(f"Review module before bundling: {path}")
                chunks.append(f'stage(game.{store}, "{module}", [====[{body}]====])')
    chunks.append(FOOTER)
    return "\n".join(chunks)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pack", choices=[*PACKS, "all"])
    sys.stdout.reconfigure(encoding="utf8")
    print(build(parser.parse_args().pack))
