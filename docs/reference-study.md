# Tidebound design study

Tidebound is a coastal encounter built around an aqua lagoon, a warm stone court, two coral shrines and an armored manta. This study records what a set of private concept sheets and clips suggested for that design. It includes no source artwork. Image numbers follow the study order. Time ranges are approximate positions in each edited clip, in seconds.

The observation columns describe visible shapes, relationships or motion. The design columns propose implementation choices and review checks. A picture cannot reveal the original triangle layout, rig, solver, particle settings, network authority or runtime cost. A cut can hide entire phases. Use the linked source to inspect implementations and the [verification record](v0.4.0.md) for tests actually run.

## Map composition and traversal

| Study | Observation | Application to the coast | Review |
| --- | --- | --- | --- |
| 01 · desert oasis | Repeated warm cliff shelves enclose an off-center lake. A sun motif aligns the entrance, plaza, stair and temple. Striped market canopies and a waterfall give the sides different identities. | Put a bright disc above the end of the main approach. Break the symmetry with a bazaar at one shoulder and a lighthouse at the other. Preserve open sky behind the landmark. | From avatar height, identify the main goal before moving and the way back from either side. Check that stalls and trees do not hide the fork. |
| 02 · green basin | A fountain anchors the lawn. Layered banks, an arch, a stair, a bridge and falling water mark transitions from one height to another. | Turn the center into a flat compass arena. Use stepped shores below it, a raised lookout beyond it and framed shrine crossings on the sides. Keep tall detail out of the combat floor. | Walk both bridge seams and all stair edges. Repeat with a moving chase camera and a dash. Check the path from the reverse angle. |
| Map clip · 0–7.4 | An overhead view resolves six pockets, four outward roads and a stream loop. | Draw the route graph first. Reduce it to arrival, left and right objectives, a reunion point and a terrace. Mark scenery-only water explicitly. | Compare an overhead mask of walkable space to the routes actually reachable in Play. |
| 7.4–10.6 | Pink crowns, three small islands and falling water make one district distinct. | Give Dawn warm crowns and Dusk cool crowns. Pair the color change with distinct skyline cues, props or signs. | Verify the two destinations remain distinguishable in grayscale. |
| 10.6–14.3 | A large tree interrupts the repeating hillside steps. | Offset the highest canopy from the stair axis. Vary branch heights and crown widths within a seeded range. | From the foot of the stair, the destination should still be visible between crowns. |
| 14.3–17.7 | Tall, pale walls narrow the snowy pass. | Use a short arch opening for compression before revealing the wider arena. Keep enough headroom for the camera. | Test approach and retreat with the largest supported avatar. Inspect camera clipping. |
| 17.7–21.5 | Open sand, a timber tower and a fork expose long sight lines again. | Use the light tower as an orientation cue across open water. Reserve one strong silhouette per decision point. | Look back from each shrine after distant scenery streams out and returns. |

[World](../demo/tidebound/World.luau) separates the route blockout from the dressed pass. Compare the same seed, camera, lighting and avatar in both. The grey pass omits dressing, so repeat reachability in the finished pass wherever solid props were added. In [Coast](../skills/safe-mcp-world-building/assets/templates/Coast.luau), sample a bridge from point A to B with height offset `4 × rise × t × (1 − t)` for `0 ≤ t ≤ 1`. The endpoints stay fixed and the midpoint rises by exactly the requested amount. Use the same samples for deck and rails. The arch divides a half-turn into 13 pieces, including one central key. A seeded tree uses three branches with offset crowns.

Build a small reusable kit before duplicating it. Count every generated part against the kit budget, including decorative pieces. Keep traversable geometry simple, give ornament explicit collision and query settings, and clear stale client references on stream-out. Inspect the return transition in a real client. See Roblox's guides to [modular environments](https://create.roblox.com/docs/tutorials/use-case-tutorials/modeling/assemble-modular-environments), [atmosphere](https://create.roblox.com/docs/environment/atmosphere) and [instance streaming](https://create.roblox.com/docs/workspace/streaming).

## Building a readable boss

Each row extracts one construction lesson. The [Sunken Regent](../demo/tidebound/Warden.luau) uses a broad navy core, articulated fin sections, gold leading edges, a changing jewel and a tapered tail. The server-facing proxy stays independent of presentation parts. Use frontal, side, overhead and three-quarter views at rest and maximum extension. First reduce the model to a solid silhouette. Then restore material breaks, accent lights and small details one layer at a time.

| Sheet | Observation | Construction and review |
| --- | --- | --- |
| 03 · piston machine | A single red lens sits inside gold trim. Exhaust stacks, a large claw and a rotary attachment give the sides different weights. | Center the jewel on a dark mass. Group moving pieces by pivot. Sweep the pose through its full range to check clearances around the centerline. |
| 04 · volcanic turtle | Heavy feet support stepped shell plates. Narrow molten channels lead toward a crater. | Use broad load-bearing shapes first and thin bright seams only at plate breaks. View the model from above with bloom disabled to check seam width. |
| 05 · harvest scarecrow | Ragged hems, straw cuffs, a bent brim, a crow and a curved blade break a thin vertical outline. | Give the ray one recognizable secondary contour, the articulated tail. Test that it separates from the fins at gameplay distance before adding ornaments. |
| 06 · ember dragon | Dark struts divide red membranes. A brighter edge follows the wing scallops. Repeating spines and bands get smaller toward the tail tip. | Divide each fin into a root and outer span. Test opposite extremes of their relative rotations for holes. Decrease segment width toward one bright tip. |
| 07 · spectral king | Silver trim follows a dark, hanging robe. Cyan light concentrates at the skull, staff and broken hem. An orb balances the staff. | Keep a continuous trim line along the leading edge. Restrict bright cyan to a few cues. In a bright lagoon, verify that the brow and jewel still read against the surface. |
| 08 · miniature creatures | A shared blue, white and gold family contains many distinct shapes. Antlers, feathers, tusks and wings identify small figures. | Test a thumbnail at actual bag size. Exaggerate fin width and eye separation until the manta remains identifiable without its name. Remove details that become noise. |
| 09 · storm griffin | Long outer feathers overlap shorter layers. Lightning cuts across the darker wing. A white ruff separates head and chest. | Stagger tapered wedge lengths and color the leading edge separately. Examine bright-on-dark inlays from below and above, including the mirrored side. |
| 10 · abyssal angler | A curved lure and tiny glowing spots frame an open dark mouth. Pale teeth outline the gap. | Use negative space under the face and paired angled brows. Preserve the dark gap when the body pitches forward. Avoid lights that merge into one blob at distance. |
| 11 · armored tyrant | Short arms, large rear legs and a long striped tail balance a heavy head. A pale underside exposes the body curve. | Check the center of visual mass in profile. Use a lighter belly to reveal banking. Follow the tail arc with decreasing section widths and readable bands. |
| 12 · venom widow | Eight narrow legs radiate from a compact body. Bright joint bands and a green mark stand out against deep purple. | Place a contrasting band at each important bend. During a charge, make the fin fold readable even if the jewel's color change is missed. |
| 13 · mimic chest | An arched lid hinges over teeth and a contrasting tongue. Thin straps, corner caps and an eye-shaped lock preserve the chest identity. | Set the hinge in local space and attach child detail to the moving group. Inspect closed, half-open and fully open states for drift, clipping and gaps. Apply the same test to the fin spars. |

A curved ornament can be prototyped with [Sweep](../skills/roblox-mesh-materials/assets/templates/Sweep.luau). Transport a cross-section along the path, advance the longitudinal UV by distance, and split UVs at the wrap. For `r` rings of `s` sides, two triangles per side per interval plus two fan caps give `2rs` triangles. Inspect tight turns for self-intersection. A mirrored transform reverses winding, so reverse the associated corner attributes together and check the normals under directional light. For rotational forms start with [Lathe](../skills/roblox-mesh-materials/assets/templates/Lathe.luau). Keep an inexpensive part fallback for unavailable mesh creation. Review [EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh) and [surface appearance](https://create.roblox.com/docs/art/modeling/surface-appearance) before choosing an import or runtime path.

## HUD, bag and reward states

The common visual language is a large illustrated symbol, thick type, a dark keyline, a fine top highlight and a darker bottom edge. Tidebound's direction is light, with warm action colors and deep ink against the aqua background. Reserve the strongest contrast for the current action. The following patterns also cover optional screens outside the encounter.

| Image | Observation | Interaction rule and test |
| --- | --- | --- |
| 14 · compact reset HUD | Top shortcuts and edge counters leave the center open. A small comparison appears over play. | Keep the view of the boss clear with the bag closed. With it open, prevent a press on the panel from triggering combat underneath. |
| 15 · winter shop | Four illustrated offers share a two-column frame. Owned and purchasable items have different labels. | Keep illustration behind a stable text area. Exercise available, pending, owned and failed states with long labels and repeated input. |
| 16 · reward requirement | Three reward symbols sit above a single progress gauge and two different actions. | Put the benefit before its cost. Include the numeric requirement in text and label any reset consequence before confirming. Test zero and exactly full. |
| 17 · paired comparison | Two aligned rows reuse icons across the current and next values. Arrows point toward the result. | Bind both columns from one state snapshot. On a narrow screen stack the pairs and repeat their labels. Never use the arrow as the only explanation. |
| 18 · six-screen family | Store, index, reward grid, reset, wheel and daily panels reuse a title strip, close button and dark body with varying accents. | Share a shell, safe margins, close behavior and focus restoration. Give each content type its own layout. Rapidly switch and close to catch duplicate connections. |
| 19 · weapon rows | Icon, rarity, stats and right-side actions repeat. A darkened item states the missing requirement. | Keep equipped, equip, buy and locked visually distinct. Recheck the selected item key after scrolling or filtering before submitting an action. |
| 20 · daily board | Six cells occupy two rows beside a tall seventh reward. | Place the featured card in its own container. At a narrow breakpoint move it below the grid. Verify the final action remains reachable by touch and focus. |
| 21 · fusion | A four-by-three inventory feeds three visible slots beside one large outcome illustration. | Keep slot order and selection keyed by item identity. Disable submission until all required slots are valid. Test deselection followed by inventory refresh. |
| 22 · launcher stack | Three outlined symbols have short captions, colored faces and small offset alert badges. | Use a prominent bag icon with a caption. Keep the badge inside the safe region and off the input path. Verify the full face accepts activation. |
| 23 · news reader | A left version list controls a dated feature banner and a long right-hand text pane. | Keep the selected entry visible. Allow the article to scroll independently. On small screens provide a direct return to the list with focus preserved. |
| 24 · claim states | Claimed tiles have a check and dim overlay. Today's button is bright. Future days are muted. A larger chest marks the end. | Pair each color with a word or symbol. Show success only after confirmation. Reopening after a delayed reply must show one grant and the correct remaining state. |
| 25 · evolution | Large before and after cards sit above two requirement bars and a precise shortfall. | Show the limiting requirement in words. Test alternate deficits and overfilled values. Clamp the bar separately from the displayed amount. |
| 26 · creature index | Category tabs, partial silhouettes, collection progress and a selected detail panel surround a scrolling grid. | Key focus and preview by inventory ID. Reset image, label, lock and listener state whenever a recycled tile gets a new key. Test rotation at the last row. |
| 27 · seasonal track | A timer and tabs sit above two horizontally aligned reward tracks. Perimeter illustrations extend past the frame. | Bind both tracks to one horizontal offset. Keep decorations clear of controls. Test expiration while open, missing artwork, and navigation to the last locked reward. |

The [local atlas](../demo/tidebound/Icons.png) has 3 × 3 cells in a 432 × 432 image. With zero-based index `i`, use a 144 × 144 crop starting at `(144 × (i % 3), 144 × floor(i / 3))`. Check the illustrated bag, currency and action symbols on both bright sand and dark water. Keep labels usable if imagery fails. See [Surface](../skills/roblox-gui-design/assets/templates/Surface.luau) and [Motion](../skills/roblox-gui-design/assets/templates/Motion.luau) for presentation, and [WindowGrid](../skills/roblox-ui-auto-layout/assets/templates/WindowGrid.luau) for fixed-height bindings.

At minimum review portrait, landscape and desktop with safe insets, longer strings, scrolling, keyboard or gamepad focus, touch release outside the control and reduced motion. Verify each close button and last visible action manually. A geometry probe alone cannot detect every occluded target. Roblox documents [screen containers](https://create.roblox.com/docs/ui/on-screen-containers), [buttons](https://create.roblox.com/docs/ui/buttons), [grid layouts](https://create.roblox.com/docs/ui/grid-table-layouts), [scrolling frames](https://create.roblox.com/docs/ui/scrolling-frames) and [9-slice borders](https://create.roblox.com/docs/ui/9-slice).

## Motion, effects and authoritative contact

The seven studies below separate anticipation, direction, impact and recovery. The times locate moments for comparison only. The numbered entries distinguish clips with similar titles.

| Clip | Approximate visible beats in seconds | Tidebound application |
| --- | --- | --- |
| A · blue slash | A crouch and shoulder turn lead a horizontal blue arc near 1.04. Two steeper slashes cross near 2.56. Repeats through 4–11.65 show star-like residue and the torso returning. | Rotate the shoulder before the wrist. Use a short two-point blade trail during Slash. Let sparks decay after the active interval. Verify that the return stroke cannot score another contact. |
| B · directed shots, take 5 | Opening blast around 0.08. Cuts near 2.7 and 7.1. A hand charge around 3.36 precedes directional bursts around 4.45, 6.22 and 9.91, followed by distant embers. | Anchor charge to the hand. Give Wave a stable world direction at release and a separate confirmed impact. Cancel the charge on stun, death or tool loss. |
| C · expanding ring | A ground ring and outward arcs occupy 0–2.37. A secondary burst appears near 4.7, fades near 6.8 and recurs after 17.8. | Telegraph Nova with a bounded floor ring. Give the trailing foam lower contrast. Check that the secondary flourish cannot cause another damage event. |
| D · raised arm, take 4 | A lifted arm precedes a split near 3.2. Contrast cuts occur around 4.77 and 9.2. Lightning fills 10–13 before impact and fragments near 14. | Use a raised fin to mark wind-up. Concentrate a few bright streaks on the impact point. Cap fragments, test interruption before release and confirm cleanup after the last particle. |
| E · star and disc, take 3 | Darkening near 1 isolates a star at 4–8. A disc turns during 10–14. A flash around 15 gives way to a horizon near 18.4. | Focus attention locally with a small jewel and rotating rim. Omit full-screen flashes. Reduced motion should retain the attack radius and a stable phase cue. |
| F · straight wake, second angle | A trail begins near 0.69. A linear front travels during 1.27–2.67. A wake persists at 3.4–5. A second angle appears at 8–12. | Separate Wave's advancing front from its dissipating wake. Compare both from the side and overhead. At low frame rates check the space swept between consecutive samples. |
| G · sword chain | Preparation near 0.51 leads into a lunge and shoulder turn at 1.6–4. A red transition near 5.5 precedes linked effects at 8–12 and landing at 13–15. | Shift weight into Dash, turn through Slash and recover to a stable Guard. During interruption stop the old cue before beginning a replacement. Scrub landing for sliding feet. |

[Encounter](../skills/roblox-combat-hitbox/assets/templates/Encounter.luau) defines these design values in seconds. They can be checked independently of the edited footage.

| Move | Wind-up | Active | Recovery | Visual and gameplay boundary to inspect |
| --- | ---: | ---: | ---: | --- |
| Slash | 0.14 | 0.18 | 0.15 | Open at the leading edge. Reject the same target twice within one ticket. |
| Wave | 0.32 | 0.84 | 0.14 | Keep the visible front aligned with the contact query throughout travel. |
| Dash | 0.07 | 0.24 | 0.19 | Validate the route independently from the afterimage. |
| Guard | 0 | 0.87 | 0.12 | Distinguish the first 0.23 seconds of parry from the remaining block by shape or timing. |
| Nova | 0.95 | 0.26 | 0.75 | Keep the warning visible until activation. Recovery foam has no new contact window. |

Use one server clock and a half-open active interval, including its start and excluding its end. Exercise the instant before opening, exactly at opening, exactly at closing, interruption, re-entry and respawn. Reject stale life and action identifiers. Server-side checks must own timing, reach, obstruction, team eligibility and damage. A replicated phase or an animation marker can drive local presentation. See [client-server validation](https://create.roblox.com/docs/scripting/security/client-server-boundary), [animation events](https://create.roblox.com/docs/animation/events) and [CueGate](../skills/roblox-character-animation/assets/templates/CueGate.luau).

Construct the silhouette with a pose first. Use a [trail](https://create.roblox.com/docs/effects/trails) for recent blade motion, a [beam](https://create.roblox.com/docs/effects/beams) between live endpoints and a finite [particle burst](https://create.roblox.com/docs/effects/particle-emitters) for debris. Request capacity from [BurstBudget](../skills/roblox-vfx/assets/templates/BurstBudget.luau) before allocating. Drop decorative layers before the functional warning. Clear attachments and pending work on replacement, stream-out or disposal. Compare counts before, during and after a burst sequence.

## Evaluating the skills

Use [routing](routing.md) to identify the owner of each change. Keep an independent reviewer responsible for evidence. Hold seed, camera, frame size, initial state, tool versions and device profile fixed between passes. Record a failure and its first repair separately. Use **NOT RUN** when a check requires an unavailable device, permission or engine session.

| Question | Reproducible check | Additional evidence needed |
| --- | --- | --- |
| Can the player read and traverse the scene? | [Case T](../benchmarks/fixtures/valley/brief.txt) tests route changes and bounded search. | Blockout and dressed captures, actual bridge crossing, blocked route and recovery after streaming. |
| Does the model survive a transfer? | [Case V](../benchmarks/fixtures/mirror/brief.txt) exercises mirrored geometry. | Real import, directional lighting, silhouette at distance and articulated pose extremes. |
| Does the bag remain usable? | [Case S](../benchmarks/fixtures/window/brief.txt) exercises layout arithmetic. | Settled screenshots, real input, focus movement and a complete action after rotation. |
| Does an effect outlive its owner? | [Case R](../benchmarks/fixtures/cue-pool/brief.txt) tests replacement and cleanup. | Two views of the same server action, cancellation and before/after instance counts. |
| What survives a reconnect or a missed response? | [Case Q](../benchmarks/fixtures/raid/brief.txt) tests replay and [U](../benchmarks/fixtures/reconnect/brief.txt) tests reconciliation. | An isolated, approved retry trial with recorded authority and unchanged unrelated state. |
| Does the scene meet a frame budget? | [Case W](../benchmarks/fixtures/spikes/brief.txt) exercises measurement logic. | Comparable device traces for quiet, peak and recovered states. Include frame-time tails and memory. |

These checks address different risks. Keep art review, source inspection, deterministic tests, engine observations and isolated model comparisons in separate columns of the [benchmark dashboard](benchmarks.md).
