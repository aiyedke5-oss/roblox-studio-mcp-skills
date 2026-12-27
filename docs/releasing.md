# Release checklist

Use semantic versions for this collection. A patch corrects a compatible implementation or document. A minor version adds workflows or templates. Call out migration steps for interface changes, particularly during 0.x. Keep upcoming changes under Unreleased in the [changelog](../CHANGELOG.md).

1. From a clean checkout compare the catalog, installer and source references. Run [local checks](testing.md), including separate install, check, update and backup removal in a disposable root. For changed interfaces verify the previous configuration and document any new sibling ModuleScripts.
2. Inspect executable and binary changes, attribution, credentials and media. Record the exact Studio build, target, test evidence and missing coverage. Check the full Windows and Linux workflow for the commit.
3. For an authorized release, finalize version and date, review the resulting commit and wait for its checks. Create an annotated tag on that commit. Point the GitHub release at the same tag and include changes, system requirements, migration and known limitations. Preserve existing tags.
4. Download a fresh tagged checkout. Verify the documented install commands and a standalone skill. If a published version needs correction, document the issue and ship a new version. Avoid moving a published tag.

A push to main runs validation. It does not publish a release, change Studio permissions or upload any Roblox content.
