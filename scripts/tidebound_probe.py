"""Prepare one inspectable Studio Play check. Does not connect to Studio or run the output."""

import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CASES = ("view", "pose", "wake", "selection", "fallback", "coast", "latency")
PRELUDE = """local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:Is{side}(), "Use Play {side}")
assert(game.PlaceId == 0 and game.GameId == 0, "Local test file only")
assert(game.ReplicatedStorage:FindFirstChild("Tide") and workspace:FindFirstChild("Tidebound"))
"""


def bundle(case):
    if case not in CASES:
        raise ValueError("Unknown probe")
    parts = [PRELUDE.format(side="Server" if case == "coast" else "Client")]
    if case == "coast":
        parts.extend(["local audit = (function()",
                      (ROOT / "skills/safe-mcp-world-building/scripts/WorldAudit.luau").read_text("utf8"),
                      "end)()"])
    if case == "selection":
        parts.extend(["local Controls = (function()",
                      (ROOT / "skills/roblox-gui-design/assets/templates/Selection.luau").read_text("utf8"),
                      "end)()"])
    if case == "fallback":
        source = (ROOT / "demo/tidebound/Interface.luau").read_text("utf8")
        for before, after in (("local Shared = script.Parent", "local Shared = game.ReplicatedStorage.Tide"),
                              ("pcall(atlas)", 'pcall(function() error("atlas unavailable") end)')):
            if source.count(before) != 1:
                raise ValueError("Interface changed. Review the injection points.")
            source = source.replace(before, after)
        parts.extend(["local build = (function()", source, "end)()"])
    parts.append((ROOT / "tests" / ("qa_" + case + ".luau")).read_text("utf8"))
    return "\n".join(parts)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("case", choices=CASES)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if args.output.suffix != ".luau":
        parser.error("Choose a new .luau path outside the installed skills")
    content = bundle(args.case)
    with args.output.open("x", encoding="utf8", newline="\n") as stream:
        stream.write(content)
    print("Review before running on Play", "Server" if args.case == "coast" else "Client")
    if args.case == "latency":
        print("Changes Studio-wide network delay temporarily. Read the restore procedure first.")


if __name__ == "__main__":
    main()
