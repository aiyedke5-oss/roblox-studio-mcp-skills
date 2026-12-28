# Tidebound

A two-bridge adventure for Roblox Studio. Wake both beacons, read the armored ray's attack and earn a blade made from two pearls. The [current studio study](../../docs/atelier.md) uses the player's Roblox avatar, a Blender sabre, a textured coast and sprite effects. The fight and build comparisons further down document the earlier v0.4.0 release. The [design study](../../docs/reference-study.md) traces the visual decisions.

![Tidebound island and sun court](../../docs/images/tidebound/oasis.jpg)

![Riptide equipped on a Roblox avatar](../../docs/images/tidebound/riptide.jpg)

## Play locally

Open the verified **Tidebound.rbxlx** release file in Studio. To build your own, run this once in the root of the full source checkout or extracted source ZIP with Python 3.12+. Use a new filename each time. Windows users can substitute `py -3` for `python3`.

```sh
python3 demo/tidebound/build.py Tidebound.rbxlx
```

1. Inspect the scripts in ServerScriptService → Tide, ReplicatedStorage → Tide and StarterGui → Tidebound. An empty Edit viewport is expected. The builder writes a new local place and embeds the scripts and artwork. It needs no plugin or upload.
2. Choose **Play** with a character. Allow the avatar and HUD to load. Check that your Roblox avatar holds Riptide and the objective says to light Dawn. Use the normal Roblox movement controls. Walk near each glowing crystal across the west and east bridges in either order.
3. The two lights give a total of 50 gold and 30 XP. Open Pack, collect the 15-gold gift, select Sunspine, buy it for 45 and press Equip. Close Pack and head into the central court. Read the boss bar. Cast a wave at range and use the blade up close.
4. A red ring warns of Nova. Guard near impact for a parry or dash out of the circle. Defeat the Regent to earn 55 gold, one pearl and 70 XP. A contributing player has to remain active inside the arena at victory. Leave the arena while shopping. Opening the menu does not pause combat.
5. Win again after the ten-second return. Select Starfall, craft with both pearls, equip and temper for 30 gold. With the route above expect **100 gold, 0 pearls, 2 wins, level 2, 70/100 XP and 36 damage**. Temper affects all blades. A knockout keeps this session's inventory. Stop and Play starts a new game.

| Action | Keyboard | Gamepad binding | On screen |
| --- | --- | --- | --- |
| Pack | B | Y, B to close | Bag, then close |
| Slash | F | R2 | Slash |
| Guard | Q | L2 | Guard |
| Dash in facing direction | E | R1 | Dash |
| Wave | R | X | Wave |

Gamepad bindings are present. The recorded runs used Studio keyboard and mouse events and scripted walking. Test on your own hardware before release.

## Read the fight

| Nova windup | Guard and impact |
| --- | --- |
| ![Regent winds up, two rings converge](../../docs/images/tidebound/warning.jpg) | ![Guard at close range](../../docs/images/tidebound/guard.jpg) |
| **Blade contact** | **Victory pulse** |
| ![Sword trail and low enemy health](../../docs/images/tidebound/slash.jpg) | ![Expanding cyan and gold burst at zero enemy HP](../../docs/images/tidebound/victory.jpg) |

Frames from one Studio recording at 3.25, 4.24, 7.75 and 8.75 seconds. They show the second fight. A later text change updates the objective after crafting and the singular win label. The combat camera keeps the heading from arena entry and lifts to show both actors. Leaving or dying returns control to the normal camera. VR skips this camera override.

![Two wins and a tempered Starfall in the native inventory](../../docs/images/tidebound/pack.jpg)

| Landscape | Portrait |
| --- | --- |
| ![Pack in the Galaxy A06 simulator in landscape](../../docs/images/tidebound/landscape.jpg) | <img src="../../docs/images/tidebound/portrait.jpg" alt="Portrait inventory with stacked actions" width="200"> |

## Rebuild the coast

Use a separate local copy. In Edit set the boolean attribute `Blockout` on ServerScriptService → Tide → ExpeditionServer to true and press Play. Compare the shore approach, two crossings, arena and summit. Stop, set it to false and retry. Both views use the camera at (36, 68, 105) looking at (0, 3, −8), with the HUD hidden. The second adds materials, terraces, canopies, lanterns, shrine roofs, boats and water detail.

| Blockout | Lit coast |
| --- | --- |
| ![Early blockout of the crossings](../../docs/images/tidebound/blockout.jpg) | ![Finished coast seen from offshore](../../docs/images/tidebound/coast.jpg) |

## Change a system

| Start here | Ownership and reusable parts |
| --- | --- |
| [build.py](build.py) | SERVER and SHARED specify the template sources. The builder embeds text, the RemoteEvent and the [original icon atlas](Icons.png). Inspect the decoded bands with the [release verifier](../../scripts/release.py). |
| [World](World.luau) | Builds seed 712 using [Coast](../../skills/safe-mcp-world-building/assets/templates/Coast.luau). Keep collision and decorative roles separate. Re-run [the route probes](../../tests/qa_coast.luau) after changing bridge or stair placement. |
| [Game server](Game.server.luau) | Owns player lifetimes, avatar and sword, movement allowance, validated intents, [rate limits](../../skills/luau-server-authority/assets/templates/RateLimiter.luau), [Leash](../../skills/roblox-npc-pathfinding/assets/templates/Leash.luau), [Encounter](../../skills/roblox-combat-hitbox/assets/templates/Encounter.luau), [Pulse](../../skills/roblox-combat-hitbox/assets/templates/Pulse.luau) and grants. One anchored proxy carries public boss state. |
| [Expedition](../../skills/roblox-datastore-profiles/assets/templates/Expedition.luau) | Shared catalog and transaction logic. Only the server holds the active [Profile](../../skills/roblox-datastore-profiles/assets/templates/Profile.luau). A memory adapter per player keeps the example self-contained. |
| [Controls](Controls.client.luau) and [Interface](Interface.luau) | Map InputActions and GuiButtons to the same intents. Surface and Motion style native controls. Three blade cards stay mounted. The bundled [WindowGrid](../../skills/roblox-ui-auto-layout/assets/templates/WindowGrid.luau) is an optional starting point for a larger scrolling catalog. Modify the factories and rebuild to keep edits between sessions. |
| [Presentation](Presentation.luau) and [Warden](Warden.luau) | Drive the Blender clips, sprites, mesh bindings and fallback boss. See [the production run](../../docs/atelier.md) for each source and the checks. FrameStats retains 600 intervals. |
| [Play checks](../../docs/qa.md) | Probe both client and server. The separate instrumented fixture observes two clients, stale requests, reward isolation and respawn. Test observers stay outside the regular place. |

### Boundaries

This place owns character loading, lighting, game HUD and its generated map. Use individual modules when integrating with another game. The single arena is a clear disk with no general path planner. The game assumes local simulation and a short session. The memory-backed daily grant uses a server-derived UTC day and resets on reconnect. Do not use it for a persistent economy. A live deployment needs session renewal and reconciliation, durable purchase receipts, capacity tests, device checks and review of network ownership.

If image allocation fails, text replaces the atlas. If mesh generation is unavailable, gate ornaments are skipped. Check the Atlas and Horns attributes on PlayerGui → Tidebound and the [limitations and evidence](../../docs/v0.4.0.md).
