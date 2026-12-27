"""Conservative file installer for this collection. No network or permanent deletion."""

import argparse
import hashlib
import json
import os
import shutil
import sys
import tempfile
from pathlib import Path
from typing import NamedTuple

VERSION = "v0.4.0"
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
# File trees from the v0.3.0 Git objects, before the versioned receipt.
V03 = {
    "luau-server-authority": "1aa12afdd8ff1243be33a08be15fae3ca22c4fe116d0bb5036275a7d6c93b14a",
    "mcp-playtest-debugger": "e0798c040e507d52b63be2aafd3ca268a01278fe541ec64be07a8a81f68014f8",
    "roblox-character-animation": "bc0ec558be32d3cee699681215d62537164a6cd8eda0c2bcb733e4815a3f0957",
    "roblox-combat-hitbox": "c13ffeba4e0704dcfe9a6300403f562129583811e183cbee6bbc8d73aea727cf",
    "roblox-datastore-profiles": "ecdbcb63837f941b54ea9da553cb465e93effd2982343b0bc222514780226d60",
    "roblox-gui-design": "feec1539c7497b54f680e8aa285d27d57c9659894bc5ab904761ca7befd6d8ed",
    "roblox-mesh-materials": "d11c32bef77eb94027090e4077669729b015e997e7d6a5284df4143294470691",
    "roblox-npc-pathfinding": "5ac25db4708e302795be98ef3a41eab3877bd3c3d7e557150748cf0727210853",
    "roblox-performance-optimizer": "51a7b84344329098dd91a85f7a1e17dfc0957de014e5b17b93b89c23c80bfc48",
    "roblox-ui-auto-layout": "fdcc6b1e7075c8a425987c96b883e1f8d1edbd34492f9d78a3557f55bf3198d4",
    "roblox-vfx": "062ca50c8a8033ef30d476c6f0dd1f6b33a69eaf727e9140bd0734732958a490",
    "safe-mcp-world-building": "8f5a92b509b07091fb19cc29b0a0a4888f8b4b4d7b2b5068855ea91625fbcc2b",
}
NAMES = sorted(V03)
ACTIONS = ("list", "doctor", "install", "check", "update", "remove", "restore")
MAX_FILE = 8 * 1024**2
MAX_TREE = 32 * 1024**2
GUI_RECEIPT = ".gui-install.json"
GUI_DIGEST = "2362820c889750faad60b37a1455125637a29613c3e9a4ed00f6e7ff32e034ab"


def reject_links(path):
    for part in (*reversed(path.parents), path):
        if part.is_symlink() or part.is_junction():
            raise ValueError(f"Refusing link or junction: {part}")


def snapshot(folder, *, source=False):
    """Read only ordinary files, with bounds. Never descend through a junction."""
    reject_links(folder)
    tree = {}
    remaining = MAX_TREE
    pending = [folder]
    while pending:
        directory = pending.pop()
        with os.scandir(directory) as entries:
            for entry in entries:
                item = Path(entry.path)
                if entry.is_symlink() or item.is_junction():
                    raise ValueError(f"Refusing link or junction: {item}")
                rel = item.relative_to(folder)
                if len(tree) >= 1024 or len(rel.parts) > 32:
                    raise ValueError(f"Skill directory too large or deep: {folder.name}")
                if source and (
                    item.name in {"__pycache__", ".DS_Store", "Thumbs.db"}
                    or item.suffix in {".pyc", ".pyo"}
                ):
                    continue
                key = rel.as_posix()
                if entry.is_dir(follow_symlinks=False):
                    pending.append(item)
                    tree[key + "/"] = None
                elif entry.is_file(follow_symlinks=False):
                    size = entry.stat(follow_symlinks=False).st_size
                    if size > min(MAX_FILE, remaining):
                        raise ValueError(f"Size limit exceeded in {folder.name}")
                    with item.open("rb") as stream:
                        data = stream.read(size + 1)
                    if len(data) != size:
                        raise ValueError(f"File changed during inspection: {item}")
                    remaining -= size
                    tree[key] = data
                else:
                    raise ValueError(f"Unsupported file: {item}")
    if "SKILL.md" not in tree:
        raise ValueError(f"Not a skill directory: {folder}")
    if source and (MARKER in tree or GUI_RECEIPT in tree):
        raise ValueError(f"Unexpected installation receipt in source: {folder}")
    return tree


def fingerprint(tree, *, standalone=False):
    checksum = hashlib.sha256()
    parents = {Path(key).parent.as_posix() + "/" for key in tree}
    for key, data in sorted(tree.items()):
        if key == MARKER or (standalone and key == GUI_RECEIPT):
            continue
        if data is None:
            # Empty folders count as local edits. Nonempty paths are already in file keys.
            if key not in parents:
                checksum.update(key.encode() + b"\0")
            continue
        if key.endswith((".md", ".luau", ".yaml", ".yml", ".py")):
            data = data.replace(b"\r\n", b"\n")
        checksum.update(key.encode() + b"\0" + hashlib.sha256(data).digest())
    return checksum.hexdigest()


def digest(folder, *, standalone=False):
    return fingerprint(snapshot(folder), standalone=standalone)


def standalone_gui(name, tree):
    receipt = tree.get(GUI_RECEIPT)
    if name != "roblox-gui-design" or not receipt or len(receipt) > 16384:
        return False
    if fingerprint(tree, standalone=True) != GUI_DIGEST:
        return False
    try:
        original = json.loads(receipt.decode("utf8"))
    except (ValueError, RecursionError):
        return False
    files = {
        key: None if data is None else hashlib.sha256(data).hexdigest()
        for key, data in tree.items() if key != GUI_RECEIPT
    }
    return original == {"name": name, "files": files}


class Status(NamedTuple):
    kind: str
    checksum: str = ""
    version: str = ""


def identify(name, tree):
    actual = fingerprint(tree)
    if MARKER in tree:
        lines = tree[MARKER].replace(b"\r\n", b"\n").removesuffix(b"\n").split(b"\n")
        if lines == [actual.encode(), f"{VERSION} {name}".encode()]:
            return Status("managed", actual, VERSION)
        if lines == [actual.encode()]:
            return Status("managed", actual, "unversioned")
    else:
        for version, known in (("v0.1.0", LEGACY), ("v0.2.0", PREVIOUS), ("v0.3.0", V03)):
            if actual == known.get(name):
                return Status("legacy", actual, version)
        if standalone_gui(name, tree):
            return Status("legacy", actual, "standalone")
    return Status("protected")


def inspect_skill(path):
    reject_links(path)
    if not path.exists():
        return Status("absent")
    if not path.is_dir() or not (path / "SKILL.md").is_file():
        return Status("protected")
    return identify(path.name, snapshot(path))


def stage(work, name, expected, backup):
    staged = work / "new"
    tree = snapshot(backup or SOURCE / name, source=not backup)
    if not backup:
        tree[MARKER] = f"{expected.checksum}\n{VERSION} {name}\n".encode()
    if identify(name, tree) != expected:
        raise ValueError(f"Source changed during copy, inspect {work}")
    staged.mkdir()
    for key, data in tree.items():
        if data is None:
            (staged / key).mkdir(parents=True, exist_ok=True)
        else:
            with (staged / key).open("xb") as out:
                out.write(data)
    if identify(name, snapshot(staged)) != expected:
        raise ValueError(f"Staged files differ, inspect {work}")
    return staged


def perform(action, root, names, *, dry_run=False, backup=None):
    if action not in ACTIONS or (action == "restore") != bool(backup):
        raise ValueError("Invalid installer action or backup argument")
    if not names or not set(names) <= set(NAMES) or len(names) != len(set(names)):
        raise ValueError("Unknown or repeated skill")
    if action in {"remove", "restore"} and len(names) != 1:
        raise ValueError(f"{action} requires one skill")
    if ".." in root.parts or (backup and ".." in backup.parts):
        raise ValueError("Use normalized paths without '..'")
    reject_links(root)
    root = root.resolve()
    if root == root.parent or root == SOURCE or SOURCE in root.parents or root in SOURCE.parents:
        raise ValueError("Use a separate dedicated skills directory")
    if root.exists() and not root.is_dir():
        raise ValueError("The skills root is not a directory")
    if action == "restore":
        reject_links(backup)
        backup = backup.resolve()
        if (
            backup.name != names[0]
            or backup.parent.parent != root.parent
            or not backup.parent.name.startswith(".roblox-skills-")
            or backup.parent == root
        ):
            raise ValueError("Select the matching backup beside this skills directory")
        restored = inspect_skill(backup)
        if restored.kind not in {"managed", "legacy"}:
            raise ValueError("Missing or modified backup")
    if action == "doctor":
        scope = "standard .agents/skills" if root.parts[-2:] == (".agents", "skills") else "custom"
        print(f"Installer {VERSION} | Python {sys.version.split()[0]} | {scope} destination")
        print("Codex CLI on PATH:", "yes" if shutil.which("codex") else "not detected")
        print("Check the client's skill selector and Studio connection separately.")

    # Preflight the entire selection before creating directories or moving files.
    plan = []
    for name in names:
        dst = root / name
        before = inspect_skill(dst)
        current = before.kind
        if action == "list":
            print(f"{name}: {current}")
            continue
        if action == "install" and current != "absent":
            print(f"Skipped {name} ({current})")
            continue
        if action == "remove" and current == "absent":
            print(f"Skipped {name} (absent)")
            continue
        if action == "restore":
            if current != "absent":
                raise ValueError(f"Restore requires an absent destination: {dst}")
            expected = restored
        elif action == "remove":
            expected = Status("absent")
        else:
            expected = Status("managed", fingerprint(snapshot(SOURCE / name, source=True)), VERSION)
        if action == "doctor":
            detail = f" {before.version}" if before.version else ""
            if current == "managed":
                detail += " (current files)" if before.checksum == expected.checksum else " (outdated)"
            print(f"{name}: {current}{detail}")
        elif action == "check":
            if current != "managed" or before.checksum != expected.checksum:
                raise ValueError(f"Not current ({current}): {dst}")
            print(f"Verified {name}")
        elif current == "protected":
            raise ValueError(f"Unrecognized or locally modified, left intact: {dst}")
        elif before == expected:
            print(f"Current {name}")
        else:
            plan.append((dst, before, expected))

    for dst, before, expected in plan:
        if dry_run:
            print(f"Would {action} {dst.name} ({before.kind} -> {expected.kind})")
            continue
        root.mkdir(parents=True, exist_ok=True)
        reject_links(root)
        work = Path(tempfile.mkdtemp(prefix=".roblox-skills-", dir=root.parent))
        old = work / dst.name
        if expected.kind != "absent":
            staged = stage(work, dst.name, expected, backup)
        if inspect_skill(dst) != before:
            raise ValueError(f"Destination changed, inspect {work}")
        if before.kind != "absent":
            dst.rename(old)
            print(f"Backup: {old}")
        try:
            if expected.kind != "absent":
                staged.rename(dst)
        except OSError:
            if old.exists() and not os.path.lexists(dst):
                old.rename(dst)
            raise
        if inspect_skill(dst) != expected:
            raise ValueError(f"Destination changed after {action}, inspect {work}")
        if not old.exists():
            work.rmdir()
        print(f"{action}: {dst.name}")


def normalized(value):
    if not value.strip() or ".." in Path(value).parts:
        raise argparse.ArgumentTypeError("Use a nonempty path without '..'")
    path = Path(value).expanduser().absolute()
    if os.name == "nt" and any(p.endswith((" ", ".")) or ":" in p for p in path.parts[1:]):
        raise argparse.ArgumentTypeError("Use an unambiguous Windows directory name")
    return path


def main():
    if sys.version_info < (3, 12):
        raise SystemExit("Python 3.12 or newer is required for junction detection.")
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("action", choices=ACTIONS)
    parser.add_argument("--skill", choices=NAMES)
    parser.add_argument("--root", type=normalized, default=Path.home() / ".agents" / "skills")
    parser.add_argument("--backup", type=normalized, help="Matching folder printed by update or remove")
    parser.add_argument("--dry-run", action="store_true", help="Preview changes without writing")
    args = parser.parse_args()
    if args.action in {"remove", "restore"} and not args.skill:
        parser.error(f"{args.action} requires --skill NAME")
    if (args.action == "restore") != bool(args.backup):
        parser.error("Use --backup PATH only and always with restore")
    perform(
        args.action, args.root, [args.skill] if args.skill else NAMES,
        dry_run=args.dry_run, backup=args.backup,
    )


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError) as exc:
        print(f"Stopped: {exc}", file=sys.stderr)
        sys.exit(1)
