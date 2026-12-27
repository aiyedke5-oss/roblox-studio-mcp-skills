"""Fetch pinned upstream x64 QA tools into a caller-selected, empty directory."""

import hashlib
import io
import platform
import sys
import tarfile
import urllib.request
import zipfile
from pathlib import Path

MAX_ARCHIVE = 64 * 1024**2
MAX_EXECUTABLE = 128 * 1024**2

# Each entry pairs upstream release archives with their published SHA-256 digests.
RELEASES = {
    "luau-lang/luau/0.751": (
        ("luau", "luau-analyze", "luau-compile"),
        ("luau-ubuntu.zip", "5078ded062b0fbc9a9250974b4bcaa6cd10886c24ca4cefa75ef6ab6bd4af1e9"),
        ("luau-windows.zip", "07381c4c45006cbf4e26082729163ad89a7dea41430430c5dbb1322ab99e1752"),
    ),
    "JohnnyMorganz/StyLua/v2.7.0": (
        ("stylua",),
        ("stylua-linux-x86_64.zip", "0614b17b21f02f8ac6f39723c5a2f1920c3421ecefa4e5a79e0e7a871d821849"),
        (
            "stylua-windows-x86_64.zip",
            "137708771affeb81cafae6f16fdc34c8c180a9948f7fb1782379bc46edc43c50",
        ),
    ),
    "rhysd/actionlint/v1.7.12": (
        ("actionlint",),
        (
            "actionlint_1.7.12_linux_amd64.tar.gz",
            "8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8",
        ),
        (
            "actionlint_1.7.12_windows_amd64.zip",
            "6e7241b51e6817ea6a047693d8e6fed13b31819c9a0dd6c5a726e1592d22f6e9",
        ),
    ),
    "gitleaks/gitleaks/v8.30.1": (
        ("gitleaks",),
        (
            "gitleaks_8.30.1_linux_x64.tar.gz",
            "551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb",
        ),
        (
            "gitleaks_8.30.1_windows_x64.zip",
            "d29144deff3a68aa93ced33dddf84b7fdc26070add4aa0f4513094c8332afc4e",
        ),
    ),
}


def read_limited(stream, limit):
    data = stream.read(limit + 1)
    if len(data) > limit:
        raise ValueError("QA download or executable exceeds its size limit")
    return data


def install(target):
    if platform.machine().lower() not in ("x86_64", "amd64") or sys.platform not in ("win32", "linux"):
        raise SystemExit(
            "Supply native Luau, StyLua, actionlint and Gitleaks on PATH for this platform."
        )
    if ".." in target.parts or any(p.is_symlink() or p.is_junction() for p in target.absolute().parents):
        raise ValueError("Use an unlinked destination without '..'")
    target.mkdir(parents=True, exist_ok=False)
    windows = sys.platform == "win32"
    for release, (names, linux_asset, windows_asset) in RELEASES.items():
        repo, tag = release.rsplit("/", 1)
        archive, digest = windows_asset if windows else linux_asset
        url = f"https://github.com/{repo}/releases/download/{tag}/{archive}"
        print(f"Verifying {archive}", flush=True)
        with urllib.request.urlopen(url, timeout=60) as response:
            if not response.geturl().startswith("https://"):
                raise ValueError("Refusing non-HTTPS redirect")
            data = read_limited(response, MAX_ARCHIVE)
        if hashlib.sha256(data).hexdigest() != digest:
            raise SystemExit(f"Checksum mismatch for {archive}")
        zipped = archive.endswith(".zip")
        stream = io.BytesIO(data)
        with zipfile.ZipFile(stream) if zipped else tarfile.open(fileobj=stream) as bundle:
            for name in names:
                dest = target / (name + (".exe" if windows else ""))
                # Only read an exact expected member. No archive paths reach the filesystem.
                if zipped:
                    member = bundle.getinfo(dest.name)
                    src = bundle.open(member)
                else:
                    member = bundle.getmember(dest.name)
                    if not member.isfile():
                        raise ValueError(f"Expected a regular file for {name}")
                    src = bundle.extractfile(member)
                with src:
                    payload = read_limited(src, MAX_EXECUTABLE)
                with dest.open("xb") as out:
                    out.write(payload)
                dest.chmod(0o755)


if __name__ == "__main__":
    install(Path(sys.argv[1]))
