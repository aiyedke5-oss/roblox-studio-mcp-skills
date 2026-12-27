# Check a built layout in Studio

[WorldAudit](../scripts/WorldAudit.luau) inspects an existing, stationary subtree in Workspace. It creates no instances, requires no project modules and leaves the collision matrix untouched. Start in Edit or on the Studio Server after construction settles. Record exact root, version, collision group and intended player dimensions. Use a scoped root even when a route crosses multiple modules. The probes see **all** collidable neighbors in the selected collision group. This catches geometry outside the selected tree.

## Run one bounded sample

Read the complete script. Bind it as `local audit = (function()` followed by the source and a newline then `end)()` in the same read-only call. Replace the sample references after confirming unique children and change the coordinates into world space using your layout pivot. Points specify the intended floor surface in studs.

```luau
local root = workspace.Harbor
local v = Vector3.new
local result = audit(root, {
    id = "harbor-01", limit = 5000, group = "Default",
    budgets = { parts = 2400, unanchored = 0, duplicates = 0 },
    roles = {
        { part = root.Deck, collide = true, query = true, anchored = true },
        { part = root.Sign, collide = false, query = false, touch = false },
    },
    ground = { { id = "deck", point = v(0, 3, 20), support = root.Deck } },
    clearance = { { id = "door", frame = CFrame.new(0, 6, 5), size = v(3, 5, 2) } },
    routes = { { id = "walk", points = { v(0, 3, 20), v(0, 3, 5), v(9, 3, 5) }, support = root } },
    width = 2, height = 5.5, step = 1, spacing = 1.5, tolerance = 0.75, slope = 35,
})
return game:GetService("HttpService"):JSONEncode(result)
```

Use dense arrays and unique anonymous probe IDs. Omit unused options including empty budget maps. These example thresholds describe a fixture. Derive the actual thresholds from the design. With the optional `mcp-playtest-debugger` skill, feed the resulting JSON to `qa.py report`. The script also works independently. Compare each `scan.metrics` count with the corresponding budget ceiling. A complete scan with all values at or below the limits meets that budget. Read `scan.issues` and `assertions` separately. A missing actual result is **NOT RUN**. A nonempty failure reason identifies the first observed mismatch. A successful route reports `clear`. Inspect any raw names before sharing them.

## Interpret the evidence

- The census counts parts, solids, queryable parts, query-only parts, touch, invisible solids, unanchored parts, spawns and repeated geometry. A trigger can legitimately support queries without colliding. Check declared roles explicitly. Budget ceilings can compare any metric, including `queryOnly`, `invisibleSolid`, `touch` and `namesakes`.
- `COINCIDENT` compares class, primitive shape, dimensions and transform rounded to 0.001 stud and 0.0001 matrix coefficients. Mesh geometry may differ. `NAMESAKE` identifies sibling folders or models with the same name. Inspect both owners and consumers. Neither finding authorizes deletion. Ordinals identify objects within one scan only.
- A downward [ray](https://create.roblox.com/docs/workspace/raycasting) tests solid support, ignoring water. Use `support` to require the hit to come from that instance or its descendants. This detects a missing deck even when a baseplate lies close beneath it. The normal must stay inside the slope limit in degrees. Place samples under the contact points of structures and at seams, ramps, spawn and landing points. One center ray cannot establish footing across the full width.
- Each route segment samples both endpoints and intermediate points at most `spacing` apart. Excessive rise or drop fails the route. An upright body box spans from `step` above each hit through `height`. [Blockcast](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#Blockcast) sweeps that box between consecutive samples. It misses initial intersections, so [box queries](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#GetPartBoundsInBox) also test each position. A collidable block in the volume fails the check. A bounding box for a complex shape requires inspection and leaves that probe unresolved. The same rule applies to explicit oriented clearance volumes. Keep their lower face above the floor.
- [OverlapParams](https://create.roblox.com/docs/reference/engine/datatypes/OverlapParams) and [RaycastParams](https://create.roblox.com/docs/reference/engine/datatypes/RaycastParams) prefer collision flags in these tests. Validate interaction rays with the game's own query settings separately. Body probes can miss low obstacles, small holes, initially embedded terrain and streamed client differences. Repeat the actual trip in Play using the intended avatar and camera, then reverse it with gates closed and opened.

The default scan cap is 5,000 nodes and the maximum is 16,000. Probe at most 128 roles, 128 unique tests and 512 total route samples per call. Each overlap query returns at most eight candidates. Findings stop at 48. `partial` indicates reduced coverage. Exceptions during a probe report an unreadable probe. Split the route or root and repeat. Enumerating one very wide parent can still be expensive. Preserve the before and after evidence together with the input plan.
