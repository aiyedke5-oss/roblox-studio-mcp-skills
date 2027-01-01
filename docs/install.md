# Install and recover skills

Use the [current ZIP](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/archive/refs/heads/main.zip) for dual-client support. The older v0.5.0 archive predates these options. Extract the archive and run the [offline installer](../scripts/install.py) with Python 3.12+. On Windows substitute `py -3` for `python3`, or double-click `Install-Windows.cmd`.

| Client | Personal skill directory | Example command after restarting |
| --- | --- | --- |
| [Codex CLI](https://developers.openai.com/codex/skills/) | `~/.agents/skills` | `$roblox-gui-design` |
| [Claude Code](https://code.claude.com/docs/en/skills) | `~/.claude/skills` | `/roblox-gui-design` |

Use `python3 scripts/install.py update --client both` to install or upgrade both copies. Replace `both` with `codex` or `claude` for one client. Omitting the client keeps the Codex default. Each personal copy needs about 88 MiB. The installer checks both destinations before writing. Filesystem failures after that point can still leave a partial installation.

**Without Python** you can copy complete skill folders from `skills/` to either directory above. Back up existing folders first. Manually copied folders lack the installer's receipt. For Claude Code you can also use the [plugin](../README.md#claude-code-without-python) instead of copying files. Avoid installing the same skill twice in one client.

## Try one project

Replace `my-project` with your project's path. This example installs GUI Design in the project's `.agents/skills` and `.claude/skills` directories. For an exact custom destination, supply `--root PATH` alone in place of both `--project` and `--client`.

```sh
python3 scripts/install.py install --client both --project my-project --skill roblox-gui-design
python3 scripts/install.py check --client both --project my-project --skill roblox-gui-design
```

For the entire collection omit `--skill NAME` from both commands. In the source checkout you can [test client discovery](routing.md#local-client-enumeration) using temporary projects.

- `doctor` reports the Python and installer versions, CLI availability, destination, receipt version and content drift. Check the [Studio connection](../README.md#connect-roblox-studio) separately.
- `list` reports absent, managed, legacy or protected. It never creates a root. `check` fails when any selected folder lacks a matching managed receipt or differs from the source files.
- `install` skips existing folders. `update` installs absent selections and migrates unchanged recognized copies. Before upgrading, run the same command with `--dry-run` or PowerShell's `-DryRun`. The preview cannot predict write access or future filesystem changes.
- `remove --skill NAME` moves one recognized copy to a printed backup folder beside the skills directory. Updates also back up each replaced copy. A backup can contain private local information. Keep it outside public repositories and remove it from a project's Git staging area if necessary.

## Upgrade to the three-skill collection

Use the same client and project settings as the original install. The following example targets Codex by default. Add `--client claude` or `--client both` to each command as needed.

```sh
python3 scripts/install.py doctor
python3 scripts/install.py update --dry-run
python3 scripts/install.py update
python3 scripts/install.py check
```

Version 0.5.0 installs 3D Modeling as `roblox-3d-modeling`. The doctor command flags an existing `roblox-mesh-materials` folder. Review your local edits and move that old copy outside the discovery root to avoid duplicate suggestions. Other directories stay untouched. Restart the client and check its skill list.

The installer recognizes exact manual GUI and VFX copies from v0.3.0 and v0.4.0, an unchanged standalone GUI installation with its original receipt, older single-line fingerprints and managed v0.4.0 and v0.5.0 installs. File checksums determine whether the content is current.

| Doctor status | Next step |
| --- | --- |
| `absent` | Run install or update. Check the reported package size before copying. |
| `managed` | Use check to verify the files. Preview update for an older release. |
| `legacy` | Preview update to see which recognized folders will receive a backup. |
| `protected` | Compare local edits with a fresh install in a separate root. Updates stop before replacing any selected folder. |

## Recover a backup

First run `list`. A partially completed collection may include both old and new skills. If a newer copy occupies the destination, preserve it separately before restoring. Replace `BACKUP_FOLDER` with the exact printed folder ending in the skill name, then remove the dry-run option after reviewing the preview.

```sh
python3 scripts/install.py restore --skill roblox-gui-design --backup "BACKUP_FOLDER" --dry-run
```

Restore one client at a time. Include the original client and project settings or the custom `--root`. Restore checks that the backup is recognized, beside that skills root and named for the selected skill. It copies into an absent destination and leaves the backup intact. Use `doctor` to see the restored version. A check against a newer distribution can correctly report drift.

## Boundaries

The installer rejects links and [Windows junctions](https://docs.python.org/3.12/library/pathlib.html#pathlib.Path.is_junction), detects empty added directories, and bounds a skill to 1,024 entries, 32 path components, 8 MiB per file and 32 MiB total. The four VFX sequences use a separate limit of 3,072 entries and 80 MiB total. It skips Python caches and desktop metadata in the source. Added files in an installed copy count as edits. The tree fingerprint normalizes CRLF for Markdown, Luau, YAML and Python sources and preserves binary bytes. It establishes local consistency. Publisher identity requires separate trust in the distribution.

Only use trusted directories without concurrent editors. Replacement uses a sibling staging area, a destination recheck, a backup and a [rename](https://docs.python.org/3.12/library/os.html#os.rename) per skill. The installer attempts to restore the preceding copy if the final rename fails and the destination is still absent. A host failure, concurrent folder swap or permission change can interrupt recovery. Inspect the printed backup and staging area before retrying. There is no transaction spanning all skills.
