# Two independent Studio comparisons

**25 December 2026 · Windows Studio · solo client · one pair per brief**

Four fresh agent sessions built two playable interfaces. Each pair received the same complete brief. A worked without skills. B explicitly used the staged UI skill's written guidance. Neither saw a reference screen, the concept boards, the other solution or the parent conversation. Both used the same inherited model and reasoning settings, local files and Luau CLI. The sessions had separate work directories on a shared host. One evaluator inspected the generated commands, ran each in its own unpublished Studio file and reviewed the actual frames. The evaluator knew which arm was which.

This is a descriptive comparison. There was no blind panel, statistical sample, timing comparison or test of automatic skill routing. The first passes used the skill at `3b89a52`. Follow-up work on Mothpost used its own captures and revised guidance. Keep that extra review time in mind. See [replay instructions](benchmarks.md), [original artwork and prompts](visual-assets.md) and the [review rubric](../skills/roblox-ui-auto-layout/references/visual-style/review.md).

## Mothpost · choose a courier

The [shared brief](../benchmarks/fixtures/mothpost/brief.txt) supplied the same four illustration IDs and sprite rectangles. The agents designed with those components. Neither agent generated the moths. The relevant differences are framing, hierarchy, use of the supplied art and interaction.

| Without skill · first pass | With skill · first pass |
| --- | --- |
| ![Dark stationery panel with three cream cards](images/trials/moth-a-wide.jpg) | ![Three arched mounts against the valley](images/trials/moth-b-wide.jpg) |
| [Portrait](images/trials/moth-a-phone.jpg) · [Landscape](images/trials/moth-a-short.jpg) · [Tablet](images/trials/moth-a-tablet.jpg) | [Portrait](images/trials/moth-b-phone.jpg) · [Landscape](images/trials/moth-b-short.jpg) · [Tablet](images/trials/moth-b-tablet.jpg) |
| [Dispatch](images/trials/moth-a-sent.jpg) · [Landscape receipt](images/trials/moth-a-receipt.jpg) | [Dispatch](images/trials/moth-b-sent.jpg) · [Landscape receipt](images/trials/moth-b-receipt.jpg) |

- **Choice.** A gives time and capacity a clear baseline, with contrasting line icons and large names. Paper under all three moths makes the cards easy to scan. The frame consumes scenery and the receipt has more empty space. B uses a different dark arch per courier and carries the paper into the dispatch slip. The violet and orange silhouettes stand out above the arches. Its check collides with Luna's wing and the small watch loses contrast. Both chose three adjacent options.
- **Motion.** On Ember the A moth rotated to −4° on hover and +3° on press, then the selection pulse grew from 0.55 to 1. B scaled the subject to 1.04 and 0.935, then the receipt illustration rotated from −11° back to level on dispatch. The change in pose in A is easier to spot. B's restrained lift keeps attention on the courier. These are client property observations. Still images cannot establish timing quality.
- **Use.** Both went from Luna to Ember to Nova, showed a 12-minute Nova dispatch and reset to Luna. In another playthrough, both retained Nova across portrait selection and landscape dispatch, then reset. Both dispatched Ember on the simulated tablet. In short landscape the Send hit area measured 43.42 px high in A and 46.46 px in B. The 44 px threshold is a project review target. The small A button still activated.

### What changed after looking at the captures

The [early B capture](images/trials/moth-b-cold.jpg) shows blank mounts despite a positive load check. The agent inspected only its own frames. Its first repair provided [monograms that got stuck](images/trials/moth-interim-fallback.jpg). A separate client probe observed `IsLoaded` change from false to true with zero signal callbacks. Fourteen illustration and shadow layers stayed at 0.995 transparency. The [probe](../benchmarks/check_screen.luau) now reports layers at or above 0.98 so a reviewer can check them after transitions.

The next repair bounded the visible page's readiness check, retried on page changes and kept controls usable. The revised captures show all three moths. The check sits below the wide arch and away from the wings on phones. The narrower case has stronger labels and a 70.68 px Send target. The ornate names still have finer strokes than A's. The revised version is my preference for atmosphere and dispatch feedback. A remains a strong alternative for comparing small values.

![Revised Mothpost with illustrated arches and a sealed dispatch slip](images/trials/moth-revised-wide.jpg)

[Portrait](images/trials/moth-revised-phone.jpg) · [Landscape](images/trials/moth-revised-short.jpg) · [Tablet](images/trials/moth-revised-tablet.jpg) · [Dispatch](images/trials/moth-revised-sent.jpg) · [Landscape receipt](images/trials/moth-revised-receipt.jpg)

The revision repeated the desktop, rotation and tablet flows. Zero near-transparent image layers remained on its settled selection screens. In a separate transient client copy, clearing Luna's portrait and shadow image strings left a [legible fallback](images/trials/moth-revised-placeholder.jpg). Ember still dispatched. This simulated missing art only. A real moderation or permission denial was not tested.

## Driftglass · sample an air layer

The [unseen theme](../benchmarks/fixtures/driftglass/brief.txt) was a balloon-borne weather instrument. No art, visual references, external assets or image tools were available to either agent. Both drew the instrument using native shapes, gradients and type. The clouds, balloon and telescope remain editable.

| Without skill | With skill |
| --- | --- |
| ![Cream instrument rail beside a landscape window](images/trials/drift-a-wide.jpg) | ![A balloon and vertical scale in a full-bleed sky](images/trials/drift-b-wide.jpg) |
| [Portrait](images/trials/drift-a-phone.jpg) · [Landscape](images/trials/drift-a-short.jpg) · [Tablet](images/trials/drift-a-tablet.jpg) | [Portrait](images/trials/drift-b-phone.jpg) · [Landscape](images/trials/drift-b-short.jpg) · [Tablet](images/trials/drift-b-tablet.jpg) |
| [Miss](images/trials/drift-a-miss.jpg) · [Sample](images/trials/drift-a-sample.jpg) | [Miss](images/trials/drift-b-miss.jpg) · [Sample](images/trials/drift-b-sample.jpg) |

- **Composition.** Both independently chose sunset colors, an orange striped balloon and left-hand readings with a right-hand altitude scale. A's layered hills, cloud details and repeated emblem have more character. B gives the balloon breathing room, carries its horizon into the controls and states the sampled altitude explicitly. The balloon's basket can touch the band before the center reading enters it. Read the number and marker. I would make that reference point more prominent.
- **Usability.** A's Edit preview emphasizes the unit over the number, corrected by the running controller. A's default mobile joystick and jump button overlap the lower UI even though the rectangle probe passed. B moves the controls to one row in portrait. B's scenery covers the default movement controls. TouchGui was still enabled behind it. That composition suits the full-screen task. A game needing movement during play would have to reserve those regions. The axis type is small in both landscape captures.
- **Motion and input.** A's Up hover scale reached 1.014, its pressed face changed color and the balloon rig rocked back to zero. B changed the face on hover and press, rotated its balloon and faded the sampling edge. Both gave a directional retry hint at 300 m, advanced through 400 to 500 m and accepted a sample there. Both reset to 300 m and a 100–200 m target. Tablet sampling at 200 m, portrait at 600 m and landscape at 100 m succeeded on each. Desktop shows round one. The three device comparisons show round two.

The new instrument demonstrates one application beyond the studies. The convergent art direction and strong control result give little evidence for a general creativity advantage.

## Measurement boundaries

- Each place had one client controller inside a direct `StarterGui` screen. Control-screen descendant counts were 500 / 351 for Mothpost A / B, 446 after revision, and 1,488 / 691 for Driftglass A / B. Counts exclude separate scenery screens. No frame-time or memory advantage was measured.
- The **usable roots** measured 1583 × 706 on desktop, 401 × 720 and 750 × 323 on the simulated iPhone 17 Pro, and 1375 × 974 on the simulated 13-inch iPad Pro. Capture pixels include the surrounding viewport. Phone images may be scaled. Stock bars and the simulated pointer can appear. The empty local worlds have no gameplay floor.
- Studio mouse input and simulated touch drove actual client buttons. In the first portrait replay the intended Y of 608 arrived as 546. A temporary client listener verified a corrected touch at 608 and an Activated event before retrying. Calibrate each viewport. Do not embed that displacement in a UI. During an intermediate Mothpost run a default chat script logged a wait warning. It did not recur on the final run.
- The [illustrated studies](../skills/roblox-ui-auto-layout/references/visual-style/studies.md) are design references. The JPEGs on this page are Studio captures. They cover local English sessions only. Physical hardware, gamepad navigation, localization, reduced-motion behavior on devices, multiplayer, public availability of the uploaded art and production performance remain unverified. No experience was published.
