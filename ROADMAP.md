# Roadmap

The [v0.3.0 field report](docs/field-report.md) covers a local Studio session and offline tests. The next questions concern devices, multiplayer behavior and which tasks benefit from an installed skill. These are proposed investigations. Priorities can change as [reports](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues) come in.

| Priority | First reproducible task | Evidence to publish |
| --- | --- | --- |
| Touch and gamepad input | Hold a reward button, hide the panel, release, then reopen it and claim once. Repeat on a physical phone and with a controller. | Device class, Studio or client build, input method, idle scale, focus target and activation count. Keep emulator results separate. |
| Multiplayer authority | Start two local clients with mock balances. Replay one purchase from client A while B requests the same item. | Per-client balance and grant count, server decision for each request, state after cleanup and any cross-player changes. |
| Skill comparisons | Use fresh paired sessions for [M–P](docs/benchmarks.md#four-v030-exercises). Start with the offline particle budget. | Matched fixture hashes, method, pass and failure counts, elapsed time and calls. Report missing data and unsuccessful attempts. |
| Studio compatibility | Compare the [recorded capabilities](docs/compatibility.md) with a newer connected build. Recheck one affected operation in an unpublished file. | Changed arguments, observed behavior, recovery steps and the exact builds compared. |

## Help with one task

Pick a row and [share a field report](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=field-report.yml). A short account of a single failed interaction is useful. No public game, artwork, live store or production data is necessary. For a code change, see [Contributing](CONTRIBUTING.md). For a sensitive finding, use the [security policy](SECURITY.md).
