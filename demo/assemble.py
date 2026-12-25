"""Print a reviewed, single-use Studio Edit command. No uploads or live services."""

import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SKILLS = HERE.parent / "skills"
UI = SKILLS / "roblox-ui-auto-layout/assets/templates"
MODULES = (
    "Theme",
    "IconRegistry",
    "ButtonAnimator",
    "PanelAnimator",
    "ConnectionCleanup",
    "ModalController",
    "NotificationController",
    "AssetPreloader",
    "ResponsiveLayout",
    "UILayoutValidator",
)


def source(path, images=None):
    body = path.read_text(encoding="utf8").rstrip()
    if images:
        for name, asset in zip(("atlas", "stud"), images, strict=True):
            if not re.fullmatch(r"[1-9][0-9]{0,18}", asset):
                raise ValueError("Pass positive decimal image IDs")
            body, matches = re.subn(
                rf'local {name} = "rbxassetid://[0-9]+"',
                f'local {name} = "rbxassetid://{asset}"',
                body,
            )
            if matches != 1:
                raise ValueError("Unexpected registry declaration")
        if images[0] == images[1]:
            raise ValueError("The atlas and tile must be different images")
        body, matches = re.subn(
            r'status = "[^"]+"',
            'status = "User-supplied IDs. Verify access, moderation and loading."',
            body,
        )
        if matches != 1:
            raise ValueError("Unexpected registry status")
    if "]===]" in body:
        raise ValueError(path)
    return "[===[" + body + "]===]"


def assemble(images=None):
    sources = []
    for module in MODULES:
        body = source(UI / (module + ".luau"), images if module == "IconRegistry" else None)
        sources.append(f'put("ModuleScript", ui, "{module}", {body})')
    limiter = SKILLS / "luau-server-authority/assets/templates/RateLimiter.luau"
    sources += [
        f'put("ModuleScript", server, "RateLimiter", {source(limiter)})',
        f'put("Script", server, "Shop", {source(HERE / "Shop.server.luau")})',
        f'put("LocalScript", client, "Controls", {source(HERE / "Controls.client.luau")})',
    ]
    for name in ("Scene", "Interface"):
        sources.append(
            f"local {name} = (function()\n{(HERE / (name + '.luau')).read_text(encoding='utf8')}\nend)()"
        )
    wrapper = (HERE / "Install.luau").read_text(encoding="utf8")
    assert wrapper.count("-- INSERT SOURCES") == 1
    return wrapper.replace("-- INSERT SOURCES", "\n".join(sources))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--images", nargs=2, metavar=("ATLAS_ID", "STUD_ID"))
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf8")
    try:
        print(assemble(args.images))
    except ValueError as exc:
        parser.error(str(exc))
