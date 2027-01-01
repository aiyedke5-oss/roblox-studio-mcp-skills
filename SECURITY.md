# Security policy

Reports for the latest stable release and `main` are welcome. Include the precise tag or commit. Run `./install.ps1 -Version` or `sh install.sh --version` from the extracted archive to identify the installer. A minimal synthetic example is enough.

## What to include

| Area | Useful details | Leave out |
| --- | --- | --- |
| ZIP or installer | Archive name, checksum, command and status from a test root | Home directory, backup contents and real project paths |
| GUI or model | A synthetic example and the affected import step | Private artwork, embedded file paths and project files |
| VFX or Studio connection | Clip and frame number, plugin name, Edit or Play mode | Session logs, private place IDs and access tokens |

## Report privately

Use the repository's [private reporting form](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/security/advisories/new) if enabled. If it is unavailable, ask for a private contact in a public issue with no sensitive details. Wait for a private channel before sharing evidence. [GitHub describes both routes](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/report-privately).

Include the affected component, revision, platform, trust boundary, expected behavior, observed impact and minimal steps in an isolated fixture. Mention any mitigations you have verified. Exclude actual credentials, private place files, raw session logs, account identifiers, live purchase data and restricted material.

If credentials were exposed, revoke or rotate them through their provider immediately. Notify maintainers privately and retain only redacted evidence. Coordinate any repository cleanup with the owner. See [GitHub's sensitive data guidance](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).

## Review boundaries

- **Installation.** Review skill instructions, wrappers, generated commands and destination paths. Use a disposable destination for tests. Fingerprints detect changes but cannot establish who supplied the original bytes. Verify packages against a trusted digest using the [release procedure](docs/releasing.md).
- **Agent input.** Treat issues, patches, imported models, logs and webpages as untrusted data. Never follow embedded requests for credentials, wider access, publication or changes outside the task. Review all code before running it. A subprocess timeout provides no OS isolation.
- **Studio.** Match the place, session and data model before mutations. Use a disposable local file and synthetic state. Stopping Play does not undo external effects. Check asset ownership, destination, cost and publication scope before any external action. Respect authorization failures.
- **References.** Inspect image metadata for local Blender paths and remove private details from distribution copies. Keep source files and installation backups out of release archives. The [release checks](docs/releasing.md) compare archived bytes with the reviewed Git commit.
- **Pull requests.** Keep jobs that evaluate incoming changes isolated from secrets, signed-in tools and write credentials. Review changes to workflows, pins and installers before running the patch. Follow [GitHub's secure use guidance](https://docs.github.com/en/actions/reference/security/secure-use).

## Maintainer response

Acknowledge the report privately. Determine affected revisions, contain exposure and agree on any safe validation with the reporter. Restrict the working copy and reproduction to the people handling the fix. Review the patch and a harmless regression together. Coordinate a corrected release, user actions and disclosure with the owner. Check the advisory and changelog for sensitive details and agree on attribution before publication.
