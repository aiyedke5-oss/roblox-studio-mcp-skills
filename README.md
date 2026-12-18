# Roblox Studio MCP Skills

Three [Codex skills](https://developers.openai.com/codex/skills/) for editing Roblox worlds, reproducing gameplay bugs, and securing Luau remotes. They guide an agent through decisions such as which instance to change, what counts as a passing test, and where a purchase must be validated.

The Studio workflows use Roblox's built-in Model Context Protocol (MCP) server. This independent project ships instructions and one Luau example. It installs no Studio plugin and grants no permissions.

## Choose a skill

| Skill | When to use it | What to expect |
| --- | --- | --- |
| [`safe-mcp-world-building`](skills/safe-mcp-world-building/SKILL.md) | Build or modify Parts and Terrain | A scoped preview, bounded changes, readback and recovery steps |
| [`mcp-playtest-debugger`](skills/mcp-playtest-debugger/SKILL.md) | Reproduce a bug or verify a fix | Steps, client/server evidence and a verdict for each case |
| [`luau-server-authority`](skills/luau-server-authority/SKILL.md) | Review or implement server-side remote handlers | Permission checks, rate limiting, transaction safeguards and a [shop example](skills/luau-server-authority/references/shop.md) |

Source-only Luau reviews work without Studio. The security skill focuses on gameplay permissions and economy logic. Roblox's physics prediction settings are outside its scope.

## Install in Codex

Clone this repository and copy the complete skill directories into your user skills directory. In PowerShell, the following commands skip existing installations.

```powershell
git clone https://github.com/aiyedke5-oss/roblox-studio-mcp-skills.git
Set-Location roblox-studio-mcp-skills
$target = Join-Path $HOME '.agents/skills'
New-Item -ItemType Directory -Force -Path $target | Out-Null
Get-ChildItem -Directory -LiteralPath './skills' | ForEach-Object {
    $destination = Join-Path $target $_.Name
    if (Test-Path -LiteralPath $destination) {
        Write-Warning "Skipping existing skill $destination"
    } else {
        Copy-Item -LiteralPath $_.FullName -Destination $destination -Recurse
    }
}
```

On any platform, you can also copy individual folders from `skills/` into `.agents/skills/` at the root of a project for repository-local use. Keep `SKILL.md`, `agents/` and any references together. In Codex CLI, type `$` to check the skill picker. Restart Codex if the new entries do not appear. To update a copied skill, review the differences before replacing your copy.

## Connect Roblox Studio

1. Install the latest Roblox Studio and a Codex client with local stdio MCP support. Only connect clients you trust. The server can access other places available to your Studio account.
2. In Studio, open **Assistant → … → Manage MCP Servers** and turn on **Enable Studio as MCP server**.
3. Select **Codex CLI** in **Quick connect** if available. Otherwise follow the [official Studio MCP setup](https://create.roblox.com/docs/studio/mcp) and [Codex MCP configuration](https://developers.openai.com/codex/mcp/). Restart the client after configuring the connection.
4. Open a disposable local place. Ask Codex to run this read-only check before editing.

> List connected Roblox Studio instances. Identify my local test place, report its mode and available data models, and inspect only the top level of Workspace. Make no changes.

If no instance appears, check the Studio connection indicator and client configuration. If several match, specify the intended file or place ID.

### Tool availability

The [Roblox tool guide](https://create.roblox.com/docs/studio/mcp) describes the following capabilities. Check the tools and argument schemas exposed by the connected server for each session.

| Task | Relevant tools |
| --- | --- |
| Select a Studio instance and check state | `list_roblox_studios`, `get_studio_state` |
| Inspect a map and run scoped Luau | `search_game_tree`, `inspect_instance`, `execute_luau` |
| Control a playtest and collect logs | `start_stop_play`, `get_console_output` |
| Trace and edit scripts | `script_grep`, `script_read`, `multi_edit` |

Pass the selected `studio_id` to targeted calls. Some servers also expose `list_roblox_skills`, `get_roblox_skill` and `get_best_practices`. Follow their instructions when present. If a capability is missing or denied, report the limitation and complete only the supported steps.

Preview, rollback and test verdicts are procedures in these skills. Their reliability depends on the captured state and the evidence available.

## Try it in Codex

Replace the example file and object names with your own.

> $safe-mcp-world-building Preview 12 anchored lights along the east pier in Harbor.rbxlx. Identify overlaps and explain how to undo the batch. Do not edit yet.

> $mcp-playtest-debugger In my isolated test place, collect one coin. Check that the server balance and client counter each increase by one. Report the first relevant stack trace and stop the run you started.

> $luau-server-authority Review Shop.server.luau for forged prices and duplicate grants. Show the smallest safe change and test cases. Leave the file unchanged.

## Safety principles

- Confirm the target and scope before writing. Keep a recoverable copy for destructive edits. Never assume a timed-out operation did nothing.
- Keep authored changes in Edit separate from observations in Play. Preserve sessions started by someone else.
- Isolate live services. Studio can access production data when API access is enabled. Follow Roblox's [data store guidance](https://create.roblox.com/docs/cloud-services/data-stores) and use a separate test environment.
- Treat client input as untrusted. Validate permissions and commit rewards on the server. The example resets on rejoin and does not implement persistence.
- Keep logs free of credentials and personal data. Saving, publishing and changing permissions require explicit scope.

## Contributing

Open an issue or pull request with a concrete prompt, expected behavior, observed behavior and a minimal reproduction. For tool changes, include the relevant Roblox documentation and note any differences in your server's schema. Remove private identifiers from logs.

Keep each skill independently installable. Check frontmatter and UI YAML, follow relative links, and run the skill-creator validator when available. Exercise changed workflows in a disposable place and identify anything you could not test. Record user-facing changes in the [changelog](CHANGELOG.md).

## License

Released under the [MIT License](LICENSE).
