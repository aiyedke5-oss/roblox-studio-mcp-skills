"""Validate the working tree, including new files. Run from any directory with the QA tools on PATH."""

import hashlib
import json
import os
import re
import shutil
import subprocess
import tempfile
import zlib
from pathlib import Path
from urllib.parse import unquote, urlsplit

import yaml

ROOT = Path(__file__).resolve().parents[1]
SKILLS = ROOT / "skills"
EXPECTED = {
    "roblox-gui-design",
    "roblox-3d-modeling",
    "roblox-vfx",
}


class UniqueLoader(yaml.SafeLoader):
    def construct_mapping(self, node, deep=False):
        result = super().construct_mapping(node, deep)
        if len(result) != len(node.value):
            raise ValueError("Duplicate YAML key")
        return result


def check(test, message):
    if not test:
        raise ValueError(message)


def run(*args):
    subprocess.run(args, cwd=ROOT, check=True)


def metadata(folder):
    entry = (folder / "SKILL.md").read_text(encoding="utf8")
    match = re.fullmatch(r"---\n(.+?)\n---\n(.+)", entry, re.DOTALL)
    check(match and match[2].strip(), f"Missing frontmatter or body in {folder}")
    fm = yaml.load(match[1], Loader=UniqueLoader)
    check(isinstance(fm, dict) and {"name", "description"} <= fm.keys(), folder)
    check(
        not fm.keys()
        - {"name", "description", "license", "compatibility", "metadata", "allowed-tools"},
        folder,
    )
    name = folder.name
    check(
        fm["name"] == name and len(name) <= 64 and re.fullmatch("[a-z0-9]+(-[a-z0-9]+)*", name),
        folder,
    )
    desc = fm["description"]
    check(
        isinstance(desc, str) and 1 <= len(desc.strip()) <= 1024 and not re.search("[<>]", desc),
        folder,
    )
    if "metadata" in fm:
        check(
            isinstance(fm["metadata"], dict)
            and all(isinstance(v, str) for pair in fm["metadata"].items() for v in pair),
            folder,
        )
    for k in ("license", "compatibility", "allowed-tools"):
        if k in fm:
            check(isinstance(fm[k], str) and fm[k].strip(), folder)
    check(len(fm.get("compatibility", "")) <= 500, folder)
    if name in EXAMPLE_SETS:
        examples = EXAMPLE_SETS[name]
        files = {p.relative_to(folder).as_posix() for p in folder.rglob("*") if p.is_file()}
        check(files == {"SKILL.md", *examples}, f"Unexpected or missing content in {name}")
        return desc
    cfg = yaml.load((folder / "agents/openai.yaml").read_text(encoding="utf8"), Loader=UniqueLoader)
    ui = cfg["interface"]
    check(isinstance(ui["display_name"], str) and ui["display_name"].strip(), folder)
    check(
        isinstance(ui["short_description"], str) and 25 <= len(ui["short_description"]) <= 64,
        folder,
    )
    if "default_prompt" in ui:
        check("$" + name in ui["default_prompt"], folder)
    if "policy" in cfg:
        check(isinstance(cfg["policy"]["allow_implicit_invocation"], bool), folder)
    check((folder / "frames/index.md").is_file(), folder)
    return desc


# Flag likely private machine paths or contact addresses without logging the match.
PRIVATE = re.compile(
    rb"(?i)(?:[a-z]:[\\/]+users[\\/]+|/(?:home|users)/)[\w.-]+[\\/]"
    rb"|[\w.+-]+@[\w.-]+\.[a-z]{2,}\b"
)


# Limit larger PNGs to the reviewed trial art and approved Studio captures.
ILLUSTRATIONS = {
    "Atlas.png": "aac6871bff4c163624a1a70a71ad076d8da48715d33a0d6048d08b5ead0d2ae1",
    "Couriers.png": "f0b49608197338555fe2ff845e8cd9f9a3f9972d332bc52bd35daeb4a1f4c94a",
    "Finishes.png": "4d03eabaeba72c657ac4f3a95064b41f0971c5fb00601aa20b4a75f4d7c8af1b",
    "Icons.png": "0eaf7774db498f45ac9b912dafd3dce3d8d687f95be9c4105d96512821ce61b7",
    "Paper.png": "519dac5e1bff2df01d4c9d5f6fe3cb2e9529079c5855f3b1f38e0a4aed464560",
    "Stud.png": "f7d01656ddb7061b8cf47018045cc9850ae1c5102dca3be0c5b67de420222b55",
    "Valley.png": "24b56a58145c0486297522a3889d5c7bc89c252f19d9d3f4ad1136377e7e18ae",
}
GUI_CAPTURES = {
    "winter-pass.png": "6191696bf4f20b10fddb0f7edcdd837d099d449ba9b6630a4027e6c3557f0076",
    "pet-index.png": "c0377ac83e2970f902498507d5cb21daed7f1cd39149a771f00cbbf1d65e27fc",
    "daily-bonus.png": "7fabdb3e7565119128c0c07e2f3cfc0b7b5e4ad21eaa2ea1f1e5239d4642c6fc",
    "rebirth.png": "26994fee27be277f453d65fd984f85929ef342ec3b316eb1d57bb4c6a1fad814",
    "patch-notes.png": "2f7b707e2a11dbfd11da0b9a9e9004a2ae30c92e6792e3ba4cbecccfbfcc83b0",
    "daily-rewards.png": "fc4c59a6f587aa7092dfa034d90afbf276802bc8f273b7f0820c30d4ae11ad28",
    "pet-fusion.png": "04ceab01771e46e9c53f56a3a21f65046c54b3b9349223ab05f9bff93d08a4c7",
    "update-log.png": "2476445f1d806f168584520720c006c09f961e329a9c491160688195ffa14d7b",
    "hud.png": "d8a45f86df40456f06104bf35a8b3cb29203d697d106636e8ac15dc3422061be",
}


GUI_EXAMPLES = {
    "examples/01-update-log.png": "2f7b707e2a11dbfd11da0b9a9e9004a2ae30c92e6792e3ba4cbecccfbfcc83b0",
    "examples/02-daily-rewards.png": "7fabdb3e7565119128c0c07e2f3cfc0b7b5e4ad21eaa2ea1f1e5239d4642c6fc",
    "examples/03-rebirth.png": "26994fee27be277f453d65fd984f85929ef342ec3b316eb1d57bb4c6a1fad814",
    "examples/04-pet-index.png": "c0377ac83e2970f902498507d5cb21daed7f1cd39149a771f00cbbf1d65e27fc",
    "examples/05-winter-pass.png": "6191696bf4f20b10fddb0f7edcdd837d099d449ba9b6630a4027e6c3557f0076",
    "examples/06-daily-rewards-in-game.png": "fc4c59a6f587aa7092dfa034d90afbf276802bc8f273b7f0820c30d4ae11ad28",
    "examples/07-hud.png": "d8a45f86df40456f06104bf35a8b3cb29203d697d106636e8ac15dc3422061be",
    "examples/08-update-log-in-game.png": "142278e86b0b22542650adb10f8076956d5aa5f5e7fe6bbd93b5e4f25d554b24",
    "examples/09-evolution.png": "e6dd1693d2d5dc982649057f2b81536fdda88323dbe1ea3b58d4c3396b0adb76",
}


MODEL_EXAMPLES = {
    "examples/Colossus_Gorunusler.png": "0e27bb8a8e01b01650680a13e42163eaf5422fe865842ec56ceb117780373022",
    "examples/Gorunusler.png": "c3a65b1402868259b2229a3eb4ef059ebc1060244815b3a738c856556be48279",
    "examples/Griffin_Gorunusler.png": "d02d43c9d0ce6eb1c8042fd02c9835dbae527d4decca5b02ad8ebea4590f0624",
    "examples/Mimic_Chest.png": "15c94238e72a8f8f1347ef70c9335e99aeb17908eaeb7a1e776671d96ec54dbc",
    "examples/Mimic_Gorunusler.png": "3acdc172c36642ca9fa4be8c8a283e9c3f08ee31094a13d189985f217a29b925",
    "examples/Pumpkin_King.png": "ab961d8dcee2e8263f9721fffde876a5c416e93154f3eebcd66b4df474e41792",
}
EXAMPLE_SETS = {
    "roblox-gui-design": GUI_EXAMPLES,
    "roblox-3d-modeling": MODEL_EXAMPLES,
}
EXAMPLE_FILES = {
    SKILLS / skill / key: digest
    for skill, examples in EXAMPLE_SETS.items()
    for key, digest in examples.items()
}


def showcase_files():
    root = ROOT / "showcase"
    shots = "claim daily details fusion locked result selection tooltip updates v2 v3 v4".split()
    known = {root / "screenshots" / (name + ".jpg") for name in shots}
    for name in ("daily", "fusion", "updates"):
        known.update({root / (name + ".mp4"), root / (name + ".gif")})
    known.update(root / "vfx" / (name + ".webp") for name in ("nova", "tutulma", "kor", "kutup"))
    return known


FRAME_ROOT = SKILLS / "roblox-vfx/frames"
CLIPS = {"tutulma": 604, "kutup": 448, "nova": 1120, "kor": 528}
FRAMES = {
    FRAME_ROOT / clip / f"{prefix}{n:06}.webp"
    for clip, count in CLIPS.items()
    for prefix, stride in (("", 1), ("sheet-", 16))
    for n in range(1, count + 1, stride)
}


def file_limit(path, *, data=None):
    if path in FRAMES:
        if data is None:
            check(path.stat().st_size <= 512 * 1024, path)
            data = path.read_bytes()
        check(data[:4] == b"RIFF" and data[8:16] == b"WEBPVP8 ", path)
        check(int.from_bytes(data[4:8], "little") + 8 == len(data), path)
        return 512 * 1024
    if path.is_relative_to(ROOT / "showcase") and path != ROOT / "showcase/README.md":
        check(path in showcase_files(), f"Unlisted media: {path}")
        if data is None:
            check(path.stat().st_size < 10_000_000, path)
            data = path.read_bytes()
        check(len(data) < 10_000_000, path)
        if path.suffix == ".gif":
            check(data[:6] == b"GIF89a" and data[-1:] == b";", path)
        elif path.suffix == ".webp":
            check(data[:4] == b"RIFF" and data[8:12] == b"WEBP", path)
            check(int.from_bytes(data[4:8], "little") + 8 == len(data), path)
            check(b"ANIM" in data and data.count(b"ANMF") > 1, path)
        elif path.suffix == ".mp4":
            check(data[4:8] == b"ftyp" and b"moov" in data and b"mdat" in data, path)
        else:
            check(data.startswith(b"\xff\xd8") and data.endswith(b"\xff\xd9"), path)
        return 10_000_000
    if path in EXAMPLE_FILES:
        expected = EXAMPLE_FILES[path]
        limit = (6 if path.is_relative_to(SKILLS / "roblox-3d-modeling") else 3) * 1024 * 1024
    elif path == ROOT / "docs/images/community/tiktok-feature.png":
        # Only this reviewed screenshot exceeds the default 512 KiB limit.
        expected = "9f2abc3df7dd1cb782a2105759baa33d088a2a8286fffc70e083b606a8b83cff"
        limit = 544_502
    elif path.is_relative_to(ROOT / "docs/images/gui"):
        check(path.parent == ROOT / "docs/images/gui" and path.name in GUI_CAPTURES, path)
        expected = GUI_CAPTURES[path.name]
        limit = (3 if path.name in {"winter-pass.png", "daily-bonus.png"} else 2) * 1024 * 1024
    elif path.parent == ROOT / "docs/images/archive" and path.name in ILLUSTRATIONS:
        expected, limit = ILLUSTRATIONS[path.name], 3 * 1024 * 1024
    else:
        return 512 * 1024
    if data is None:
        check(path.stat().st_size <= limit, path.name)
        data = path.read_bytes()
    check(len(data) <= limit and hashlib.sha256(data).hexdigest() == expected, path.name)
    return limit


def privacy_check(path, *, data=None):
    if data is None:
        data = path.read_bytes()
    if path in FRAMES:
        # Only one compressed VP8 image. No text, EXIF or subsequent chunks.
        size = int.from_bytes(data[16:20], "little")
        check(data[:4] == b"RIFF" and data[8:16] == b"WEBPVP8 ", path)
        check(data[23:26] == bytes.fromhex("9d012a") and len(data) == 20 + size + size % 2, path)
        check(size % 2 == 0 or data[-1] == 0, path)
        return
    if path.suffix.lower() != ".png":
        check(not PRIVATE.search(data), f"Review possible private data in {path.name}")
        return
    # Compressed pixel streams can match short email patterns by accident.
    # Reject free-form text, EXIF, foreign chunks and trailing data outright.
    check(data.startswith(b"\x89PNG\r\n\x1a\n"), path.name)
    allowed = {b"IHDR": 13, b"sRGB": 1, b"gAMA": 4, b"pHYs": 9, b"IEND": 0}
    pos = 8
    pixels = False
    while pos + 12 <= len(data):
        length = int.from_bytes(data[pos : pos + 4], "big")
        kind = data[pos + 4 : pos + 8]
        end = pos + 8 + length
        check(end + 4 <= len(data), path.name)
        check(kind == b"IDAT" or allowed.get(kind) == length, f"Review PNG metadata in {path.name}")
        check(
            zlib.crc32(data[pos + 4 : end]) == int.from_bytes(data[end : end + 4], "big"), path.name
        )
        check((pos == 8) == (kind == b"IHDR"), path.name)
        pixels |= kind == b"IDAT" and length > 0
        pos = end + 4
        if kind == b"IEND":
            check(pixels and pos == len(data), path.name)
            return
    raise ValueError(f"Incomplete PNG in {path.name}")


def inspect_files(files, scratch):
    paths = {p.relative_to(ROOT).as_posix() for p in files}
    edges = {}
    luau = []
    for path in files:
        ancestors = (ROOT / rel for rel in reversed(path.relative_to(ROOT).parents))
        check(
            not any(parent.is_junction() or parent.is_symlink() for parent in ancestors)
            and not path.is_symlink()
            and path.resolve().is_relative_to(ROOT),
            path,
        )
        check(0 < path.stat().st_size <= file_limit(path), f"Empty or oversized file {path}")
        privacy_check(path)
        if path.suffix == ".json":
            json.loads(path.read_text(encoding="utf8"))
        if path.suffix not in (".md", ".yml", ".yaml", ".py", ".luau", ".sh", ".ps1"):
            continue
        body = path.read_text(encoding="utf8")
        check(
            body.strip()
            and not re.search(r"(?im)^\s*(?:\[TODO:|TODO\s*$|TBD\s*$|placeholder\s*$)", body),
            path,
        )
        if path.is_relative_to(SKILLS):
            check("[TODO:" not in body, path)
        if path.name == "SKILL.md" and path.parent.name in EXAMPLE_SETS:
            links = re.findall(r"\]\(([^)]+)\)", body)
            check(sorted(links) == sorted(EXAMPLE_SETS[path.parent.name]), path)
        if path.suffix == ".luau":
            luau.append(path)
        if path.suffix != ".md":
            continue
        edges[path] = []
        for code in re.findall(r"```(?:luau|lua)\n(.*?)\n```", body, re.DOTALL):
            block = scratch / f"snippet-{len(luau)}.luau"
            block.write_text(code, encoding="utf8")
            luau.append(block)
        for ref in re.findall(r"\]\(([^)\s]+)\)", body):
            url = urlsplit(ref)
            if url.scheme in ("https", "mailto") or not url.path:
                continue
            dest = (path.parent / unquote(url.path)).resolve()
            scope = (
                SKILLS / path.relative_to(SKILLS).parts[0] if path.is_relative_to(SKILLS) else ROOT
            )
            check(
                dest.is_relative_to(scope) and dest.relative_to(ROOT).as_posix() in paths,
                f"{path} -> {ref}",
            )
            edges[path].append(dest)
    for name in EXPECTED:
        folder = SKILLS / name
        pending = [folder / "SKILL.md"]
        found = set()
        while pending:
            node = pending.pop()
            if node not in found:
                found.add(node)
                pending.extend(edges.get(node, []))
        for p in files:
            if p.is_relative_to(folder) and p.suffix in (
                ".md", ".luau", ".jpg", ".png", ".py", ".json"
            ):
                check(p in found, f"Unreachable from SKILL.md: {p}")
    return luau


def scan_secrets(files):
    # Mirror precisely what we validated, including untracked candidates. Git-ignored
    # scratch files, tool installs and local test captures do not belong in the scan.
    with tempfile.TemporaryDirectory() as directory:
        stage = Path(directory).resolve()
        for path in files:
            relative = path.relative_to(ROOT)
            check(relative.parts[0] != ".scratch", "Private scratch files are tracked")
            check(path.name not in {".gitleaks.toml", ".gitleaksignore"}, "Unexpected scan override")
            target = stage / relative
            target.parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(path, target)
        env = {k: v for k, v in os.environ.items() if not k.upper().startswith("GITLEAKS_")}
        subprocess.run(
            ["gitleaks", "dir", "--redact", "--no-banner", "--ignore-gitleaks-allow", "."],
            cwd=stage, env=env, timeout=120, check=True,
        )


def main():
    listing = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=ROOT
    )
    deleted = set(subprocess.check_output(["git", "ls-files", "-z", "--deleted"], cwd=ROOT).split(b"\0"))
    files = [ROOT / s.decode("utf8") for s in listing.split(b"\0") if s and s not in deleted]
    check({d.name for d in SKILLS.iterdir() if d.is_dir()} == EXPECTED, "Unexpected skill set")
    descriptions = {metadata(SKILLS / n) for n in EXPECTED}
    check(len(descriptions) == len(EXPECTED), "Duplicate descriptions")
    check({p for p in files if p.is_relative_to(FRAME_ROOT)} == FRAMES | {FRAME_ROOT / "index.md"},
          "Unexpected or missing VFX frame")
    check(showcase_files() <= set(files), "Missing showcase media")
    for name in ILLUSTRATIONS:
        check(ROOT / "docs/images/archive" / name in files, f"Missing archived artwork: {name}")
    if __package__:
        from .install import NAMES
    else:
        from install import NAMES

    check(set(NAMES) == EXPECTED and len(NAMES) == len(EXPECTED), "Installer catalog differs")
    readme = (ROOT / "README.md").read_text(encoding="utf8")
    for skill in EXPECTED:
        check(f"](skills/{skill}/SKILL.md)" in readme, f"Not in catalog: {skill}")
    with tempfile.TemporaryDirectory() as tmp:
        units = inspect_files(files, Path(tmp))
        print(f"{len(EXPECTED)} skills, {len(files)} files, {len(units)} Luau units", flush=True)
        # Keep fully qualified command lines below Windows process limits.
        for index in range(0, len(units), 60):
            run("luau-compile", "--null", *units[index : index + 60])
    if units:
        run("stylua", "--check", "skills", "tests")
    run("actionlint", ".github/workflows/validate.yml")
    scan_secrets(files)
    print("Static checks passed. Studio was not run by this command.")


if __name__ == "__main__":
    main()
