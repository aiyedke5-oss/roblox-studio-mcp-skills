# Rig and clip authoring

## First prove the skeleton

- Record the root, joint names and classes, endpoints, rest pose, scale and one test pose. Compare a spawned character with the template. Check for duplicate joint names along different branches, a second rigid link across a moving joint or an anchored limb. Do a one-joint motion test before authoring a full action.
- **R6** has single-piece limbs. Stage reach from the shoulder with torso rotation and leg swing from the hip. Keep a dedicated R6 clip. **R15** can articulate elbows, wrists, knees and ankles. Check both small and tall avatars. Look for `AnimationConstraint` as well as `Motor6D` on actual rigs. The former exposes read-only compatibility aliases for C0, C1, Part0 and Part1. Leave RigAttachment frames and bind offsets alone during playback.
- **Custom rigid rig** — use a rooted tree with one intended animated joint per moving child. For a Motor6D sequence, nest Pose instances in joint order. In a Root → Door hinge, the top Pose is named Root and the subpose is named Door after the driven part, even if the motor is called Hinge. Pivot at the hinge edge. Check the sweep against the frame.
- **Skinned character** — inspect the Bone hierarchy, rest transforms and weights. Pose shoulders and hips through their extremes. Fix collapsed elbows, inverted bends and unintended influence on nearby vertices in the source file. Use a separate, stable collision proxy where needed. A visual pose is insufficient evidence of physical contact.

## Block poses, then refine timing

1. Use the Animation Editor on a duplicate. Mark contacts first. For one walk cycle key left contact, compression, passing, rise, opposite contact and the mirrored half. Align walk and run at the same foot phase. Add a flight interval to the run. Match stride distance per loop divided by loop duration to travel speed. Test in world space with a floor mark. Choose who translates the root to prevent motion being applied twice.
2. For jumping, compress before launch, extend at takeoff, gather at the apex and absorb on landing. Separate the variable flight interval from a short landing clip. Trigger landing from the actual grounded transition. For melee, block anticipation, quick arc, contact and recovery. Place a named marker such as `Contact` on the contact keyframe. A keyframe name alone does not create an event.
3. Check joint arcs from the side and front. Use linear spacing across a planted foot's backward travel on an in-place cycle. Ease into weight-bearing poses, offset hips before shoulders and let the wrist settle after the torso. Duplicate the intended loop pose at the boundary and compare velocities across the join. For a default-character clip replacement check the editor's final `End` keyframe requirement.
4. Save an editable copy. For a `KeyframeSequence`, sort `GetKeyframes()` by Time, inspect pose names and markers, and retime a clone by multiplying each Time by the same positive factor. Verify the last time, contacts and marker placement. A curve clip or graph needs its own editor. Avoid converting the sole original.

## Test a moving contact

Start with the arm at rest, then move a handle through a short arc at chest height. Record a reference point on the palm and another on the handle. Check both their distance in studs and their relative orientation. Pose the character looking along the reach and from the side. Verify the reach against the actual equipped prop and the shortest supported avatar.

| Rig | Start with | First failure to investigate |
| --- | --- | --- |
| R6 | Rotate the torso and shoulder until the rigid arm reaches the target. Put the grip at the palm location relative to the arm. | A handle inside the fixed arm length can require a stance change or prop offset. An elbow channel has no joint to bend. |
| R15 | Move the shoulder first. Solve the upper arm, forearm and hand toward a separate handle. | At full extension the elbow direction can flip. Move the pole off the shoulder-to-target line and bring the target closer. |
| Custom rigid | Trace the actual joint tree and test each hinge with one small rotation. | If a part orbits the joint, compare both attachment frames and check for an extra weld across the hinge. |
| Skinned | Check the same pose on the bound mesh and the skeleton. | If the bone is correct but the sleeve twists, inspect parent groups and weight gradients in the source. Reproduce the [wing transfer](transfer.md) for a minimal case. |

For an R15 hand, create an [IKControl](https://create.roblox.com/docs/reference/engine/classes/IKControl) under the rig's Humanoid. Start disabled with `RightUpperArm` as ChainRoot and `RightHand` as EndEffector. Use a target Attachment on an independently driven handle. A target attached to the solved hand creates feedback. Set Type to Position for the first pass, then Transform for a fixed grip. Set EndEffectorOffset to the palm's local frame relative to the hand. Add a Pole Attachment beside the elbow and outside the moving chain. For a seated passenger, drive the handle from the wheel.

Set SmoothTime to zero for the diagnostic and test a reachable static target at full weight. Verify that the palm overlaps the socket. Add smoothing only after correcting offsets. Move the handle behind the shoulder, past full extension and back through the valid range. Fade toward a fallback pose before the chain straightens. Disable the control at release and destroy it on rig replacement. For multiple controls check solve order, especially when both chains include the torso. See Roblox's [IK exercise](https://create.roblox.com/docs/animation/inverse-kinematics).

For foot placement, raycast toward the ground during the contact phase, excluding the rig. Store a valid contact in the supporting part's local frame on a moving platform. Update the target from that frame while planted. Offset for sole thickness, project the desired forward axis onto the support plane and keep the last valid heading if the projection nearly vanishes. Release on takeoff, a missing platform or a step beyond reach. Inspect the swing leg for clearance and count drift during stance separately from travel during swing.

## Bring a Blender action into Studio

1. Duplicate the armature and preserve rest pose, bone names, parent order, units, facing and frame rate. Isolate one action and its interval. Bake evaluated constraint or IK motion to the intended bones on the duplicate. Check the first and last frame and a known joint angle with the controls removed.
2. For an FBX animation export, select the intended rig, use FBX Unit Scale as a starting point, disable Add Leaf Bones, enable Bake Animation and exclude unrelated actions and NLA strips. Record duration as the frame difference divided by frame rate. Reopen the export on a clean skeleton and compare root displacement, handedness and contact times.
3. For the whole rig, inspect the Studio Importer preview and its upload options. For an existing matching rig, use Animation Editor → Import → From File and select the FBX. Review the root pose choice. Compare the imported hierarchy, one known angle and the same contacts in Studio. Recreate missing event markers. If the mesh animates incorrectly, isolate rest-pose or naming errors before changing speed.
4. Preview a local sequence in Studio with `AnimationClipProvider:RegisterAnimationClip(sequence)` as the temporary `Animation.AnimationId` on that side. Keep the source object. A temporary ID expires and cannot ship. With publishing approval, verify the target owner or group, record the published ID and test access in the intended experience.

## MCP generation boundary

Discover available tools first. Load `rbx-generate-animation` if present. The observed external `generate_animation` contract in Edit accepts either a text prompt for R15+ motion or an owned R6 input asset for R15 conversion. Follow the live schema for verbatim text and omit the Studio-only rig path on external clients. Check action order, limbs, travel and prop contact manually. Serialize generation jobs. Confirm asset creation is in scope **before** calling because an external request may publish a new animation each time. Check the returned local clip path, publication ID and any publish error independently. Inspect outstanding work after a timeout.

The separate video tool uploads footage for processing. Use only cleared footage and an approved upload directory, with permission for that transfer. Tool availability does not establish authorization. Keep generation, Studio preview and distribution as separate results.
