"""Install Roblox Studio skills for Codex, Claude Code or both. Runs offline."""

import argparse
import hashlib
import json
import os
import shutil
import sys
import tempfile
from pathlib import Path
from typing import NamedTuple

VERSION = "v0.5.1"
CLIENTS = {"codex": ".agents", "claude": ".claude"}
SOURCE = Path(__file__).resolve().parents[1] / "skills"
MARKER = ".roblox-studio-mcp-skills.sha256"
# File trees from the v0.3.0 Git objects, before the versioned receipt.
V03 = {
    "roblox-gui-design": "feec1539c7497b54f680e8aa285d27d57c9659894bc5ab904761ca7befd6d8ed",
    "roblox-vfx": "062ca50c8a8033ef30d476c6f0dd1f6b33a69eaf727e9140bd0734732958a490",
}
V04 = {
    "roblox-gui-design": "27a1097c5661ec0dcd892910ceae680f996a0696996bba036ce8f19cf8d5b6cf",
    "roblox-vfx": "de8109e2083363d2d098c8c85b45c366050c8052fceef176d45d61c8d71d1c4e",
}
NAMES = ["roblox-3d-modeling", "roblox-gui-design", "roblox-vfx"]
ACTIONS = ("list", "doctor", "install", "check", "update", "remove", "restore")
MAX_FILE = 8 * 1024**2
MAX_TREE = 32 * 1024**2
GUI_RECEIPT = ".gui-install.json"
GUI_DIGEST = "2362820c889750faad60b37a1455125637a29613c3e9a4ed00f6e7ff32e034ab"


def reject_links(path):
    for part in (*reversed(path.parents), path):
        if part.is_symlink() or part.is_junction():
            raise ValueError(f"Refusing link or junction: {part}")


def snapshot(folder, *, source=False, skill=None):
    """Read only ordinary files, with bounds. Never descend through a junction."""
    reject_links(folder)
    tree = {}
    vfx = (skill or folder.name) == "roblox-vfx"
    remaining = 80 * 1024**2 if vfx else MAX_TREE
    pending = [folder]
    while pending:
        directory = pending.pop()
        with os.scandir(directory) as entries:
            for entry in entries:
                item = Path(entry.path)
                if entry.is_symlink() or item.is_junction():
                    raise ValueError(f"Refusing link or junction: {item}")
                rel = item.relative_to(folder)
                if len(tree) >= (3072 if vfx else 1024) or len(rel.parts) > 32:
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
        for version in (VERSION, "v0.5.0", "v0.4.0"):
            if lines == [actual.encode(), f"{version} {name}".encode()]:
                return Status("managed", actual, version)
        if lines == [actual.encode()]:
            return Status("managed", actual, "unversioned")
    else:
        for version, known in (("v0.3.0", V03), ("v0.4.0", V04)):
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
    if identify(name, snapshot(staged, skill=name)) != expected:
        raise ValueError(f"Staged files differ, inspect {work}")
    return staged


def prepare(action, root, names, backup):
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
        scope = next((f"{d}/skills" for d in CLIENTS.values()
                      if root.parts[-2:] == (d, "skills")), "custom")
        print(f"Installer {VERSION} | Python {sys.version.split()[0]} | {scope} destination")
        print("Codex CLI on PATH:", "yes" if shutil.which("codex") else "not detected")
        print("Claude Code on PATH:", "yes" if shutil.which("claude") else "not detected")
        print("Check the client's skill selector and Studio connection separately.")
        if "roblox-3d-modeling" in names and os.path.lexists(root / "roblox-mesh-materials"):
            print("Found roblox-mesh-materials. Review and move that older copy outside the "
                  "skills root to avoid duplicate suggestions. The installer leaves it intact.")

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
            source = snapshot(SOURCE / name, source=True)
            expected = Status("managed", fingerprint(source), VERSION)
        if action == "doctor":
            files = [data for data in source.values() if data is not None]
            size = sum(map(len, files)) / 1024**2
            detail = f" {before.version}" if before.version else ""
            if current == "managed":
                detail += " (current files)" if before.checksum == expected.checksum else " (outdated)"
            print(f"{name}: {current}{detail} | package: {len(files)} files, {size:.1f} MiB")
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

    return root, plan


def apply_plan(action, root, plan, *, dry_run, backup):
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


def perform(action, root, names, *, dry_run=False, backup=None):
    target, plan = prepare(action, root, names, backup)
    apply_plan(action, target, plan, dry_run=dry_run, backup=backup)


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
    parser.add_argument("--version", action="version", version=VERSION)
    parser.add_argument("action", choices=ACTIONS)
    parser.add_argument("--skill", choices=NAMES)
    parser.add_argument("--client", choices=[*CLIENTS, "both"], help="Defaults to codex")
    location = parser.add_mutually_exclusive_group()
    location.add_argument("--project", type=normalized, help="Project directory instead of home")
    location.add_argument("--root", type=normalized, help="Exact custom skills directory")
    parser.add_argument("--backup", type=normalized, help="Matching folder printed by update or remove")
    parser.add_argument("--dry-run", action="store_true", help="Preview changes without writing")
    args = parser.parse_args()
    if args.action in {"remove", "restore"} and not args.skill:
        parser.error(f"{args.action} requires --skill NAME")
    if (args.action == "restore") != bool(args.backup):
        parser.error("Use --backup PATH only and always with restore")
    if args.root and args.client:
        parser.error("--root already specifies an exact destination. Use --project with --client.")
    if args.client == "both" and args.action == "restore":
        parser.error("Restore one backup at a time with --client codex or --client claude")
    names = [args.skill] if args.skill else NAMES
    if args.root:
        return perform(args.action, args.root, names, dry_run=args.dry_run, backup=args.backup)

    base = args.project or Path.home()
    clients = CLIENTS if args.client == "both" else [args.client or "codex"]
    # Check both installations before changing either one.
    plans = []
    for client in clients:
        root = base / CLIENTS[client] / "skills"
        if args.action in {"doctor", "list", "check"}:
            print(f"[{client}]")
        plans.append((client, *prepare(args.action, root, names, args.backup)))
    for client, root, plan in plans:
        if plan:
            print(f"[{client}]")
            apply_plan(args.action, root, plan, dry_run=args.dry_run, backup=args.backup)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError) as exc:
        print(f"Stopped: {exc}", file=sys.stderr)
        sys.exit(1)
