"""Compile an isolated Play-client probe. No Studio, network or workspace side effects."""
from pathlib import Path
import argparse

ROOT = Path(__file__).resolve().parents[1]
TEMPLATES = ROOT / "assets" / "templates"
MODULES = ("Surface", "Motion", "Effects", "Selection")


def bundle(entry, modules=None):
    chosen = set(MODULES if modules is None else modules)
    if not chosen or not chosen.issubset(MODULES):
        raise ValueError("Choose at least one known GUI module")
    lines = ["-- Generated Play-client preview. Run only in a disposable Play session."]
    for module in MODULES:
        if module not in chosen:
            continue
        source = (TEMPLATES / (module + ".luau")).read_text(encoding="utf-8")
        lines.append(f"local {module} = (function()\n{source}\nend)()")
    lines.append(entry.read_text(encoding="utf-8-sig"))
    return "\n".join(lines)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("entry", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--module", choices=MODULES, action="append",
                        help="Include only named modules. Repeat for multiple modules. Default: all.")
    args = parser.parse_args()
    script = bundle(args.entry, args.module)
    with args.output.open("x", encoding="utf-8", newline="\n") as output:
        output.write(script)
