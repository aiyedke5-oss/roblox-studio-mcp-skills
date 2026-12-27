"""Conservative file installer for this collection. No network or permanent deletion."""

import argparse
import hashlib
import json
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
# Exact v0.2.0 trees also support upgrades from a manual install.
PREVIOUS = {
    "luau-server-authority": "cb95dfef7b3f2d54f77b6bb612c7844c080e153a8fcf8359acaa477e62b6a18e",
    "mcp-playtest-debugger": "17a675aa69eba900808dc9c5bbb248e858d5915f858c2d0cbfd44e6cc079b515",
    "roblox-combat-hitbox": "2ee6b27e54db1e2a5502a644b20a29027510d8fab73827ed564f065fc8e0012c",
    "roblox-datastore-profiles": "a0af9b8c760e8aed296875881e3a19e1573fa11fdb9512c58eac7cf1324e240d",
    "roblox-npc-pathfinding": "1f4a0ee057294a4f438a2fa63c13e3f4148bceee27e1c2c9efaec87ea381b31c",
    "roblox-performance-optimizer": "789b4bab64da471a15eaa5a83bc3927b0aa2456a901b0527a7b5a278f606ad86",
    "roblox-ui-auto-layout": "94a591884489cb678053f6e601d1f9a72ffba0e4f5f32bf154cf203e4bff2be8",
    "safe-mcp-world-building": "b75b0e761909e56045718b14af54da0f9c3c522dafecc8ead393450366002039",
}
NAMES = sorted([
    *PREVIOUS,
    "roblox-gui-design",
    "roblox-mesh-materials",
    "roblox-character-animation",
    "roblox-vfx",
])
GUI_RECEIPT = ".gui-install.json"
GUI_DIGEST = "2362820c889750faad60b37a1455125637a29613c3e9a4ed00f6e7ff32e034ab"


def reject_links(path):
    for part in (path, *path.parents):
        if part.is_symlink() or getattr(part, "is_junction", lambda: False)():
            raise ValueError(f"Refusing link or junction: {part}")


def digest(folder, *, standalone=False):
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
        if rel != MARKER and not (standalone and rel == GUI_RECEIPT):
            data = item.read_bytes()
            if item.suffix in {".md", ".luau", ".yaml", ".yml", ".py"}:
                data = data.replace(b"\r\n", b"\n")
            tree.update(rel.encode() + b"\0" + hashlib.sha256(data).digest())
    return tree.hexdigest()


def standalone_gui(path):
    # Only migrate the unchanged standalone build, including its complete directory inventory.
    receipt = path / GUI_RECEIPT
    if path.name != "roblox-gui-design" or not receipt.is_file():
        return False
    if digest(path, standalone=True) != GUI_DIGEST or receipt.stat().st_size > 16384:
        return False
    try:
        original = json.loads(receipt.read_text(encoding="utf8"))
    except (ValueError, RecursionError):
        return False
    files = {}
    for item in path.rglob("*"):
        key = item.relative_to(path).as_posix()
        if item.is_dir():
            files[key + "/"] = None
        elif item != receipt:
            files[key] = hashlib.sha256(item.read_bytes()).hexdigest()
    return original == {"name": path.name, "files": files}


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
    if not marker.exists() and (
        actual in (LEGACY.get(path.name), PREVIOUS.get(path.name)) or standalone_gui(path)
    ):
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
        elif action == "check":
            if current != "managed" or digest(dst) != digest(SOURCE / name):
                raise ValueError(f"Not current ({current}): {dst}")
            print(f"Verified {name}")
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
            plan.append((dst, current, expected, digest(dst) if current != "absent" else None))

    for dst, current, expected, original in plan:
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
        if state(dst) != current or (original is not None and digest(dst) != original):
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
    parser.add_argument("action", choices=["list", "install", "check", "update", "remove"])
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
