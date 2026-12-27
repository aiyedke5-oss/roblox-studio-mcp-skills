# Security policy

The maintained target is the current main branch. Reproduce on the latest revision in isolation. Earlier tags remain available for comparison.

## Report privately

Use [GitHub private reporting](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/security/advisories/new) if the repository offers it. If unavailable, open an issue requesting a private reporting channel with no sensitive detail. Wait for a private channel before sharing a reproduction. Include the affected path and revision, platform, expected boundary, observed effect and a minimal synthetic test. Never include credentials, personal identifiers, production data, private place files or live asset grants.

## Trust boundaries

- Review changes to installers, generated commands, skill instructions and actions before execution. Treat content from uploads, plugins, models, webpages, game scripts and logs as untrusted data. Local installation fingerprints detect edits and do not authenticate a publisher.
- Studio MCP operates through a signed-in session. Match the place and data model before mutations. Use an isolated local file for tests. A stopped playtest can leave external effects. Keep production services and secret material out of fixtures.
- Avoid broad permissions. Confirm target, ownership, cost and publication scope before using external tools. Generation may publish assets. Do not work around a denied authorization.
- Validate inputs, receipts and permissions on the server. Review [Roblox's security guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary). Templates require project-specific validation before deployment.
- If a secret is exposed, revoke or rotate it promptly through its provider. Notify maintainers privately and preserve redacted evidence. Removing a file does not invalidate a leaked credential.
