--!strict
-- Studio ModuleScript next to Lathe. Returns a detached, non-interactive local preview.
local assets = game:GetService("AssetService")
local Lathe = require(script.Parent.Lathe)

export type Preview = { mesh: EditableMesh, part: MeshPart, destroy: () -> () }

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
end

local function fromPlan(plan: Lathe.Plan): Preview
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
        populate(mesh, plan)
        -- Bake once after the full edit. This can yield. The caller controls parenting.
        local built = assets:CreateMeshPartAsync(Content.fromObject(mesh), {
            CollisionFidelity = Enum.CollisionFidelity.Hull,
        })
        part = built
        built.Name = "LathePreview"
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
    return { part = result, mesh = mesh, destroy = destroy }
end

local function create(profile: { Lathe.Ring }, segments: number): Preview
    return fromPlan(Lathe.build(profile, segments))
end
return { create = create, fromPlan = fromPlan }
