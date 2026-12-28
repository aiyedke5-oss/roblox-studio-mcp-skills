---
name: roblox-character-animation
description: Author, import, layer and debug Roblox rig motion. Use for R6, R15, custom rigs, Blender actions, Animation Graphs, IK, locomotion, combat clips, vehicles, first-person arms and interrupted playback.
---

# Animate a Roblox rig

## Blender action production

For authored multi-joint movement, first inspect the available Blender version and target skeleton. Record a reference pass with frame numbers, stance contacts, weight changes, weapon tip positions, recovery and cue onset. Use the actor's own dimensions. Preserve their actual avatar and default locomotion when only the weapon is in scope.

This standalone example targets Blender 5.2. Use [compose.py](scripts/compose.py) to generate a new editable armature and [bake.py](scripts/bake.py) to export an evaluated action bank. Run in a fresh directory from the skill folder.

```sh
blender -b --factory-startup --python-exit-code 1 -P scripts/compose.py -- --dest Study
blender -b Study/Breakwater.blend --python-exit-code 1 -P scripts/bake.py -- --review Study
```

- Adjust FK torso twist, shoulder fan and elbow bend separately. Pre-bend knees so the two-link leg IK has a consistent solution. Move sole controls along the ground during the support phase by the inverse travel distance. Check the toe and heel in the side view. Retest stride length per avatar scale.
- The scene uses 100 fps and clamped Bézier handles. Space the preparation, strike and recovery asymmetrically. Inspect the Graph Editor at direction reversals and mark clip/name, name/Open and name/End. For locomotion omit Open and repeat the first pose at End. Keep marker frames even when they land between samples. Save a new copy before rebaking into a fresh directory.
- The exporter removes the parent deformation and rest basis, maps Blender axes to X,Z,−Y and stores translations and normalized quaternions as signed 16-bit values scaled by 30000. Sole error is a solver check. Measure actual support-foot drift in Studio separately.
- Place [Dancer](assets/templates/Dancer.luau) and the generated Breakwater module side by side. Create one bank with `local api = require(T.Dancer)(require(T.Breakwater))`. Call `api.bind(rig, aliases, onMarker)` once per actor. The returned controller supports `play("Slash", workspace:GetServerTimeNow(), 2)` and `destroy()`. R6 folds missing joints into parents. For a compatible custom hierarchy, map actual joint names to slot names. Different pivots or proportions require a separate retarget pass.
- For native Studio preview use `api.sequence(rig, "Slash1", aliases)` and local AnimationClipProvider registration, then play on an Animator on an unbound copy. Check time, markers and the moving hand. Deduplicate marker side effects per action, label and actor. Keep server damage independent of callbacks. Inspect the arm, grip and tip together during load, equip, strike, cancellation and respawn. Mount at RightGripAttachment with the attachment orientation intact, and center thin block grips inside the palm. Never replace a player's avatar to fit a prop.

1. Identify the acting model, motion owner, starting pose, contacts, exit pose, permitted assets and interruption rules. Inspect the actual spawned joints and current animation controller. Match the intended place with `list_roblox_studios` and check `get_studio_state`. Work on a named duplicate in Edit for authoring. Keep the original rig and source clips intact.
2. For a new clip, joint mismatch, IK or retiming, follow [rig and clip authoring](references/authoring.md). For a skinned import, reproduce the [weighted wing transfer](references/transfer.md) in an empty Blender session, then verify the target rig separately. Check the live tool description and Roblox guidance before generation. External MCP animation generation can **publish assets automatically**. Prefer a local Studio preview when asset creation is outside scope.
3. For playback, use [graphs, layers and interruptions](references/playback.md). Drive reusable locomotion through graph parameters when available. Match the project's authority model. Give each action one owner and cancel it on replacement, unequip, stun, death or rig removal. The server validates combat outcomes independently of visual timing.
4. For an occasional one-shot with one cosmetic cue, place [PlayCue](assets/templates/PlayCue.luau) beside [CueGate](assets/templates/CueGate.luau) as ModuleScripts. Follow the call example in the playback guide. Use a separate path for looping footsteps.
5. Play the clip at normal and slow speed. Check contacts, loop boundaries, sliding, silhouette and return to locomotion. Cancel immediately before the marker and during recovery, then replay and respawn. Count cues, active tracks and surviving listeners. Verify client, server and an observer separately for replicated motion.

## Choose a motion driver

- For a reusable clip, key contacts on the intended skeleton. Give R6 its own shoulder and hip poses. On R15 use the elbow, wrist, knee and ankle to keep the hand or foot in place. On a custom rig check the joint's local axes and both endpoints before copying angles.
- For moving targets, measure reach and follow the [grip and foot placement exercise](references/authoring.md#test-a-moving-contact). Give the final pose of a joint to a single driver. A procedural offset written after IK can move a planted hand.
- For a short local combat overlay use [ActionPose](assets/templates/ActionPose.luau) and the [timing example](references/playback.md#layer-a-local-action). It drives named Motor6D and AnimationConstraint joints from a server timestamp. Skinned Bones require their own animation path. Author and test damage windows independently.

Report the rig, joint classes, asset or local sequence, controller path, changed layers, measured failures and cleanup. Distinguish a local preview from a published, accessible animation. Without Studio, give a source patch or asset handoff and mark playback unverified. See [sources](references/sources.md) for API and tool boundaries.
