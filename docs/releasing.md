# Verify the two packages

Use a reviewed clean checkout and Python 3.12+ with the [QA dependencies](testing.md). Work from the repository root.

```sh
python3 scripts/release.py --check
python3 scripts/release.py --check-migrations
python3 scripts/release.py --output ../art-packages
```

The migration check needs the v0.3.0 and v0.4.0 tags. It rebuilds the GUI and VFX skills with Windows line endings and verifies their upgrades and backups alongside a fresh 3D Modeling installation.

Choose a new output directory. The compact `roblox-studio-mcp-skills-art.zip` contains the three independent skill folders, license, installer, wrappers and instructions. The `-source.zip` also includes documentation, tests and showcase files. Both archives include the 2,700 VFX frames and 169 sheets. Full showcase recordings stay on the media branch. The source commit is stored in each ZIP comment. Building these packages creates no tags or GitHub releases.

Check the downloaded files against a trusted copy of `SHA256SUMS` before extracting. Use `sha256sum -c SHA256SUMS` on Linux or compare `Get-FileHash -Algorithm SHA256 *.zip` on Windows. Run the [installer checks](install.md) in a disposable root first.
