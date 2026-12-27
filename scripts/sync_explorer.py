"""Compare or propagate the two shared Explorer resources in this checkout."""

import argparse
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "skills"
SOURCE = "roblox-ui-auto-layout"
DESTINATIONS = (
    "luau-server-authority",
    "mcp-playtest-debugger",
    "roblox-combat-hitbox",
    "roblox-datastore-profiles",
    "roblox-npc-pathfinding",
    "roblox-performance-optimizer",
    "safe-mcp-world-building",
)
RESOURCES = ("references/explorer-architecture.md", "scripts/ExplorerAudit.luau")


def read(root, path):
    for node in (root, path.parent.parent, path.parent, path):
        if node.is_symlink() or node.is_junction():
            raise ValueError(f"Linked path refused for {path.relative_to(root)}")
    if not path.parent.is_dir() or not path.resolve().is_relative_to(root.resolve()):
        raise ValueError(f"Missing or unsafe resource directory for {path.relative_to(root)}")
    if not path.exists():
        return None
    if not path.is_file() or path.stat().st_size > 512 * 1024:
        raise ValueError(f"Expected a regular resource below 512 KiB at {path.relative_to(root)}")
    return path.read_bytes()


def sync(root=ROOT, *, write=False):
    changes = []
    for rel in RESOURCES:
        source = root / SOURCE / rel
        data = read(root, source)
        if not data or not data.decode("utf8").strip():
            raise ValueError(f"Missing or empty canonical {rel}")
        for skill in DESTINATIONS:
            path = root / skill / rel
            old = read(root, path)
            if old != data:
                changes.append((source, path, old, data))
    if write:
        for source, path, old, data in changes:
            if read(root, source) != data or read(root, path) != old:
                raise ValueError(f"Concurrent edit at {path.relative_to(root)}. Check again.")
            stream = tempfile.NamedTemporaryFile(dir=path.parent, delete=False)
            temp = Path(stream.name)
            try:
                with stream:
                    stream.write(data)
                temp.chmod(0o644)
                temp.replace(path)
            finally:
                temp.unlink(missing_ok=True)
            if read(root, path) != data:
                raise ValueError(f"Readback failed for {path.relative_to(root)}")
    return [path.relative_to(root).as_posix() for _, path, _, _ in changes]


def main():
    cli = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    mode = cli.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Exit 1 on drift (default)")
    mode.add_argument("--write", action="store_true", help="Replace differing checkout copies")
    try:
        args = cli.parse_args()
        changes = sync(write=args.write)
        for path in changes:
            print("Updated" if args.write else "Differs", path)
        if not changes:
            print("Explorer resources match across eight skills.")
        return int(bool(changes) and not args.write)
    except (ValueError, OSError) as error:
        cli.error(str(error))


if __name__ == "__main__":
    raise SystemExit(main())
