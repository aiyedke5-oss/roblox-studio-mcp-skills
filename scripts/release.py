"""Build the installer, source archive and Claude plugin from a clean HEAD."""

import argparse
import contextlib
import hashlib
import io
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path, PurePosixPath

if __package__:
    from . import install, validate
else:
    import install
    import validate


ROOT = Path(__file__).resolve().parents[1]
PREFIX = f"roblox-studio-mcp-skills-{install.VERSION}"
NOTICES = {"LICENSE", "ASSET_LICENSES.md"}
COMPACT = NOTICES | {"INSTALL.txt", "Install-Windows.cmd", "install.ps1", "install.sh", "scripts/install.py"}
PLUGIN = ".claude-plugin/plugin.json"
ROOT_FILES = COMPACT | {
    PLUGIN, ".claude-plugin/marketplace.json",
    "README.md", "CHANGELOG.md", "CONTRIBUTING.md", "ROADMAP.md", "SECURITY.md",
    ".gitattributes", ".gitignore", "stylua.toml",
}
FOLDERS = {".github", "docs", "scripts", "showcase", "skills", "tests"}
SUFFIXES = {".luau", ".py", ".txt", ".json", ".yaml", ".yml", ".md"}
MAX_TOTAL = 160 * 1024**2


def check_name(name):
    if name in ROOT_FILES:
        return
    parts = name.split("/")
    if parts[0] not in FOLDERS or len(parts) < 2:
        raise ValueError(f"Unreviewed release path: {name!r}")
    for part in parts[1:]:
        if (not re.fullmatch(r"[A-Za-z0-9_][A-Za-z0-9_.-]*", part)
                or part.endswith(".") or part == "__pycache__"
                or re.fullmatch(r"(?i)(?:CON|PRN|NUL|AUX|COM\d|LPT\d)(?:\..*)?", part)):
            raise ValueError(f"Unsafe release path: {name!r}")
    if parts[0] == "skills" and parts[1] not in install.NAMES:
        raise ValueError(f"Unknown skill: {name!r}")
    suffix = PurePosixPath(name).suffix
    if suffix in SUFFIXES:
        return
    if suffix in {".jpg", ".png"} and name.startswith("docs/images/"):
        return
    if ROOT / name in validate.EXAMPLE_FILES:
        return
    if ROOT / name in validate.FRAMES:
        return
    if ROOT / name not in validate.showcase_files():
        raise ValueError(f"Unlisted binary or extension: {name!r}")


def git(*args, data=None):
    return subprocess.check_output(
        ["git", "--no-replace-objects", *args], input=data, cwd=ROOT, timeout=90
    )


def read_tree(commit, *scope):
    paths, oids, sizes = {}, [], []
    listing = git("ls-tree", "--full-tree", "-rlz", commit.decode("ascii"), "--", *scope)
    for row in listing.split(b"\0")[:-1]:
        label, raw = row.split(b"\t", 1)
        mode, kind, oid, size = label.split()
        name = raw.decode("utf8")
        check_name(name)
        if mode not in {b"100644", b"100755"} or kind != b"blob":
            raise ValueError(f"Link or nonregular entry: {name}")
        if not 0 < int(size) <= validate.file_limit(ROOT / name):
            raise ValueError(f"Empty or oversized file: {name}")
        paths[name] = int(mode, 8)
        oids.append(oid)
        sizes.append(int(size))
    if len({name.casefold() for name in paths}) != len(oids) or sum(sizes) > MAX_TOTAL:
        raise ValueError("Conflicting paths or excessive release size")
    # Git bytes avoid checkout line-ending conversions and ignored development files.
    blobs = io.BytesIO(git("cat-file", "--batch", data=b"\n".join(oids) + b"\n"))
    contents = {}
    for (name, mode), oid, size in zip(paths.items(), oids, sizes, strict=True):
        if blobs.readline().split() != [oid, b"blob", str(size).encode()]:
            raise ValueError(f"Invalid Git blob for {name}")
        body = blobs.read(size)
        if blobs.read(1) != b"\n":
            raise ValueError(f"Truncated Git blob for {name}")
        validate.file_limit(ROOT / name, data=body)
        validate.privacy_check(ROOT / name, data=body)
        contents[name] = (mode, body)
    return contents


def snapshot():
    if git("status", "--porcelain=v1", "-z", "--untracked-files=normal"):
        raise ValueError("Commit reviewed changes and start from a clean checkout")
    commit = git("rev-parse", "--verify", "HEAD^{commit}").strip()
    contents = read_tree(commit)
    required = ROOT_FILES | {f"skills/{name}/SKILL.md" for name in install.NAMES}
    required.update(p.relative_to(ROOT).as_posix() for p in validate.showcase_files() | validate.FRAMES)
    required.add("skills/roblox-vfx/frames/index.md")
    required.update("docs/images/gui/" + n for n in validate.GUI_CAPTURES)
    required.update(p.relative_to(ROOT).as_posix() for p in validate.EXAMPLE_FILES)
    required.update("docs/images/archive/" + n for n in validate.ILLUSTRATIONS)
    if not required <= contents.keys():
        raise ValueError("Missing release inputs")
    return commit, contents


def migrations():
    # No checkout or execution of historical code. A missing tag fails the check explicitly.
    for tag, known in (("v0.3.0", install.V03), ("v0.4.0", install.V04)):
        commit = git("rev-parse", "--verify", f"refs/tags/{tag}^{{commit}}").strip()
        contents = read_tree(commit, *(f"skills/{name}" for name in known))
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp).resolve()
            root = folder / "skills"
            for name, (_, body) in contents.items():
                path = folder / name
                if path.suffix in (".md", ".luau", ".py", ".yaml", ".yml"):
                    body = body.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")
                path.parent.mkdir(parents=True, exist_ok=True)
                with path.open("xb") as stream:
                    stream.write(body)
            if any(install.inspect_skill(root / name).version != tag for name in known):
                raise ValueError(f"Legacy detection failed for {tag}")
            with contextlib.redirect_stdout(io.StringIO()):
                install.perform("update", root, install.NAMES)
                install.perform("check", root, install.NAMES)
            backups = list(folder.glob(".roblox-skills-*/*"))
            if (len(backups) != len(known)
                    or {old.name: install.digest(old) for old in backups} != known):
                raise ValueError(f"Backup mismatch for {tag}")
            print(f"{tag} CRLF migration passed, {len(backups)} verified backups")


def write_archive(path, commit, contents, prefix=PREFIX + "/"):
    # STORE avoids compression differences between operating systems and zlib versions.
    with zipfile.ZipFile(path, "x") as archive:
        archive.comment = commit
        for name, (mode, body) in sorted(contents.items()):
            check_name(name)
            info = zipfile.ZipInfo(prefix + name, date_time=(1980, 1, 1, 0, 0, 0))
            info.create_system = 3
            info.external_attr = mode << 16
            archive.writestr(info, body)


def unpack_verified(path, commit, contents, target, prefix=PREFIX + "/"):
    # Read only our own generated package. Never use archive paths to choose destinations.
    with zipfile.ZipFile(path) as archive:
        if archive.comment != commit or archive.namelist() != [
            prefix + name for name in sorted(contents)
        ]:
            raise ValueError("Unexpected archive inventory or commit")
        for name, (mode, body) in sorted(contents.items()):
            check_name(name)
            info = archive.getinfo(prefix + name)
            if info.file_size != len(body) or info.external_attr >> 16 != mode:
                raise ValueError(f"Archive metadata differs: {name}")
            if archive.read(info) != body:
                raise ValueError(f"Archive payload differs: {name}")
            dest = target / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            with dest.open("xb") as output:
                output.write(body)


def clean_install(folder):
    project = folder.parent / "fresh install"
    single = ["--skill", "roblox-gui-design"]
    for source, action, flags in (
        (folder, "install", single), (folder, "check", single),
        (folder, "install", ["--client", "both"]), (ROOT, "check", ["--client", "both"]),
    ):
        subprocess.run(
            [sys.executable, "-I", "-B", source / "scripts/install.py",
             action, "--project", project, *flags],
            cwd=folder, check=True, timeout=180, stdout=subprocess.DEVNULL,
        )


def build(out):
    commit, source = snapshot()
    compact = {k: v for k, v in source.items() if k in COMPACT or k.startswith("skills/")}
    plugin = {k: v for k, v in source.items() if k in NOTICES or k == PLUGIN or k.startswith("skills/")}
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp).resolve()
        checksums = {}
        for suffix, inputs in (("", compact), ("-source", source), ("-claude", plugin)):
            archive = work / f"{PREFIX}{suffix}.zip"
            prefix = "" if suffix == "-claude" else PREFIX + "/"
            write_archive(archive, commit, inputs, prefix)
            verify = work / archive.stem
            unpack_verified(archive, commit, inputs, verify / "package", prefix)
            if suffix != "-claude":
                clean_install(verify / "package")
            with archive.open("rb") as stream:
                checksum = hashlib.file_digest(stream, "sha256").hexdigest()
            checksums[archive.name] = checksum
            print(f"Verified {archive.name} ({len(inputs)} files)")
        lines = [f"{digest}  {name}\n" for name, digest in checksums.items()]
        if out is not None:
            install.reject_links(out.absolute())
            dest = out.resolve()
            if dest.is_relative_to(ROOT) and not dest.is_relative_to(ROOT / ".scratch"):
                raise ValueError("Use a fresh directory outside the checkout or under .scratch")
            dest.mkdir(parents=True, exist_ok=False)
            for name, expected in checksums.items():
                with (work / name).open("rb") as src, (dest / name).open("xb") as target:
                    shutil.copyfileobj(src, target)
                with (dest / name).open("rb") as stream:
                    if hashlib.file_digest(stream, "sha256").hexdigest() != expected:
                        raise ValueError(f"Written release file differs: {name}")
            with (dest / "SHA256SUMS").open("x", encoding="ascii", newline="\n") as manifest:
                manifest.writelines(lines)
        print("".join(lines), end="")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    target = parser.add_mutually_exclusive_group(required=True)
    target.add_argument("--output", type=Path, help="New directory for ZIPs and SHA256SUMS")
    target.add_argument("--check", action="store_true", help="Test all archives in temporary storage")
    target.add_argument(
        "--check-migrations", action="store_true",
        help="Reconstruct historical Windows-style skill trees and verify upgrades (needs local tags)",
    )
    try:
        args = parser.parse_args()
        if args.check_migrations:
            migrations()
        else:
            build(args.output)
    except (ValueError, OSError, subprocess.SubprocessError, zipfile.BadZipFile) as error:
        sys.exit(f"Release stopped: {error}")
