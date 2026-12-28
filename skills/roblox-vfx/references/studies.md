# Production evidence • four local tools

These findings come from the supplied reference crops, local build scripts, original Tool exports, live StarterPack inspection, reopened Blender scenes and recorded Studio takes. The original handoffs were Tool → Preview (LocalScript) and VFX (ModuleScript), with disabled ParticleEmitter texture donors and sometimes encoded StringValues under VFX. None of the four exported Tools contains a MeshPart. A Blender object count is not a Roblox draw count. All four are cosmetic local studies. No live combat or measured mobile frame budget follows from these captures.

| Study | Blender scene, inclusive range and rate | Mesh objects / triangulated mesh data before evaluation | Packed images | Emitter templates / data strings in original |
| --- | --- | --- | --- | --- |
| Kutup | 18–80 at 26 | 122 / 9,292 | 0 | 5 / 0 |
| Kor | 1–242 at 30 | 428 / 8,502 | 0 | 13 / 0 |
| Tutulma | 1–600 at 30 | 32 / 434, also 9 curves | 1 | 10 / 7 |
| Nova | 1–555 at 30 | 28 / 4,022, also 2 curves | 8 | 8 / 12 |

Mesh counts exclude generated curve tessellation. The Blender timelines are working studies. In-game clocks below govern playback.

## Kutup • preserve the calligraphy

The vfx7 study inspected consecutive cropped frames 35–109 in 5×5 sheets. Read the dark leading cut, thin ice edge, offset echoes and four-point glints as separate shapes. Blender's editable Ink, Cobalt, Azure and other ribbons supplied polar samples and thickness. The build serialized profiles, hit rows and phase keys. It did not export a rigged weapon.

`Effect:SetFrame` samples `f = 18 + 26 * elapsed`. Eight hits begin at 27, 44, 53, 56, 62, 65, 67 and 71. For each, divide elapsed frames since onset by that hit's life. Interpolate shift, angular span, width, opacity and trace. Three reusable strokes cover the overlap. Root position follows the actor while horizontal view direction locks once. `paint` computes polar points and oriented Attachment frames for Beam strips with FaceCamera disabled. Recompute boundary width and taper at samples. Hand glint stays separate. A short Highlight ties the dense middle to the avatar. Hide inactive strokes immediately.

The normal move ends near 2.38 s. The longer reel includes a slower repeat with a tighter camera. Never derive a cooldown from reel length. For a different sword, redesign its width profile and beat spacing before changing color. Inspect end-on collapse and the hand on both rig types.

## Kor • leave a track with spatial continuity

The vfx5 analysis isolated the active rectangle, sampled every third frame through the wheel sequence and examined the fan and endpoint detonation. The source includes presentation from another renderer. Blender laid out the seal, strokes and moving wheel profiles. Luau generated the actual silhouettes and layered rotating fire, embers, rubble, light and ground scorch. The plug-in supplied texture options. Shape and placement came from code.

Seal contracts through 1.61 s. Ignition at 1.70, travel from 1.85 and final at about 4.405 s. In `lanesAt`, offset the origin 13 studs forward, turn lanes by −23°, 0°, +23°, then sample along 54 studs. Raycast from seven studs above down 32, excluding actor and local effects. A while loop catches every crossed three-stud station even after a long frame. Cache the terminal position. Stop fire near 7.14 and dispose at 8.17. The original follows height. For a banked road also align to the normal and skip gaps.

The elevated camera eases closer as travel starts. During stepped capture the ordinary follow camera kept taking over between steps. Reasserting the cinematic mode on each capture step in the isolated take fixed the alternating shots. During gameplay negotiate exclusive camera ownership first.

## Tutulma • choreograph the transfer

Cropped vfx4 contact sheets separated the hand raise, distortion rings, branching scratch, eye opening near 4.8 s, blade exit near 6.85, catch at 9.24, tip charge near 10.28 and strike near 13.82. The rift closes around 19.4. Frame-driven cleanup follows at 20.22. Blender contributed a torn contour, eye art and blade study. Two decoded maps (832×240 eye and 560×320 sky) use Base64 and Zstandard chunks. `buildRift` uses a SurfaceGui plus contour detail, with a simpler fallback. Inspect both paths separately.

`Film:Frame` poses an anchored local avatar copy first. Group body parts by limb, rotate their rest offsets about shoulder and hip pivots and resolve RightHand or Right Arm. Move the blade from the rift toward that grip with a curved offset that reaches zero, then read its actual tip for the arcs. Trigger each strike once. Tiles lift on a disposable stage. A second irregular ring of fragments fills the holes left behind. Render camera keys on the same time axis. The real avatar and map remain intact.

In early takes dense smoke hid the landing, the sphere obscured the thin opening waves and the catch read behind the avatar. Reduce smoke coverage, separate early rings, change spin direction, turn torso and shoulder, then move the catch camera toward the side. Compare before, contact and follow-through together. Staged posing bypasses live locomotion and is unsuitable as a general rig controller.

## Nova • preserve the black center

The vfx 3 analysis separated the active wide scene from the portrait wrapper and end card using timestamped crops. The original Blender study includes animated disk, trails, lens and mirror. Studio combined procedural maps, explicit moving stars, local actor poses, proxy targets and a separate reflected pass. Follow the [construction, timing, source and rebuild](nova.md) for exact equations and failure history. The generated Tool uses explicit counts, so chunk totals may differ.

## Audio, review and limits

Kutup was silent. Kor included a separate WAV and an optional AudioAsset path. The runtime fallback mixed looping wind with pitched impacts. Tutulma and Nova used a local AudioPlayer → Wire → AudioDeviceOutput chain with delayed accents guarded by the live effect. Their reels mixed the supplied reference audio with Studio effects and faded out. No grant to publish those tracks is implied. There is no evidence of positional mixing in that hookup.

The 1440p reels were captured by slowing and stepping the animation, indexing frames and reusing the earlier audio where present. Encoded counts at 60 fps were 448, 482, 1208 and 1120 respectively. Nova also had a 3840×2160 export. Some bright Tutulma frame labels required alignment from adjacent samples. A stray spawn view at a cut was removed. Frame counts verify the files. They cannot certify every particle state or sustained 60 fps gameplay. Fixed seeds, Wake's separately maintained pools and Nova's bulk transforms are concrete implementation choices. No controlled GPU speedup was established.
