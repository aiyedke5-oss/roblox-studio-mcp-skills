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
SCREEN_TERMS = r"ui|gui|hud|screengui|playergui|safe areas?|scrolling|localization|focus|accessibility"
STEPS = (
    Step("safe-mcp-world-building", r"maps?|terrain|biomes?|arenas?|lighting|world building|spawn points?",
         "Edit target, protected bounds and route geometry",
         "Check spawns, clearance and recovery state before placing actors."),
    Step("roblox-mesh-materials", r"mesh(?:es|parts?)?|editablemesh|blender|uvs?|pbr|materials?|gltf|fbx",
         "Asset shape, pivots, shading and colliders",
         "Compare scale, seams and collision against the placement contract."),
    Step("luau-server-authority", r"remotes?|remoteevents?|remotefunctions?|server validation|rate limits?|matchmaking",
         "One server request handler per action and validated player intent",
         "Reject untrusted fields and replay before consuming resources."),
    Step("roblox-datastore-profiles", r"datastores?(?:service)?|persistence|save data|autosaves?|profile leases?",
         "Private profile schema, receipts and serialized durable writes",
         "Inject an uncertain write and rejoin using a mock store."),
    Step("roblox-npc-pathfinding", r"npcs?|patrols?|pathfinding|navigation mesh|pathfindingservice|blocked routes?",
         "One route scheduler and movement owner per NPC",
         "Block a route, remove a target and check bounded recovery."),
    Step("roblox-combat-hitbox", r"hitbox(?:es)?|melee|parry|combos?|damage|attacks?|projectiles?",
         "Server attack window, target eligibility and damage",
         "Resolve each eligible rig once and retest cover and interruption."),
    Step("roblox-character-animation", r"r6|r15|rigs?|motor6d|keyframes?|locomotion|animation tracks?|inverse kinematics",
         "One rig playback controller and cosmetic markers",
         "Replace an action mid-marker and check for stale callbacks."),
    Step("roblox-vfx", r"vfx|particles?|particleemitters?|shock ?waves?|auras?|beams?|trails?|visual effects?|"
         r"flipbooks?|muzzle flash(?:es)?|telegraphs?|spark bursts?|dust plumes?|smoke puffs?|"
         r"portal effects?|shield effects?|weather effects?|exhaust flames?|healing pulses?|"
         r"speed lines?|tracer rounds?|hit sparks?|rain splashes|efekt(?:i|ler|leri)?",
         "Local presentation, effect lifetime and cancellation",
         "Check onset, peak, expiry and return to the resource baseline."),
    Step("roblox-ui-auto-layout", SCREEN_TERMS + r"|layouts?",
         "Screen composition, responsive layout and focus order",
         "Reach the final action at phone and desktop sizes."),
    Step("roblox-gui-design", r"buttons?|tweens?|rebirth|tooltips?|sliders?|tactile|bevels?|counter animation",
         "Component styling and input feedback inside that screen",
         "Interrupt a transition and confirm one activation after remount."),
    Step("roblox-performance-optimizer", r"performance|optimi[sz]\w*|profiling|frame spikes?|fps|p95|memory leaks?",
         "Matched measurement plan and resource budgets",
         "Capture before changes, replay the same inputs and report tail intervals."),
    Step("mcp-playtest-debugger", r"playtests?|debug\w*|regression|diagnos\w*|qa|runtime errors?|multiplayer|reproduce",
         "Evidence from a clean test session and teardown",
         "Record server and client observations separately and verify cleanup."),
)
NAMES = tuple(step.name for step in STEPS)
WORLD, MESH, SERVER, DATA, NPC, COMBAT, MOTION, FX, LAYOUT, GUI, PERF, TEST = NAMES
CONTEXT = (
    r"roblox|luau|rbxlx?|r6|r15|motor6d|screengui|playergui|remoteevent|remotefunction|"
    r"pathfindingservice|datastoreservice|editablemesh|meshpart|studio mcp|mcp studio"
)
ENCOUNTER = r"(?:combat|boss|raid) encounters?|(?:boss|raid) fights?|combat systems?"
ECONOMY = r"inventor(?:y|ies)|rewards?|crafting|shops?|quests?|equipment|progression|purchases?"
PREVIEW = r"(?:gui|ui|hud|visual|layout|preview|client) only|mockup|local preview"
LOGIC = r"(?:server|backend|logic) only"
NO_UI = r"(?:without|no) (?:gui|ui|hud)"


def matches(pattern, task):
    return re.search(r"\b(?:" + pattern + r")\b", task) is not None


TOOLS = {
    "Blender": ({MESH, MOTION, FX}, "Inspect the local executable, rig, pivots and export format"),
    "Figma": ({GUI, LAYOUT}, "Check draft access and editable components"),
    "VFX Studio": ({FX}, "Inspect the installed plugin and test a spare emitter"),
    "Roblox Studio": (set(NAMES), "Identify the local target and verify in Play"),
}


def recommend(description, include=(), exclude=(), available=None):
    """Use a fixed vocabulary. Never turn the prompt into a path, command or output string."""
    include, exclude = set(include), set(exclude)
    if (include | exclude) - set(NAMES) or include & exclude:
        raise ValueError("Use known skill names without conflicting overrides")
    task = re.sub(r"[\W_]+", " ", description.casefold()).strip()
    if not task or len(description) > 4096:
        raise ValueError("Supply a short task of up to 4096 characters")
    local_vfx = matches(r"vfx (?:yap|oluştur|hazırla|tasarla)", task) and not matches(
        r"unity|unreal|godot|after effects|houdini|blender", task
    )
    context = (matches(CONTEXT, task) or local_vfx) and not matches(
        r"non roblox|not roblox|outside roblox", task
    )
    chosen = {}

    def add(reason, *names):
        for name in names:
            chosen.setdefault(name, reason)

    if context:
        preview, logic = matches(PREVIEW, task), matches(LOGIC, task)
        omit_ui = logic or matches(NO_UI, task)
        for step in STEPS:
            if matches(step.pattern, task):
                add("Task term", step.name)
        if matches(r"(?:full|complete|entire) (?:roblox )?game", task) and not preview and not logic:
            add("Full game", WORLD, MESH, SERVER, PERF, TEST)
            if not omit_ui:
                add("Full game", LAYOUT, GUI)
        if matches(r"(?:detailed|textured|complete|full) (?:roblox )?(?:maps?|environment)", task):
            add("Environment art", WORLD, MESH, TEST)
        if matches(r"(?:character|weapon|boss|sword) model", task):
            add("Hero asset", MESH)
        if WORLD in chosen and not matches(SCREEN_TERMS, task):
            chosen.pop(LAYOUT, None)
        encounter = matches(ENCOUNTER, task) or (
            matches(r"boss|raid", task) and COMBAT in chosen and WORLD in chosen
        )
        if encounter and not preview:
            add("Encounter", WORLD, SERVER, NPC, COMBAT, PERF, TEST)
            if not logic:
                add("Encounter presentation", MOTION, FX)
                if not omit_ui:
                    add("Encounter HUD", LAYOUT, GUI)
        if matches(ECONOMY, task):
            if not omit_ui:
                add("Player interaction", LAYOUT, GUI)
            if not preview:
                add("Progression", SERVER, DATA, TEST)
        if matches(r"combat|boss attacks?|attack systems?", task) and not preview:
            add("Combat", COMBAT)
        if matches(r"animations?", task):
            if GUI not in chosen and LAYOUT not in chosen:
                add("Character motion", MOTION)
            elif MOTION not in chosen:
                add("UI motion", GUI)
        if COMBAT in chosen:
            add("Combat admission", SERVER)
        if matches(r"session only|no persistence|without persistence|no datastore", task):
            chosen.pop(DATA, None)
        if omit_ui:
            for name in (LAYOUT, GUI):
                chosen.pop(name, None)
        if logic:
            for name in (MOTION, FX):
                chosen.pop(name, None)
        if preview:
            for name in (SERVER, DATA, NPC, COMBAT):
                chosen.pop(name, None)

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
    production = matches(
        r"full|complete|entire|detailed|professional|overhaul|textured|model|vfx|"
        r"blender|figma|design system|flipbook|locomotion|choreography", task
    )
    tools = []
    production = production or FX in skills or (MOTION in skills and matches(r"animations?", task))
    for name, (owners, check) in TOOLS.items():
        if not production or not skills.intersection(owners):
            continue
        if name == "Figma" and not matches(r"figma|gui|interface|hud|design system|ui design|game", task):
            continue
        state = "inspect" if available is None else ("available" if name in available else "missing")
        tools.append({"tool": name, "status": state, "check": check})
    return {
        "tools": tools,
        "kind": "recommendation",
        "recognized_context": context,
        "steps": plan,
        "omitted": sorted(exclude & chosen.keys()),
        "baseline_before_edits": any(step["skill"] == PERF for step in plan),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("task")
    for flag in ("--include", "--exclude"):
        parser.add_argument(flag, choices=NAMES, action="append", default=[])
    parser.add_argument("--available", action="append", choices=TOOLS, help="Reported tool inventory")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    try:
        plan = recommend(args.task, args.include, args.exclude, args.available)
    except ValueError as error:
        parser.error(str(error))
    if args.json:
        print(json.dumps(plan, indent=2))
        return
    print("Suggested reading order only. Check the authorized scope before editing.")
    if not plan["steps"]:
        print("No match. Mention Roblox and the specific task or use --include.")
    if plan["baseline_before_edits"]:
        print("Record a matched performance baseline first.")
    for i, step in enumerate(plan["steps"], 1):
        print(f'{i}. {step["entry"]} ({step["reason"]})')
        print(f'   {step["owns"]}. {step["verify"]}')
    for tool in plan["tools"]:
        print(f'{tool["tool"]} ({tool["status"]}) — {tool["check"]}')
    if plan["omitted"]:
        print("Review coverage after excluding " + ", ".join(plan["omitted"]))


if __name__ == "__main__":
    main()
