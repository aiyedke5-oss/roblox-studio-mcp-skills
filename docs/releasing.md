# Verify the installer, source and Claude plugin

Use a reviewed clean checkout and Python 3.12+ with the [QA dependencies](testing.md). Work from the repository root.

```sh
python3 scripts/release.py --check
python3 scripts/release.py --check-migrations
python3 scripts/release.py --output ../art-packages
```

The migration check needs the v0.3.0 and v0.4.0 tags. It rebuilds the GUI and VFX skills with Windows line endings and verifies their upgrades and backups alongside a fresh 3D Modeling installation.

Choose a new output directory. All three archives include six modeling references, nine GUI examples, 2,700 VFX frames and 169 review sheets. Each archive carries the [asset register](../ASSET_LICENSES.md) alongside the software license. Full VFX showcase recordings stay on the media branch.

| File | Contents |
| --- | --- |
| `roblox-studio-mcp-skills-v0.5.1.zip` | All three skills, Windows menu, installer, wrappers, license and quick start |
| `roblox-studio-mcp-skills-v0.5.1-source.zip` | Everything above plus documentation, manifests, tests, QA scripts and showcase files |
| `roblox-studio-mcp-skills-v0.5.1-claude.zip` | Standalone Claude plugin with `.claude-plugin/plugin.json`, `skills/` and license at the ZIP root |
| `SHA256SUMS` | SHA-256 digest for each ZIP |

Each ZIP comment records the Git commit. The builder verifies extracted bytes, then checks installation for both clients from the installer and source packages. Test the plugin separately using `claude --plugin-dir PATH_TO_CLAUDE_ZIP` and look for `/roblox-studio:roblox-vfx`. Before publishing, match the tag with `python3 scripts/install.py --version` and attach all three ZIPs and the checksum file to the same release.

Check the downloaded files against a trusted copy of `SHA256SUMS` before extracting. Use `sha256sum -c SHA256SUMS` on Linux or compare `Get-FileHash -Algorithm SHA256 *.zip` on Windows. Run the [installer checks](install.md) in a disposable root first.
