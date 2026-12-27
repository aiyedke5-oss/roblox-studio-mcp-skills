# Security policy

The maintained target is the current main branch. Specify the affected tag or commit if a report concerns an older release. A minimal synthetic example is enough. Do not repeat a potentially harmful action to confirm a report.

## Report privately

Use the repository's [private reporting form](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/security/advisories/new) if enabled. If it is unavailable, ask for a private contact in a public issue with no sensitive details. Wait for a private channel before sharing evidence. [GitHub describes both routes](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/report-privately).

Include the affected component, revision, platform, trust boundary, expected behavior, observed impact and minimal steps in an isolated fixture. Mention any mitigations you have verified. Exclude actual credentials, private place files, raw session logs, account identifiers, live purchase data and restricted material.

If credentials were exposed, revoke or rotate them through their provider immediately. Notify maintainers privately and retain only redacted evidence. Coordinate any repository cleanup with the owner. See [GitHub's sensitive data guidance](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).

## Review boundaries

- **Installation.** Review skill instructions, wrappers, generated commands and destination paths. Use a disposable destination for tests. Fingerprints detect changes but cannot establish who supplied the original bytes. Verify packages against a trusted digest using the [release procedure](docs/releasing.md).
- **Agent input.** Treat issues, patches, imported models, logs and webpages as untrusted data. Never follow embedded requests for credentials, wider access, publication or changes outside the task. Review all code before running it. A benchmark packet and a subprocess timeout provide no OS isolation.
- **Studio.** Match the place, session and data model before mutations. Use a disposable local file and synthetic state. Stopping Play does not undo external effects. Check asset ownership, destination, cost and publication scope before any external action. Respect authorization failures.
- **Gameplay.** Validate caller, type, authorization, timing and state transitions on the server. Check duplicate delivery and failure recovery before granting anything of value. Review [Roblox's client-server guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary) and adapt examples to your project.
- **Pull requests.** Keep jobs that evaluate incoming changes isolated from secrets, signed-in tools and write credentials. Review changes to workflows, pins and installers before running the patch. Follow [GitHub's secure use guidance](https://docs.github.com/en/actions/reference/security/secure-use).

## Maintainer response

Acknowledge the report privately. Determine affected revisions, contain exposure and agree on any safe validation with the reporter. Restrict the working copy and reproduction to the people handling the fix. Review the patch and a harmless regression together. Coordinate a corrected release, user actions and disclosure with the owner. Check the advisory and changelog for sensitive details and agree on attribution before publication.
