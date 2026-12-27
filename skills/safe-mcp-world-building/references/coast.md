# Build a coastal crossing

[Coast](../assets/templates/Coast.luau) makes anchored parts under caller-supplied parents. It suits a local blockout or a runtime map assembled from a fixed seed. For an editable repeating feature, compare a [procedural model](https://create.roblox.com/docs/parts/procedural-models) with a generator driven by size and attributes. For terrain changes follow [terrain recovery](terrain.md) first.

## Stage a test kit

In an isolated, authorized test place, put Coast in a reviewed ModuleScript and run this from a sibling ModuleScript. Pass an origin on the intended floor and a fixed integer seed. The function returns a **detached** model with a 12-segment bridge, a gate, one tree and a strip of land at each end. The assertions count 124 generated parts. If a check fails, discard only this private draft.

```luau
local Coast = require(script.Parent.Coast)
return function(origin: CFrame, seed: number)
    local model = Instance.new("Model")
    model.Name = "Inlet"
    local v, f = Vector3.new, CFrame.new
    local ok, issue = pcall(function()
        local kit = Coast.new(model, origin, seed, 124)
        for _, z in { -20, 20 } do
            kit.block(model, "Land", f(0, -1, z), v(32, 2, 16), "499677", true)
        end
        kit.bridge(model, v(0, -0.26, 12), v(0, -0.26, -12), 7, 1.5, 12)
        kit.arch(model, f(0, 0, -17), 5, 8, 2, "315474", "EDB96C")
        kit.tree(model, v(9, 0, 19), 0.85, { "228778", "50BD7F", "A3DF68" })
        assert(kit.count() == 124 and model.Parent == nil)
    end)
    if not ok then
        model:Destroy()
        error(issue)
    end
    return model
end
```

Supply only parents within the detached draft. The constructor checks that the root is unparented at creation. It cannot enforce ownership of later parent arguments. Keep all coordinates local to the same origin. The model's pivot need not coincide with that origin. The seed drives tree variation. Record the seed, generator revision and call order to reproduce it.

| Operation | Cost and limits |
| --- | --- |
| `block(parent, name, frame, size, hex, solid, material, shape)` | One part. Size components must be positive and the vector magnitude below 2,048. Defaults to smooth plastic. Set `solid=true` for collision and queries. Touch is disabled. |
| `span(parent, a, b, width, height, hex, solid)` | One oriented block between distinct points. End overlap of 0.02 stud per side reduces seams. |
| `bridge(parent, a, b, width, rise, steps)` | Five spans per step and 30 post, lamp and cap parts. Use 4–56 integral steps, width at least 5 and a nonvertical span over 5 studs. Each segment must have vertical displacement below 65% of its length. |
| `arch(parent, frame, radius, height, depth, stone, trim)` | 19 solid parts. Minimum radius 3, minimum height 4, positive depth. Pier trim narrows the opening. |
| `tree(parent, foot, scale, palette)` | 13 parts. The trunk is solid. Scale ranges from 0.3 to 3. Supply three six-digit hex colors. |

Use dot calls. `kit.count()` counts requested parts during construction. Choose a positive integer budget up to 16,000. The generator yields every 180 parts. A failed budget check may leave a partial detached draft. Keep it private. Recheck the actual place, target parent, duplicate names, adjacent geometry and operation ID after every yield and immediately before a separately authorized attach. A part count alone cannot predict device performance.

## Check the result

Before attaching, inspect the draft for unexpected descendants and invalid geometry. After attaching, use the [world audit](world-audit.md) with a route from the first landing to the second. For this example transform `(0, 0, 20)`, `(0, 0, 12)`, `(0, 1.5, 0)`, `(0, 0, -12)` and `(0, 0, -20)` by the same origin. Add intermediate points along the deck for greater accuracy. Require the draft as support so an underlying baseplate cannot hide gaps. Expect 124 parts, 92 solid parts and no unanchored parts. Repeated primitive names are intentional. Check steps, handrails, passage width, gate headroom, camera clearance, streaming and actual avatar travel in both directions.

A mock can verify the call sequence, counts and budget failure. It cannot verify lighting, walkability, final bounds or appearance. For an authorized rollback compare the current subtree with the attached draft and stop on foreign changes.
