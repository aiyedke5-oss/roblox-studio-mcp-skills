# Changelog

## v0.4.0 · Verified Roblox Development Framework

See the [engineering report and release notes](docs/v0.4.0.md) for tested conditions, migration and limitations.

- Added [Blender production tools](docs/atelier.md), avatar grip alignment, 14 motion clips, timed flipbook effects and tiled world textures.
- Added [Tidebound](demo/tidebound/README.md), a buildable Studio game with an original island, two beacons, the Sunken Regent, combat, equipment, rewards and responsive controls.
- Added [routing](docs/routing.md), shared-resource checks, a structured [QA evaluator](docs/qa.md), interrupted-operation review, environment probes and three local multiplayer fixtures.
- Added procedural arena construction and auditing, swept horns, an animated Blender transfer, layered avatar poses, pooled effects, a flat-arena NPC leash, combat windows, projectile interval checks, session progression, native selection controls, virtual grids and rolling frame summaries.
- Fixed boundary and recovery defects including stale projectile hits, parry timing, close-range camera obstruction, cramped landscape controls, shape checks on incoming requests and installer recovery after a failed rename.
- Expanded the [benchmark catalog](docs/benchmarks.md) from 26 to 34. Added deterministic controls, case staging, trace checks and masked review. No fresh paired model scores.
- Added an optional [Codex discovery test](scripts/check_discovery.py), offline diagnostics, dry runs, versioned receipts, guarded restore and [migration instructions](docs/install.md). Rebuild both archives and the standalone place using [the release guide](docs/releasing.md). All twelve skill names remain stable.
- Added the [GUI showcase](README.md#gui-showcase) and expanded GUI guidance for different genres, custom art, interaction states and Studio review. The [featured VFX](README.md#featured-vfx) section includes four video previews and full-resolution downloads.

### Upgrade

Use the v0.4.0 installer for receipts written by this release. Inspect `doctor` and `update --dry-run` before applying updates. Preserve unmanaged edits and resolve protected destinations manually. No service configuration or asset migration is required.

## v0.3.0 · 2026-12-27

### Highlights

- Added mesh and material, character animation and VFX skills. Integrated the separate classic GUI toolkit and [three Play recordings](showcase/README.md). The collection now contains twelve independent packages.
- Added [Kiln](docs/kiln.md), a local four-map EditableMesh demonstration, Blender and Three.js transfer checks, adjustable boardwalk geometry, matchmaking and vehicle adapters, device diagnosis and [fresh Studio evidence](docs/field-report.md).
- Fixed stale inventory acknowledgments, receipt loss, retry deadlines, rig-mounted cover, obsolete path progress, material-slot drift, scaled grid sizing and held-control disposal.
- **Upgrading from v0.2.0** — Copy FrameStats alongside FrameSample. Pass the exact returned points to Route.advance for stale-event protection. The optional third FitGrid argument is a single UIScale. Use the installer check command to detect version drift.
- Added an offline generator for isolated Studio fixtures, contribution and security policies and a [release checklist](docs/releasing.md).

### Added

- A [four-screen gallery](README.md), [installation guide](INSTALL.txt), [roadmap](ROADMAP.md) and forms for reproducible bug reports and feedback from developers.
- Standalone Explorer placement guidance and a bounded, read-only Luau audit in the eight original skills. Results include severity, paths, reasoning and a migration plan. CI checks the copies for drift.
- Ten reusable client-side UI modules alongside FitGrid. They cover theme roles, a central icon registry, bounded preload waiting, button and panel tweens, modal focus, notifications, cleanup, responsive sizing and layout inspection.
- [Sunfin Bay](docs/sunfin.md), a native Studio demo with a menu, HUD, shop, bag, settings, two original PNGs, nine icon crops, a tiled stud surface and real Studio captures. Both hosted images are restricted. The assembler supports replacements.
- Cases A–P alongside the original ten [benchmarks](docs/benchmarks.md). All twelve skills now have comparison tasks. The latest four have input and staging checks only. Published results cover a subset of the catalog.
- [Eight visual studies](skills/roblox-ui-auto-layout/references/visual-style/studies.md) and guidance for original composition, material choices, adaptive layouts, motion and screenshot review. The [Mothpost and Driftglass trials](docs/visual-trials.md) compare actual Studio captures with and without the skill. Mothpost includes four original PNGs for the comparison.

### Changed

- The UI skill now selects targeted recipes for art direction, editable controls, accessibility, motion, image rights, upload and verification. Each other skill documents its own service ownership and runtime boundaries.
- The installer recognizes exact v0.2.0 copies and compares binary assets byte for byte. It still protects local changes and backs up previous installs.
- Studio retests covered the portrait dock and a menu camera lost on respawn. Physical devices and public access to the hosted images remain unverified.

## v0.2.0 · 2026-12-25

### Added

- Five skills for DataStore profiles, native responsive UI, combat hitboxes, NPC navigation and performance analysis.
- Fourteen Luau modules, per-skill API source notes, offline tests and isolated Studio fixtures.
- A Windows and Linux validation workflow, static checks and checksum-pinned tool installation.
- PowerShell and shell installers with single-skill selection, protected upgrades from v0.1.0 and recoverable removal.
- Ten paired benchmark definitions, a scoring tool and [observed results for the offline credit task](docs/benchmarks.md).

### Changed

- World building now covers genre-specific greyboxing, pivot-aware geometry, modular assembly, art, collision and regional Terrain recovery.
- Playtest debugging separates logic, solo, device and multi-client evidence. Server authority includes reusable validators, cooldowns and replay handling.
- The original shop retains its session-only behavior. [Verification notes](docs/verification.md) describe tested boundaries and failures.

### Fixed

- Bind read-only Terrain snapshots to their source region and reject mismatched restores.
- Preserve the revision and expiry when reconciling a live session's repeated acquisition.
- Reject unexpected shop arguments and empty installer options.

## v0.1.0 · 2026-12-18

### Added

- `safe-mcp-world-building` for scoped Part and Terrain edits, verification and recovery.
- `mcp-playtest-debugger` for reproducing Luau failures, separating client and server evidence, and retesting fixes.
- `luau-server-authority` for remote validation and economy safeguards, including a session-only Luau shop example.
- Codex installation instructions, Studio MCP setup and sample prompts.
