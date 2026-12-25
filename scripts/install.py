"""Conservative file installer for this collection. No network or permanent deletion."""

import argparse
import hashlib
import os
import shutil
import sys
import tempfile
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "skills"
MARKER = ".roblox-studio-mcp-skills.sha256"
# Normalized file-tree digests from tag v0.1.0. Untracked files disqualify a legacy copy.
LEGACY = {
    "safe-mcp-world-building": "98329e92f94b2d81aa283f6578fae6964f43711184f6139f5bb079fca08502bd",
    "luau-server-authority": "3e2d2c823d6395c117ba45dc6516fec0e703c6622b7de423fbbad448495bd78a",
    "mcp-playtest-debugger": "04f7618b2f91f273b526890b559c5ac9180f786474dcc0cf9f5c11f444cc152d",
}
NAMES = sorted(
    [
        *LEGACY,
        "roblox-datastore-profiles",
        "roblox-ui-auto-layout",
        "roblox-combat-hitbox",
        "roblox-npc-pathfinding",
        "roblox-performance-optimizer",
    ]
)


def reject_links(path):
    for part in (path, *path.parents):
        if part.is_symlink() or getattr(part, "is_junction", lambda: False)():
            raise ValueError(f"Refusing link or junction: {part}")


def digest(folder):
    reject_links(folder)
    if not folder.is_dir() or not (folder / "SKILL.md").is_file():
        raise ValueError(f"Not a skill directory: {folder}")
    tree = hashlib.sha256()
    for item in sorted(folder.rglob("*"), key=lambda p: p.relative_to(folder).as_posix()):
        reject_links(item)
        if item.is_dir():
            continue
        if not item.is_file():
            raise ValueError(f"Unsupported file: {item}")
        rel = item.relative_to(folder).as_posix()
        if rel != MARKER:
            data = item.read_bytes().replace(b"\r\n", b"\n")
            tree.update(rel.encode() + b"\0" + hashlib.sha256(data).digest())
    return tree.hexdigest()


def state(path):
    reject_links(path)
    if not path.exists():
        return "absent"
    if not path.is_dir() or not (path / "SKILL.md").is_file():
        return "protected"
    actual = digest(path)
    marker = path / MARKER
    if marker.is_file() and marker.read_text(encoding="utf8").strip() == actual:
        return "managed"
    if not marker.exists() and LEGACY.get(path.name) == actual:
        return "legacy"
    return "protected"


def perform(action, root, names):
    reject_links(root)
    if root == root.parent or root == SOURCE or SOURCE in root.parents or root in SOURCE.parents:
        raise ValueError("Use a separate dedicated skills directory")
    plan = []
    for name in names:
        dst = root / name
        current = state(dst)
        if action == "list":
            print(f"{name}: {current}")
        elif action == "install" and current != "absent":
            print(f"Skipped {name} ({current})")
        elif action == "remove" and current == "absent":
            print(f"Skipped {name} (absent)")
        elif current == "protected":
            raise ValueError(f"Unrecognized or locally modified, left intact: {dst}")
        else:
            expected = None if action == "remove" else digest(SOURCE / name)
            if current == "managed" and digest(dst) == expected:
                print(f"Current {name}")
                continue
            plan.append((dst, current, expected))

    for dst, current, expected in plan:
        root.mkdir(parents=True, exist_ok=True)
        reject_links(root)
        # Sibling staging prevents Codex from discovering a partial copy.
        work = Path(tempfile.mkdtemp(prefix=".roblox-skills-", dir=root.parent))
        staged = work / "new"
        backup = work / dst.name
        if expected:
            shutil.copytree(SOURCE / dst.name, staged, symlinks=True)
            if digest(staged) != expected:
                raise ValueError(f"Source changed during copy, inspect {work}")
            with (staged / MARKER).open("x", encoding="utf8") as out:
                out.write(expected + "\n")
        if state(dst) != current:
            raise ValueError(f"Destination changed, inspect {work}")
        if current != "absent":
            dst.rename(backup)
            print(f"Backup: {backup}")
        try:
            if expected:
                staged.rename(dst)
        except OSError:
            if backup.exists() and not os.path.lexists(dst):
                backup.rename(dst)
            raise
        if not backup.exists():
            work.rmdir()
        print(f"{action}: {dst.name}")


def main():
    if sys.version_info < (3, 12):
        raise SystemExit("Python 3.12 or newer is required for junction detection.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["list", "install", "update", "remove"])
    parser.add_argument("--skill", choices=NAMES)
    parser.add_argument("--root", default=str(Path.home() / ".agents" / "skills"))
    args = parser.parse_args()
    if args.action == "remove" and not args.skill:
        parser.error("remove requires --skill NAME")
    if not args.root.strip():
        parser.error("Use a nonempty root")
    args.root = Path(args.root)
    if ".." in args.root.parts:
        parser.error("Use a normalized root without '..'")
    perform(args.action, args.root.expanduser().absolute(), [args.skill] if args.skill else NAMES)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError) as exc:
        print(f"Stopped: {exc}", file=sys.stderr)
        sys.exit(1)
