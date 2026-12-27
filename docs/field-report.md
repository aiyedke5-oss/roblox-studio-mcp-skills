# Field report · 2026-12-27

Reviewed the eight workflows on main at [e81cc33](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/commit/e81cc33d9168f6386e2fbedca2d49300c10c7fb9) and an additional standalone GUI implementation. The collection retains the original workflows, integrates the GUI package and adds three skills. The two UI entry points now separate whole-screen composition and layout from detailed simulator surfaces and interaction effects. Animation owns rig motion and cue timing. VFX owns cosmetic resources. Neither owns damage. Mesh geometry and surface maps share one UV and import workflow.

## Evidence and method

The [Studio MCP guide](https://create.roblox.com/docs/studio/mcp), [Developer Forum rollout notes](https://devforum.roblox.com/t/assistant-updates-studio-built-in-mcp-server-and-playtest-automation/4474643), [archived bridge](https://github.com/Roblox/studio-rust-mcp-server/releases) and [current tool inventory](compatibility.md) describe different stages of the interface. Prefer connected schemas. For engine behavior compare [Creator Hub](https://create.roblox.com/docs/llms.txt), the [public docs repository](https://github.com/Roblox/creator-docs), [Luau types](https://luau.org/types/) and [compiler implementation](https://github.com/luau-lang/luau). Each skill's references/sources.md records the relevant documentation and review date.

Local environment was Windows, Python 3.12.6, pinned Luau 0.751 and Studio 0.751.0.7511605. Tests used a new, unpublished file with PlaceId and GameId zero. No cloud stores, paid generation, permission changes or uploads were needed. The [test guide](testing.md) distinguishes CLI, Edit, Play Server, Play Client and manual checks. Tests were run in two solo Play sessions. The server mocks use the same assertions as the CLI with local imports inlined. No real player profile was opened.

## Checkout checks

All twelve entry points passed OpenAI [skill-creator](https://github.com/openai/skills/tree/main/skills/.system/skill-creator) validation. The full local pipeline also checks internal links, reference reachability, source dates, Luau compilation, formatting, pure types, workflow syntax and secret patterns. The installation test covered PowerShell, Git Bash, managed copies and edited destinations. A separate migration exercise upgraded a pristine standalone GUI copy and retained its previous directory. All three existing MP4s decoded with one H.264 video stream each and no audio. Gallery content stays outside skill installations.

## Audit by workflow

| Skill and evidence | Finding and change | Observed result |
| --- | --- | --- |
| [World](../skills/safe-mcp-world-building/references/dock.md) | Voxel bytes survived a slot remap. Guard restoration with base material, variant and tint. Add an adjustable pier. | Edit rejected drift, recovered sand, water and border. Generator rebuilt 20 → 10 → 6 boards with one collider. |
| [Mesh and materials](kiln.md) | Raised profile origins displaced the preview. Center vertices before baking and apply four aligned maps. | Edit checked 66 vertices, 128 faces, UV splits, winding, Hull and destruction. Seven-segment offset regression passed. Three glazed props rendered. |
| [Animation](../tests/studio/animation.luau) | Track replacement could leave a playing action. Tie markers, fade and teardown to each clip. | Client measured joint movement and one marker, suppressed a cancelled cue and released the interrupted replacement. |
| [VFX](../skills/roblox-vfx/SKILL.md) | Limit concurrent bursts and particle totals independently of damage. Reject frozen lifetimes. | Client rejected frozen and over-budget requests. Cancellation and early attachment destruction returned usage to zero. |
| [Layout](../tests/studio/ui.luau) | Scaled widths could be applied twice. Optional UIScale input restores local units. | All 48 cells checked at four viewport sizes, with 0.8×, 1.15× and 1× zoom, text fit and last-row reachability. |
| [GUI components](../tests/README.md) | A disconnected held button kept its pressed scale. Reset state and hints, make disposal idempotent. | An independent mock reproduced 0.913 before the fix and restored 1 and 1.2 afterward. Play checked counters, crop, progress, interrupted pages, merge, ring and cleanup. |
| [Debugger](../skills/mcp-playtest-debugger/references/probes.md) | Simulated input could report success without reaching its target. Add coordinate calibration and postconditions. | On a simulated phone, a path click missed. A measured point reached the button. Rapid 15 → 30 → 60 ended on 60. Desktop drag-out and reopen retained 60. |
| [Server authority](../tests/logic.luau) | A replay could acknowledge an unlock missing from inventory. Validate the invariant and add match and driver input modules. | In Play an instrumented shop rejected an extra argument, quoted 30 and committed one purchase. A replay left 70 of 100 and one grant. |
| [Profiles](../tests/profiles.luau) | A stale snapshot could discard receipt history. A slow budget check could leave too little time. | CLI and Server mocks rejected ledger loss, expired owners and deadline overruns. Lost reply, migration and shutdown assertions passed. |
| [Combat](../tests/studio/systems.luau) | A shield attached to the same rig could be treated as a valid hit. Check the actual eligible part. | Play Server blocked the shielded target, hit once after removal and rejected replay. Cover, multiple limbs, allies, range and dead targets passed. |
| [NPC](../tests/studio/navigation.luau) | Late progress could advance a replacement path. Compare the returned waypoint list, index and generation. | Play Server rejected obsolete and cancelled progress. Arrival error was 1.49 studs. The sealed route was unreachable. Zero Blocked events occurred, so the fallback was exercised. |
| [Performance](../tests/frames.luau) | Add testable nearest-rank p99, maximum and frames over a caller's budget. | Offline outlier fixture passed. Two Play trials observed lower write counts and similar frame intervals. |

The Terrain test initially sent the Size field returned by ReadVoxelChannels back to WriteVoxelChannels. Studio rejected this. The corrected patch names only writable channels and the fixture verifies cleanup. The [fixture builder](../scripts/studio_fixture.py) installed 15 modules in Edit. A second attempt refused the existing kit and left the same 15 modules. Studio was returned to Edit after Play.

## Measurements

The 48-item inventory used CoreUISafeInsets, with StarterGui set to Sensor in the scratch file. The default viewport was 1583 × 764 with eight columns. A simulated iPhone 17 Pro used 750 × 381 with four columns and 401 × 778 with two. A simulated iPad Pro used 1375 × 1032 with seven. Surface bounds and viewport dimensions differ. The initial device, orientation and reported quality settings were restored.

| Client trial | Repeated writes / frames | Once / frames | p95 ms, repeated → once | p99 ms, repeated → once |
| --- | --- | --- | --- | --- |
| 1 | 144,400 / 720 | 200 / 720 | 5.418 → 5.425 | 5.756 → 6.014 |
| 2 | 144,200 / 719 | 200 / 720 | 5.218 → 5.187 | 5.753 → 5.756 |

[The synthetic case](../tests/studio/performance.luau) used a half-second warmup, three seconds per arm, 200 anchored parts, the same order and no capped samples. All four windows had zero intervals over 16.67 ms. These runs establish a reduction in redundant calls. They give no evidence of a consistent speedup. They do not estimate phone GPU cost.

## Independent exercises

- A mesh export through Luau OBJ, Blender 5.2.0 LTS, GLB and static FBX re-import retained 128 triangles, 384 UV corners and 1.12 m height. Three.js 0.188.0 on Node 24.18 checked the GLB with 136 attribute-split vertices, metalness 0 and roughness 0.67. An existing output was refused. See [reproduction](../skills/roblox-mesh-materials/references/import.md).
- A separate Luau integration ran 50 waves with 900 clips, 300 cancellations and 600 eligible cues. Duplicate and late markers left zero outstanding reservations per wave. A separate GUI installation compiled both probe bundles, rejected overwrite and exercised interrupted motion.
- A dock task installed only world and performance. The generator mock covered 1, 6, 10, 20 and 128 boards. The sampling mock checked initial interval exclusion, cap and listener disposal. These exploratory checks supplement the committed regression suites. They are not paired model benchmarks.

## Remaining work

No physical phone, tablet, gamepad, multi-client session, production persistence, real matchmaking delivery, teleport, vehicle physics, streaming under memory pressure, published SLIM, remote graph replication, live receipt processing, animated FBX, image-map transfer from Blender or public asset access was tested. The static Blender handoff and local PBR study are separate checks. Classic and custom rig guides cover more cases than the temporary local Motor6D rig exercised. Previously recorded [GUI clips](../showcase/README.md) and [Sunfin evidence](sunfin.md) are separate from this run. No art generation or service publication is required by CI.
