## Creative request or packaging issue

Give a short example prompt or installer command. Which skill or shared component changed? What should a user see now?

## Scope and recovery

Who owns the changed state? Describe permissions, generated files, external effects, migration and how to undo the change, where relevant.

## Evidence

| Check | Baseline | Observed after change or reason skipped |
| --- | --- | --- |
| Offline commands and regression | | |
| Studio build and mode, server and client separately | | |
| Device or emulator, viewport and input | | |
| Repeat, cleanup and rollback | | |

For comparisons include matched inputs and any first-attempt failure. Separate grader controls from agent runs. Link sanitized evidence when available.

## Review

- [ ] I checked the affected skill in isolation or explained why this does not apply.
- [ ] For reference changes I checked a different subject, language or visual style from the example.
- [ ] For installer changes I tested a fresh root and a previous version with a local edit.
- [ ] I removed private data and included provenance for any new media.
- [ ] I reviewed trust boundaries and kept untrusted code away from live credentials and places.
- [ ] I documented user-visible changes and migration steps where necessary.
