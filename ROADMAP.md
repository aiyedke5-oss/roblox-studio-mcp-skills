# Roadmap

Pick a small problem below or [describe one from your own project](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=field-report.yml). These are proposed tasks, with no release date or claim of work already assigned. Check [open issues](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues) for overlap first.

## Good first issues

| Task | Smallest useful change | Done when |
| --- | --- | --- |
| Route a localized task | Add one Turkish inventory phrase and one unrelated negative phrase to [the routing tests](tests/test_route.py). Extend the local vocabulary narrowly. | The inventory resolves to the same ordered owners as its English equivalent, unrelated prose returns no skills, and explicit overrides still work. Document the supported phrases. |
| Test an interrupted copy | In [the Explorer tests](tests/test_sync_explorer.py) inject failure on the second replacement in a temporary tree. | Verify that no temporary file survives, the missing changes are reported on check and a new write converges. Never write the real skills tree in this test. |
| Test one long label | Use [the held-button fixture](benchmarks/fixtures/held-button/brief.txt) with an expanded translation and one narrow viewport. Keep the original fixture unchanged. | Attach the viewport, rendered bounds, focus target, activation count and a redacted comparison after release outside the button. |
| Check one compatibility change | Compare a single operation from the [capability record](docs/compatibility.md) against a newer tool schema in a disposable place. | Include builds, argument changes, actual result and fallback. Keep the earlier observation dated and distinguish unavailable tools from failures. |

## Further investigations

| Question | Existing evidence | Next independent check |
| --- | --- | --- |
| Does a returning player recover the previous state? | The [combat session](docs/evidence/combat-rejoin.json) used a different returning client. The [stock race](docs/evidence/stock-race.json) tested two buyers. | In an approved isolated environment, reconnect the same player after a lost response. Verify the session transition, one durable grant and no second charge. Keep simulated and real reconnects separate. |
| Does the bag remain usable on hardware? | [Visual trials](docs/visual-trials.md) describe earlier Studio observations. | Use a physical phone or controller, name the device class and repeat selection at the last row. Record idle scale, focus restoration, input count and whether any action was hidden. |
| Which parts of the coast cost the most? | The [design study](docs/reference-study.md) gives a blockout comparison and expected effects. | Use one camera path, seed and device profile. Compare frame-time percentiles, memory and live instance counts for bare, dressed and post-combat views. Include repeated runs and quality settings. |
| When does an installed skill help? | The [dashboard](docs/benchmarks.md) separates historical results from grader controls. | With access to isolated clients, start with a single paired Q–W repair and a discovery negative. Record first attempts, actual reads, time and missing evidence. Publish ties and losses. |

Use [Contributing](CONTRIBUTING.md) for a patch and [community review](docs/community.md) for evidence standards. No public game, production data, paid feature or redistribution of source artwork is required to contribute.
