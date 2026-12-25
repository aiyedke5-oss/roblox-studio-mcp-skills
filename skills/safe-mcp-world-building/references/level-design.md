# Build from a playable route

Follow only the stages relevant to the request. For a small repair, reuse the existing design and measure the affected route.

1. Define the player, movement kit, camera, target device, intended pacing and a measurable success condition.
2. Plan spawn → decision → challenge → payoff → return. Mark world bounds, recovery areas, NPC links, key views and gameplay zones on a plan with dimensions.
3. Greybox using simple solids. Measure the project's largest supported rig, jump envelope, speed, turn radius and camera offset first. Size doors to the wider of the loaded character or NPC envelope plus clearance. Test two-way corridors with two bodies.
4. Traverse both directions. Time paths and compare sight lines, cover, spawn exposure, stairs, corners, fall recovery and dead ends. Walk ramps with the actual controller. Check camera clipping by backing into tight spaces. Fix structure before dressing.
5. Derive a modular kit from repeated spans. Agree on grid unit, normal convention, sockets and wall thickness. Test a corner and doorway first.
6. Build a reviewed library with stable names, pivots, source rights, scale and collision policy. Keep masters separate from placed copies.
7. Assemble by district. Preserve traversal envelopes and test navigation after replacing greyboxes. Compare landmarks from ground level, especially at decision points.
8. Layer materials, props and lighting in order of gameplay importance. Recheck silhouette and readability indoors, outdoors and at low graphics.
9. Measure the busiest view, travel through a streaming boundary and repeated traversal. Change one evidenced cost at a time.
10. Repeat the original route with final assets, including respawn, map edges, NPC reachability and shortcuts. Report timing deltas and unresolved risks.

| Genre | Planning decision | Reject or revise when |
| --- | --- | --- |
| Open-world RPG | Connect biome hubs with a main trail, reward detours and distant landmarks | A quest requires an unloaded client object or travel lacks decisions |
| PvP arena | Balance access time to objectives, cover and exits. Mirror only where fairness requires it | One spawn can lock the other or a pickup has no counter-route |
| FPS | Draw first-contact sight lines at eye height and test flanks, head cover and vertical angles | Spawn peeks dominate or one choke sees every exit |
| Obby | Derive jump gaps from measured takeoff speed, avatar range and landing margin | A checkpoint respawns into danger or the camera hides the next landing |
| Simulator lobby | Separate onboarding, upgrades and return traffic around a visible anchor | Crowds hide the first action or prompts overlap |
| City | Set street hierarchy, block cadence, sidewalk routes, corners and vehicle turning space | Traffic traps pedestrians or repeated facades erase orientation |
| Racing | Plot racing line, braking distances, apex visibility, runoff and checkpoint order | A shortcut skips progression or recovery places cars against traffic |
| Island / natural | Follow contours, beaches, passes, ridges and water exits | A low shore strands swimmers or steep detail obstructs a trail |
| Dungeon | Pace rooms around encounter, rest, branch and return. Gate shortcuts intentionally | A lock precedes its key, combat spills into respawn or enemies cannot return |
