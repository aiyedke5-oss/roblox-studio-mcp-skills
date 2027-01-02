# Six-month development roadmap

**January–June 2027** · [Report a workflow issue](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues/new?template=field-report.yml) · [Testing guide](docs/testing.md) · [Reference media](ASSET_LICENSES.md)

The goal is to make each skill easier to install and more reliable on real creative tasks while reducing unnecessary MCP traffic. These are targets for the next six months. January establishes the baseline. We will publish misses and unmeasured results alongside improvements.

## Monthly milestones

| Month | Work | Evidence for review |
| --- | --- | --- |
| January | Establish a repeatable baseline for VFX, GUI Design and 3D Modeling. Review media with unresolved permissions. | Publish six fixed briefs, two per skill, with English and Turkish wording. Run each brief three times per client using the same language for each comparison. Record all 36 outcomes and prioritize the first original replacement captures. |
| February | Improve installation, upgrades and discovery in Codex and Claude Code. Make recovery instructions easier to follow. | Exercise fresh installs, upgrades with local edits and backup restoration for each client on Windows and Linux. Report all 12 results, verify discovery of all three skills after installation and aim for zero lost edits. Publish paired setup and recovery guides. |
| March | Improve VFX timing, GUI interaction and reference selection. Reduce repeated inspections and large MCP responses. | Review an impact and a looping effect, then a rewards panel and a localized menu. Capture onset, peak, fade and retrigger behavior. Test both screens in English and Turkish at phone and desktop widths with no clipped actions or broken focus. Publish a first comparison of tokens and calls. |
| April | Improve 3D Modeling guidance and Blender animation transfer. Start with silhouette and scale before detailing. | Deliver a hinged prop and a rigged creature with one original animation each. Compare Blender and Studio captures at the start, midpoint and end. Check scale, pivot, joint motion and a loop boundary. Target a timing difference of at most one source frame for each marked event. |
| May | Optimize models and mobile performance. Check whether simpler geometry and fewer particles improve frame times. | Reduce triangle counts by at least 15% on both April models while retaining silhouette and motion. Aim for a 10% reduction in 95th-percentile frame time in one effects-heavy scene on a physical phone. Publish before and after captures, device details and measurements. |
| June | Repeat the January evaluation, close regression gaps and publish the six-month report. | Report 36 follow-up runs and separate results for each client. Aim for at least 16 successful runs out of 18 per client, with no skill below its January success rate. Publish an English and Turkish quick start for each skill and review all five guide pairs for matching commands and examples. |

## How we will measure progress

- **Creative quality.** Keep one English and one Turkish brief per skill in the comparison. Before the first run, define the required behavior and visual checks for each brief. A pass requires both. Use the [Studio checklist](tests/README.md) and save comparable views. Record failures, unavailable tools and retries.
- **MCP efficiency.** Target **15% fewer tokens** in MCP requests and results and **10% fewer tool calls** per completed brief by June. Include retries. Compare the median of three runs for each matched brief and client, then report the median percentage change per client. Keep the model, scene and tool versions fixed where possible. Flag version changes, label estimates and report missing measurements separately. Count a saving only when quality holds and all required checks still run.
- **Mobile performance.** Use the same phone, graphics settings, camera path and effect schedule. After warm-up, compare the median of three 60-second samples for each version. Record frame times, triangles, active particles and memory. Report simulator checks separately if physical hardware is unavailable.
- **Automated coverage.** By June, cover at least three previously untested failure modes identified through reports or the benchmark. For each, preserve a reproducer, demonstrate failure before the fix and verify recovery on Windows and Linux. Track covered behaviors and skipped checks separately from test totals.

## Community and maintenance

Review [issues](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/issues) every two weeks. Publish one monthly progress note with measured results, outstanding reports and the next priority. Link fixes to reproducible reports when available. Review the [asset register](ASSET_LICENSES.md) before proposing any media changes and seek maintainer approval before replacing a reference.

## How six months of Codex OSS access would help

If granted, six months of access would let the maintainer run the same Codex briefs at baseline, during iteration and at the final review. In January and February, Codex could reproduce installation reports in disposable projects and draft regression tests. From March through May, it could compare MCP traces, identify repeated reads and prepare smaller changes for review. In June, it could rerun the briefs and check English and Turkish instructions against the same commands.

The maintainer would review the changes, run Claude Code independently and verify visual quality in Studio and Blender. Device measurements and distribution permissions require separate evidence. The monthly reports would show which changes improved outcomes and which still need work.
