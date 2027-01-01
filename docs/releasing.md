# Verify the two packages

Use a reviewed clean checkout and Python 3.12+ with the [QA dependencies](testing.md). Work from the repository root.

```sh
python3 scripts/release.py --check
python3 scripts/release.py --check-migrations
python3 scripts/release.py --output ../art-packages
```

The migration check needs the v0.3.0 and v0.4.0 tags. It rebuilds the GUI and VFX skills with Windows line endings and verifies their upgrades and backups alongside a fresh 3D Modeling installation.

Choose a new output directory. Both archives include six modeling references, nine GUI examples, 2,700 VFX frames and 169 review sheets. Full VFX showcase recordings stay on the media branch.

| File | Contents |
| --- | --- |
| `roblox-studio-mcp-skills-v0.5.0.zip` | Three skill folders, license, installer, wrappers and quick start |
| `roblox-studio-mcp-skills-v0.5.0-source.zip` | Everything above plus documentation, tests, QA scripts and showcase files |
| `SHA256SUMS` | SHA-256 digest for each ZIP |

Each ZIP comment records the Git commit. The builder verifies extracted bytes and runs a clean install from both packages. It leaves tagging and publication to the maintainer. Before publishing, match the tag with `python3 scripts/install.py --version` and attach both ZIPs and the checksum file to the same release.

Check the downloaded files against a trusted copy of `SHA256SUMS` before extracting. Use `sha256sum -c SHA256SUMS` on Linux or compare `Get-FileHash -Algorithm SHA256 *.zip` on Windows. Run the [installer checks](install.md) in a disposable root first.
