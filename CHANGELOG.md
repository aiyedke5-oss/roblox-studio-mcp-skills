# Changelog

## Unreleased · v0.2.0 development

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

## v0.1.0 · 2026-12-18

### Added

- `safe-mcp-world-building` for scoped Part and Terrain edits, verification and recovery.
- `mcp-playtest-debugger` for reproducing Luau failures, separating client and server evidence, and retesting fixes.
- `luau-server-authority` for remote validation and economy safeguards, including a session-only Luau shop example.
- Codex installation instructions, Studio MCP setup and sample prompts.
