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

## Bring a Blender action into Studio

1. Duplicate the armature and preserve rest pose, bone names, parent order, units, facing and frame rate. Isolate one action and its interval. Bake evaluated constraint or IK motion to the intended bones on the duplicate. Check the first and last frame and a known joint angle with the controls removed.
2. For an FBX animation export, select the intended rig, use FBX Unit Scale as a starting point, disable Add Leaf Bones, enable Bake Animation and exclude unrelated actions and NLA strips. Record duration as the frame difference divided by frame rate. Reopen the export on a clean skeleton and compare root displacement, handedness and contact times.
3. For the whole rig, inspect the Studio Importer preview and its upload options. For an existing matching rig, use Animation Editor → Import → From File and select the FBX. Review the root pose choice. Compare the imported hierarchy, one known angle and the same contacts in Studio. Recreate missing event markers. If the mesh animates incorrectly, isolate rest-pose or naming errors before changing speed.
4. Preview a local sequence in Studio with `AnimationClipProvider:RegisterAnimationClip(sequence)` as the temporary `Animation.AnimationId` on that side. Keep the source object. A temporary ID expires and cannot ship. With publishing approval, verify the target owner or group, record the published ID and test access in the intended experience.

## MCP generation boundary

Discover available tools first. Load `rbx-generate-animation` if present. The observed external `generate_animation` contract in Edit accepts either a text prompt for R15+ motion or an owned R6 input asset for R15 conversion. Follow the live schema for verbatim text and omit the Studio-only rig path on external clients. Check action order, limbs, travel and prop contact manually. Serialize generation jobs. Confirm asset creation is in scope **before** calling because an external request may publish a new animation each time. Check the returned local clip path, publication ID and any publish error independently. Inspect outstanding work after a timeout.

The separate video tool uploads footage for processing. Use only cleared footage and an approved upload directory, with permission for that transfer. Tool availability does not establish authorization. Keep generation, Studio preview and distribution as separate results.
