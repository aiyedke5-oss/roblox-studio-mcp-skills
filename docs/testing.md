# Verification guide

For this release start with the [engineering report](v0.4.0.md), [two-client and single-player probes](qa.md) and [game walkthrough](../demo/tidebound/README.md). The earlier fixtures below remain available for targeted checks.

## Offline suite

Use Python 3.12, PyYAML, Git, PowerShell 7 and Bash. The QA toolchain uses Luau CLI, StyLua, actionlint and Gitleaks. From the repository root with a **new** temporary path for tools, for example in PowerShell in an activated virtual environment, run the following.

```powershell
python -m pip install --require-hashes --only-binary :all: -r .github/workflows/qa-requirements.txt
$bin = Join-Path ([IO.Path]::GetTempPath()) ("skill-tools-" + [guid]::NewGuid())
python scripts/toolchain.py $bin
$env:PATH = "$bin$([IO.Path]::PathSeparator)$env:PATH"
python scripts/validate.py
python -m unittest discover -s tests -v
```

The optional bootstrap downloads checksum-pinned x64 Windows or Linux release binaries to that directory. Other platforms can supply equivalent commands on PATH. Check each exit code before continuing. Run `stylua demo skills tests` to apply formatting intentionally. If the Codex skill-creator validator is installed, run `python path/to/quick_validate.py skills/NAME` for each folder as an extra check.

The generated test kit is also executed with a small Luau instance mock. It rejects nonzero place or universe IDs and a repeated installation. The CLI checks the exported OBJ indices and height, then exercises a held button through disable, disposal and rebinding.

The [workflow](../.github/workflows/validate.yml) runs on pushes and pull requests with read-only repository access. Validation covers skill structure, metadata, local links, file sizes, syntax of templates and Luau fences, formatting of standalone Luau files, pure-module type analysis, mock logic tests, workflow lint and a working-tree secret scan. It does not verify Roblox engine types, remote URLs, historical secrets, UI rendering or Studio behavior. Checks can miss unknown credential formats. Treat any exposed credential as compromised.

### UI and placement regression checks

The same workflow checks the eight original standalone copies of the audit and guide, the demo sources and assembled command, image digests and RGBA headers, registry crop bounds and asset IDs, common personal path and address patterns, and installation of a single UI package. The Luau CLI exercises layout math, a synthetic Explorer tree, image preloader completion and timeout, and rejected shop requests with a mock signal and clock. Deliberately changing a PNG byte sequence must protect the installation from replacement.

The screen trials use [Mothpost](../benchmarks/fixtures/mothpost/brief.txt) and [Driftglass](../benchmarks/fixtures/driftglass/brief.txt). The tests verify the shared fixture, art dimensions, text-only control, installed studies and the presence of the skill only in the enabled arm. The two concept boards belong to the installed UI skill. Benchmark files stay outside it. Larger PNGs are limited to four checksum-pinned [art inputs](visual-assets.md) up to 3 MiB each and the four [README captures](../README.md) up to 2 MiB each. Other PNGs retain the 512 KiB limit.

The path and address checks are heuristic. PNGs use a restricted chunk set with CRC and end-of-file checks. Text chunks and EXIF are refused. Compressed pixel bytes are unsuitable for matching addresses. Review screenshots and history separately. These offline jobs never generate or upload images and do not open Studio. Run the [Studio cases](sunfin.md) manually on a fresh unpublished fixture. Record dimensions, device profile, input method, exact action and before/after state. Keep physical-device evidence separate.

### Tool licenses

The repository ships original templates and links to reference material. The QA tools are installed separately and retain their upstream licenses. [Luau](https://github.com/luau-lang/luau/blob/0.751/LICENSE.txt), [actionlint](https://github.com/rhysd/actionlint/blob/v1.7.12/LICENSE.txt), [Gitleaks](https://github.com/gitleaks/gitleaks/blob/v8.30.1/LICENSE), [PyYAML](https://pypi.org/project/PyYAML/6.0.5/), [checkout](https://github.com/actions/checkout/blob/v6.1.0/LICENSE) and [setup-python](https://github.com/actions/setup-python/blob/v6.3.0/LICENSE) use MIT licenses. [StyLua](https://github.com/JohnnyMorganz/StyLua/blob/v2.7.0/LICENSE.md) uses MPL 2.0. The release does not bundle these tools or their source code.

## Manual Studio run

Use a workstation with a trusted Studio installation and an authorized local MCP connection. Never execute an unreviewed pull request in a signed-in Studio. Hosted CI does not drive a desktop. Do not attach credentials, production stores or external services.

1. Create a fresh unpublished local place. Record Studio version, place, client, tools and initial state as in [compatibility](compatibility.md). Verify the selected place has no important content. Read the source of each fixture before running it.
2. Use bounded Edit calls to create only the needed modules, named after the template stems. Use ServerStorage for authoring or server fixtures and ReplicatedStorage only for client-safe modules. Read back sources. Snapshot Output, run `start_stop_play` where required and wait for the requested model. Prefer a fresh fixture for each independent case.
3. Record the skill, test ID, environment, model, tools, baseline, trigger, expected and actual values, status, evidence and limitations. PASS requires observing the expected result. Use FAIL for contradictions and NOT RUN with a reason for missing coverage. Record side effects separately.
4. Stop only your own session, restore emulation settings, verify Edit and discard the isolated file. Record partial failures even if a later run passes. No publishing, live API access, uploads or personal place edits.

The offline suites can also run in isolated Studio by mapping their relative module imports to identically named test ModuleScripts in ServerStorage. Keep mock services injected. In particular, do not turn on Studio API access to test profiles.

### Assemble the modules

Run `python scripts/studio_fixture.py all` to print an Edit command for 15 test ModuleScripts. It reads fixed paths and only prints source. Review the generated command and run it once through authorized Edit execution in a new unpublished test place. It stages modules off-tree and refuses an existing TestKit. Alternatively choose one pack with `world`, `kiln`, `combat`, `animation`, `ui` or `performance`. For multiple packs use all in a fresh file. Skip manual module installation for the packs already present.

Run the [boardwalk](../tests/studio/boardwalk.luau) and [mesh](../tests/studio/mesh.luau) checks in Edit. Use a separate copy for [Kiln](kiln.md). Run [systems](../tests/studio/systems.luau) on Play Server after combat and navigation with the combat pack. Run [animation and effects](../tests/studio/animation.luau) on Play Client with the animation pack. See the [GUI probes](../tests/README.md) for the two in-memory client bundles. The [field report](field-report.md) records the v0.3.0 conditions and untested paths.

### Fixture map

- **Edit before Play** — Start with an empty Workspace (no baseplate). Install [Geometry](../skills/safe-mcp-world-building/assets/templates/Geometry.luau) and [TerrainTile](../skills/safe-mcp-world-building/assets/templates/TerrainTile.luau) in ServerStorage.TestKit. Back up the file. Run [world](../tests/studio/world.luau) in Edit only. It needs open space at the origin and untouched voxels near (80, 0, 0). On any error discard the scratch copy. Never use a live map.
- **Bootstrap** — Add an anchored 120 × 1 × 100 SpawnLocation centered at (0, −0.5, 0). For both orientations use Sensor on StarterGui. Create the two remotes and server Script from [the shop](../skills/luau-server-authority/references/shop.md). Optionally insert a clearly tagged test error **after** the bindings in this local copy only, capture the stack, remove it, compare the complete source and start fresh.
- **Server** — Install Melee and Route in ServerStorage.TestKit. In Play run [melee](../tests/studio/melee.luau) and [navigation](../tests/studio/navigation.luau) separately on Server. The latter needs empty space around (180, 32, 0), several seconds for pathfinding and an unobstructed test platform. Record blocked event count separately from successful replanning.
- **Client** — Place FitGrid, FrameSample and its required sibling FrameStats in ReplicatedStorage.TestKit. Run [ui](../tests/studio/ui.luau) on Client once per device. Inspect InventoryFixture, remove it before the next capture, and restore the simulator. Run [performance](../tests/studio/performance.luau) alone at a fixed viewpoint. Repeat both cases with identical settings.
- **Mocks** — Run [logic](../tests/logic.luau) and [profiles](../tests/profiles.luau) with the CLI or map each relative import to its server-side test module. These tests never connect to Roblox storage.

See the [dated verification record](verification.md) for observations, failed attempts, limits and unexecuted cases.
