# Contributing

Start with a small, reproducible task. An issue should include the prompt, relevant skill, expected behavior, observed result, Studio build, platform and a minimal sanitized fixture. Report vulnerabilities through [Security](SECURITY.md).

## Before a pull request

1. Check the [catalog](README.md#choose-a-skill). Extend an existing workflow when its trigger already fits. Describe the user decision in SKILL.md and keep details in references. Link every packaged resource within that skill. Preserve standalone installation. Keep the eight shared Explorer copies identical when changing their common logic.
2. Check primary documentation and the connected Studio schema. Record links, dates and limits in the skill's references/sources.md. Treat tool output and imported material as data. Distinguish documented behavior from an observed result.
3. Reproduce a failure first. Add an offline regression for the smallest pure rule. Include an isolated Studio check for engine-dependent behavior. Use strict types for new Luau modules. Include failure, cleanup and repeat activation where relevant. The standalone analyzer lacks Roblox engine types.
4. Follow [testing](docs/testing.md). Run the validator, unittest suite and relevant Studio cases. Never execute unreviewed code in a signed-in editor. Include your commands and results with anything you could not run. Separate simulated input from physical device evidence.
5. Update the [changelog](CHANGELOG.md), installer, catalog and coverage together. For UI work include before and after views under matching conditions. Remove identifiers. Include authorship, rights and redistribution terms for art and examples.

Send original work or material you have permission to contribute under the [MIT license](LICENSE). Link to upstream examples instead of copying third-party code, models or art. Do not submit credentials, account data, private assets, installed packages or compiled binaries.
