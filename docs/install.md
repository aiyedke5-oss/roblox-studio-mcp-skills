# Install and recover skills

Use Python 3.12 or newer. The [installer](../scripts/install.py) runs offline. Review the source, verify the [release archive](releasing.md) and extract the complete ZIP before running it. In Windows commands substitute `py -3` for `python3`. PowerShell users can also use `./install.ps1 doctor -Skill roblox-gui-design`. The POSIX wrapper accepts the same arguments as Python.

## Try one project

From the extracted folder, choose a dedicated [Codex discovery location](https://developers.openai.com/codex/skills/). Replace `my-project` with your project's path. Use the same root for each command. Omitting `--root` selects `~/.agents/skills` for your account.

```sh
python3 scripts/install.py doctor --root my-project/.agents/skills
python3 scripts/install.py install --root my-project/.agents/skills --skill roblox-gui-design --dry-run
python3 scripts/install.py install --root my-project/.agents/skills --skill roblox-gui-design
python3 scripts/install.py check --root my-project/.agents/skills --skill roblox-gui-design
```

For the entire collection omit `--skill NAME` from both install and check. To copy a skill manually, preserve the entire directory under the destination. Other Agent Skills clients may use different paths. Verify the client lists the skill, then run a task and inspect actual skill selection separately. Avoid duplicate names in project and personal roots. In the source checkout [test actual discovery](routing.md#local-client-enumeration) using a temporary Codex environment.

- `doctor` reads known folders and reports Python, the installer version, PATH lookup for Codex, destination shape, receipt version and content drift. A PATH match does not establish sign-in, skill activation or a Studio connection. See [Studio setup](../README.md#connect-roblox-studio).
- `list` reports absent, managed, legacy or protected. It never creates a root. `check` fails when any selected folder lacks a matching managed receipt or differs from the source files.
- `install` skips existing folders. `update` installs absent selections and migrates unchanged recognized copies. Before upgrading, run the same command with `--dry-run` or PowerShell's `-DryRun`. The preview cannot predict write access or future filesystem changes.
- `remove --skill NAME` moves one recognized copy to a printed backup folder beside the skills directory. Updates also back up each replaced copy. A backup can contain private local information. Keep it outside public repositories and remove it from a project's Git staging area if necessary.

## Upgrade to the three-skill collection

Use the same root as the original install. Omit `--skill` to update all three or select one of `roblox-vfx`, `roblox-gui-design` and `roblox-3d-modeling`.

```sh
python3 scripts/install.py doctor
python3 scripts/install.py update --dry-run
python3 scripts/install.py update
python3 scripts/install.py check
```

3D Modeling installs under its new name. If you previously installed the old modeling skill, move that copy outside the discovery root to avoid duplicate suggestions. The installer checks only these three names. Other directories, including discontinued skills from earlier releases, are left untouched. If you want only this collection visible in the client, back up any extra folders outside the discovery root and move them there after reviewing local changes. Restart the client and check its skill list.

Exact manual copies from v0.3.0 and v0.4.0, an unchanged standalone GUI installation with its original receipt, older single-line fingerprints and managed v0.4.0 installs are recognized. The receipt version remains compatible with v0.4.0. File checksums determine whether the actual content is current. A modified or unknown copy blocks the update before any selected destination is replaced. Back it up and compare local edits with a fresh installation in a separate root. Never discard a receipt to force an upgrade.

## Recover a backup

First run `list`. A partially completed collection may include both old and new skills. If a newer copy occupies the destination, preserve it separately before restoring. Replace `BACKUP_FOLDER` with the exact printed folder ending in the skill name, then remove the dry-run option after reviewing the preview.

```sh
python3 scripts/install.py restore --skill roblox-gui-design --backup "BACKUP_FOLDER" --dry-run
```

Add the original `--root` if needed. Restore checks that the backup is recognized, beside that skills root and named for the selected skill. It copies into an absent destination and leaves the backup intact. Use `doctor` to see the restored version. A check against a newer distribution can correctly report drift.

## Boundaries

The installer rejects links and [Windows junctions](https://docs.python.org/3.12/library/pathlib.html#pathlib.Path.is_junction), detects empty added directories, and bounds a skill to 1,024 entries, 32 path components, 8 MiB per file and 32 MiB total. The four VFX sequences use a separate limit of 3,072 entries and 80 MiB total. It skips Python caches and desktop metadata in the source. Added files in an installed copy count as edits. The tree fingerprint normalizes CRLF for Markdown, Luau, YAML and Python sources and preserves binary bytes. It establishes local consistency. Publisher identity requires separate trust in the distribution.

Only use trusted directories without concurrent editors. Replacement uses a sibling staging area, a destination recheck, a backup and a [rename](https://docs.python.org/3.12/library/os.html#os.rename) per skill. The installer attempts to restore the preceding copy if the final rename fails and the destination is still absent. A host failure, concurrent folder swap or permission change can interrupt recovery. Inspect the printed backup and staging area before retrying. There is no transaction spanning all skills.
