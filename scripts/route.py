"""Recommend an ordered set of standalone skills. Does not activate an agent or modify Studio."""

import argparse
import json
import re
from typing import NamedTuple


class Step(NamedTuple):
    name: str
    pattern: str
    owns: str
    verify: str


# Order is also the handoff order. Select only steps supported by the task or an explicit bundle.
SCREEN_TERMS = (
    r"ui|gui|hud|screengui|playergui|safe areas?|scrolling|localization|focus|accessibility|"
    r"arayüz(?:ü)?|menü(?:sü)?|envanter(?:i)?|mağaza(?:sı)?|buton(?:lar[ı]?)?|"
    r"günlük ödül(?:ler)?|ödül ekranı|ayarlar paneli|can barı"
)
STEPS = (
    Step("roblox-3d-modeling", r"3d (?:models?|modell?ing|assets?)|(?:weapon|boss|sword|character) model|mesh(?:es|parts?)?|editablemesh|blender|uvs?|pbr|materials?|gltf|fbx",
         "Review the six references and model the requested asset with Blender and Roblox Studio",
         "Check that the model matches the requested subject and style."),
    Step("roblox-vfx", r"vfx|particles?|particleemitters?|shock ?waves?|auras?|beams?|trails?|visual effects?|"
         r"flipbooks?|muzzle flash(?:es)?|telegraphs?|spark bursts?|dust plumes?|smoke puffs?|"
         r"portal effects?|shield effects?|weather effects?|exhaust flames?|healing pulses?|"
         r"speed lines?|tracer rounds?|hit sparks?|rain splashes|efekt(?:i|ler|leri|ini|lerini)?|vfx(?:i|ler|leri)?|görsel efektler?|"
         r"sword (?:slashes|slash|effects?)|magic effects?|fire effects?|explosions?|kılıç izi|kilic izi",
         "Use the frame library to design the requested effect in Roblox Studio",
         "Compare onset, peak and fade in Play. Adapt VFX Studio presets when useful."),
    Step("roblox-gui-design", SCREEN_TERMS + r"|menus?|shops?|inventor(?:y|ies)|interfaces?|layouts?|buttons?|tweens?|rebirth|tooltips?|sliders?|tactile|bevels?|counter animation",
         "Build the requested GUI with Roblox Studio and available artwork",
         "Check the artwork, interactions and language against the user's request."),
)
NAMES = tuple(step.name for step in STEPS)
MESH, FX, GUI = NAMES
CONTEXT = (
    r"roblox|luau|rbxlx?|r6|r15|motor6d|screengui|playergui|remoteevent|remotefunction|"
    r"editablemesh|meshpart|studio mcp|mcp studio"
)
ASSET_BRIEF = (
    r"3d (?!ui\b|gui\b|hud\b|vfx\b|effects?\b|efekt\w*\b|animation\b|animasyon\w*\b|arayüz\w*\b)\w+|"
    r"(?:anime|stylized|cartoon|low poly|voxel|realistic|stud) "
    r"(?:humanoid|character|creature|vehicle|robot|statue|furniture|prop|building|animal|chair)|"
    r"modelle(?:me)?|(?<!veri )(?<!dil )modeli(?:ni|nden|ne)?|"
    r"(?:character|weapon|box|boss|sword|creature|vehicle|furniture|building|prop|robot|animal|"
    r"stylized|realistic|voxel|low poly) models?|"
    r"(?:model|sculpt) (?:an?|the) \w+|"
    r"(?:model|sculpt) (?:stylized |realistic |modular |low poly )?"
    r"(?:chair|car|box|weapon|vehicle|house|building|creature|character|animal|robot|statue|asset|prop)|"
    r"(?:concept art|reference (?:image|sheet)) to (?:3d|mesh)|"
    r"(?:referanstan|görselden|fotoğraftan) (?:3d )?model(?:le|leme|i)?"
)
LOGIC = r"(?:server|backend|logic) only"
NO_UI = r"(?:without|no) (?:gui|ui|hud)|(?:gui|ui|hud|arayüz) (?:olmadan|istemiyorum)"


def matches(pattern, task):
    return re.search(r"\b(?:" + pattern + r")\b", task) is not None


TOOLS = {
    "Blender": ({MESH, FX}, "Inspect the local executable, rig, pivots and export format"),
    "Codex Image Gen": ({GUI}, "Generate the artwork needed for the requested interface"),
    "Figma": ({GUI}, "Check draft access and editable components"),
    "VFX Studio": ({FX}, "Inspect available presets and textures inside Roblox Studio"),
    "Roblox Studio": (set(NAMES), "Identify the local target and verify in Play"),
}


def recommend(description, include=(), exclude=(), available=None, client="codex"):
    """Use a fixed vocabulary. Never turn the prompt into a path, command or output string."""
    include, exclude = set(include), set(exclude)
    if (include | exclude) - set(NAMES) or include & exclude:
        raise ValueError("Use known skill names without conflicting overrides")
    task = re.sub(r"[\W_]+", " ", description.casefold().replace("\u0307", "")).strip()
    if not task:
        raise ValueError("Supply a task description")
    asset = matches(ASSET_BRIEF, task) or (
        matches(CONTEXT, task)
        and re.search(r"\b\w+ models?$", task) is not None
        and not matches(r"(?:data|language|ai|pricing|business|security|camera) models?", task)
    )
    creative = asset or matches(
        r"vfx(?:i|ler|leri)?|sword slash|kılıç izi|kilic izi", task
    ) or (
        matches(r"make|build|create|design|add|yap|yapar|oluştur|olustur|hazırla|tasarla|ekle", task)
        and (matches(STEPS[1].pattern, task) or matches(STEPS[2].pattern, task))
    )
    other_platform = matches(r"unity|unreal|godot|after effects|houdini|android|ios|website|web app", task)
    context = (matches(CONTEXT, task) or (creative and not other_platform)) and not matches(
        r"non roblox|not roblox|outside roblox", task
    )
    chosen = {}
    if context and not matches(LOGIC, task):
        for step in STEPS:
            if matches(step.pattern, task):
                chosen[step.name] = "Task vocabulary"
        if asset:
            chosen[MESH] = "3D asset"
        if matches(r"(?:without|no) (?:vfx|effects)|(?:vfx|efekt) (?:olmadan|istemiyorum)", task):
            chosen.pop(FX, None)
        if matches(NO_UI, task):
            chosen.pop(GUI, None)

    for name in include:
        chosen[name] = "Explicit inclusion"
    plan = []
    for step in STEPS:
        if step.name in chosen and step.name not in exclude:
            plan.append({
                "skill": step.name,
                "entry": f"skills/{step.name}/SKILL.md",
                "reason": chosen[step.name],
                "owns": step.owns,
                "verify": step.verify,
            })
    skills = {step["skill"] for step in plan}
    tools = []
    for name, (owners, check) in TOOLS.items():
        if not skills.intersection(owners):
            continue
        if name == "Figma" and not matches("figma", task):
            continue
        if name == "Codex Image Gen" and client == "claude":
            continue
        state = "inspect" if available is None else ("available" if name in available else "missing")
        tools.append({"tool": name, "status": state, "check": check})
    return {
        "tools": tools,
        "kind": "recommendation",
        "recognized_context": context,
        "steps": plan,
        "omitted": sorted(exclude & chosen.keys()),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("task")
    parser.add_argument("--client", choices=("codex", "claude"), default="codex")
    for flag in ("--include", "--exclude"):
        parser.add_argument(flag, choices=NAMES, action="append", default=[])
    parser.add_argument("--available", action="append", choices=TOOLS, help="Reported tool inventory")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    try:
        plan = recommend(args.task, args.include, args.exclude, args.available, args.client)
    except ValueError as error:
        parser.error(str(error))
    if args.json:
        print(json.dumps(plan, indent=2))
        return
    print("Suggested reading order only. Check the authorized scope before editing.")
    if not plan["steps"]:
        print("No match. Mention Roblox and the specific task or use --include.")
    for i, step in enumerate(plan["steps"], 1):
        print(f'{i}. {step["entry"]} ({step["reason"]})')
        print(f'   {step["owns"]}. {step["verify"]}')
    for tool in plan["tools"]:
        print(f'{tool["tool"]} ({tool["status"]}) — {tool["check"]}')
    if plan["omitted"]:
        print("Review coverage after excluding " + ", ".join(plan["omitted"]))


if __name__ == "__main__":
    main()
