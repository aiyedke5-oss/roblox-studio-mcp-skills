---
name: roblox-character-animation
description: Author, import, layer and debug Roblox rig motion. Use for R6, R15, custom rigs, Blender actions, Animation Graphs, IK, locomotion, combat clips, vehicles, first-person arms and interrupted playback.
---

# Animate a Roblox rig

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
