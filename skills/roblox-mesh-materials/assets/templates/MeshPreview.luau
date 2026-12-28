--!strict
-- Studio ModuleScript next to Lathe. Returns a detached, non-interactive local preview.
local assets = game:GetService("AssetService")
local Lathe = require(script.Parent.Lathe)

export type Options = {
    name: string?,
    maxTriangles: number?,
    collision: Enum.CollisionFidelity?,
    isCurrent: (() -> boolean)?,
}
export type Preview = { mesh: EditableMesh, part: MeshPart, center: Vector3, destroy: () -> () }

local function finite(x: number): boolean
    return math.abs(x) < math.huge
end

local function dense<T>(values: { T }, limit: number)
    assert(#values > 0 and #values <= limit, "empty or oversized mesh array")
    local count = 0
    for k in values do
        assert(k >= 1 and k <= #values and k % 1 == 0, "invalid array key")
        count += 1
    end
    assert(count == #values, "sparse mesh array")
end

-- Fail before reserving editable memory. UV overlap and open boundaries can be deliberate.
local function inspect(plan: Lathe.Plan, maxTriangles: number?)
    local budget = maxTriangles or 20000
    assert(budget > 0 and budget % 1 == 0, "invalid budget")
    dense(plan.triangles, math.min(20000, budget))
    dense(plan.positions, 60000)
    dense(plan.uvs, 60000)
    dense(plan.normals, 60000)
    local vertices: { Vector3 } = {}
    local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
    for i, p in plan.positions do
        local v = Vector3.new(p.x, p.y, p.z)
        assert(finite(v.X) and finite(v.Y) and finite(v.Z), "nonfinite vertex")
        lo, hi = lo:Min(v), hi:Max(v)
        vertices[i] = v
    end
    for _, n in plan.normals do
        local length = Vector3.new(n.x, n.y, n.z).Magnitude
        assert(length > 0 and finite(length), "invalid normal")
    end
    for _, uv in plan.uvs do
        assert(finite(uv.u) and finite(uv.v), "nonfinite UV")
    end
    local collapsed = 0
    for _, tri in plan.triangles do
        dense(tri, 3)
        assert(#tri == 3, "expected triangle")
        for _, corner in tri do
            assert(
                vertices[corner.p] and plan.normals[corner.n] and plan.uvs[corner.uv],
                "invalid corner index"
            )
        end
        local a, b, c = vertices[tri[1].p], vertices[tri[2].p], vertices[tri[3].p]
        local area = (b - a):Cross(c - a).Magnitude
        assert(area > 0 and finite(area), "degenerate triangle")
        local x, y, z = plan.uvs[tri[1].uv], plan.uvs[tri[2].uv], plan.uvs[tri[3].uv]
        if (y.u - x.u) * (z.v - x.v) == (z.u - x.u) * (y.v - x.v) then
            collapsed += 1
        end
    end
    return {
        vertices = #vertices,
        triangles = #plan.triangles,
        uvs = #plan.uvs,
        normals = #plan.normals,
        minimum = lo,
        maximum = hi,
        collapsedUVs = collapsed,
    }
end

local function populate(mesh: EditableMesh, plan: Lathe.Plan)
    local vertexIds: { number } = {}
    local uvIds: { number } = {}
    local normalIds: { number } = {}
    for i, p in plan.positions do
        vertexIds[i] = mesh:AddVertex(Vector3.new(p.x, p.y, p.z))
    end
    for i, t in plan.uvs do
        uvIds[i] = mesh:AddUV(Vector2.new(t.u, t.v))
    end
    for i, n in plan.normals do
        normalIds[i] = mesh:AddNormal(Vector3.new(n.x, n.y, n.z))
    end
    for _, tri in plan.triangles do
        local a, b, c = tri[1], tri[2], tri[3]
        local face = mesh:AddTriangle(vertexIds[a.p], vertexIds[b.p], vertexIds[c.p])
        mesh:SetFaceUVs(face, { uvIds[a.uv], uvIds[b.uv], uvIds[c.uv] })
        mesh:SetFaceNormals(face, { normalIds[a.n], normalIds[b.n], normalIds[c.n] })
    end
    mesh:RemoveUnused()
    -- A MeshPart retains the source origin. Recenter the AABB before baking its hull.
    local center = mesh:GetCenter()
    for _, vertex in vertexIds do
        mesh:SetPosition(vertex, mesh:GetPosition(vertex) - center)
    end
    return center
end

local function bake(plan: Lathe.Plan, options: Options): Preview
    local check = options.isCurrent
    assert(not check or check(), "obsolete preview")
    inspect(plan, options.maxTriangles)
    local center = Vector3.zero
    local mesh = assert(assets:CreateEditableMesh(), "insufficient editable mesh budget")
    local part: MeshPart? = nil
    local disposed = false
    local function destroy()
        if disposed then
            return
        end
        disposed = true
        local owned = part
        if owned then
            owned:Destroy()
        end
        mesh:Destroy()
    end
    local ok, result = pcall(function(): MeshPart
        center = populate(mesh, plan)
        -- Bake once after the full edit. This can yield. The caller controls parenting.
        local built = assets:CreateMeshPartAsync(Content.fromObject(mesh), {
            CollisionFidelity = options.collision or Enum.CollisionFidelity.Hull,
        })
        part = built
        assert(not check or check(), "obsolete preview")
        built.Name = options.name or "LathePreview"
        built.Anchored = true
        built.CanCollide = false
        built.CanTouch = false
        built.CanQuery = false
        return built
    end)
    if not ok then
        destroy()
        error(tostring(result), 2)
    end
    return { part = result, mesh = mesh, center = center, destroy = destroy }
end

local function fromPlan(plan: Lathe.Plan): Preview
    return bake(plan, {})
end

local function create(profile: { Lathe.Ring }, segments: number): Preview
    return fromPlan(Lathe.build(profile, segments))
end
return { create = create, fromPlan = fromPlan, inspect = inspect, bake = bake }
