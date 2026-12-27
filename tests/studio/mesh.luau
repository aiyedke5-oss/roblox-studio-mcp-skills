--!strict
-- Edit in an unpublished test file. Place Lathe and MeshPreview in ServerStorage.TestKit.
assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
local Preview = require(game.ServerStorage.TestKit.MeshPreview)
local profile = {
    { y = -2, radius = 0.7 },
    { y = -1, radius = 1.4 },
    { y = 1.5, radius = 0.6 },
    { y = 2, radius = 0.9 },
}
assert(not pcall(Preview.create, profile, 2))
local preview = Preview.create(profile, 16)
local function inspect()
    local part, mesh = preview.part, preview.mesh
    assert(part.Parent == nil and part.Anchored)
    assert(part.CollisionFidelity == Enum.CollisionFidelity.Hull)
    assert(not part.CanCollide and not part.CanTouch and not part.CanQuery)
    assert(#mesh:GetVertices() == 66 and #mesh:GetFaces() == 128)
    local seam = false
    for _, vertex in mesh:GetVertices() do
        local left, right = false, false
        for _, id in mesh:GetVertexUVs(vertex) do
            local u = mesh:GetUV(id).X
            left = left or math.abs(u - 0.02) < 0.001
            right = right or math.abs(u - 0.98) < 0.001
        end
        seam = seam or (left and right)
    end
    assert(seam, "lost UV seam")
    for _, face in mesh:GetFaces() do
        local verts = mesh:GetFaceVertices(face)
        local a = mesh:GetPosition(verts[1])
        local b = mesh:GetPosition(verts[2])
        local c = mesh:GetPosition(verts[3])
        local cross = (b - a):Cross(c - a)
        local normals = mesh:GetFaceNormals(face)
        assert(#normals == 3 and #mesh:GetFaceUVs(face) == 3)
        for _, id in normals do
            assert(cross:Dot(mesh:GetNormal(id)) > 0, "normal disagrees with winding")
        end
    end
    part.Position = Vector3.new(0, 12, 0)
    part.Parent = workspace
    assert(part:IsDescendantOf(workspace))
end
local ok, reason = pcall(inspect)
preview.destroy()
preview.destroy()
assert(preview.part.Parent == nil)
assert(ok, tostring(reason))
local raised = Preview.create({ { y = 10, radius = 2 }, { y = 13, radius = 1 } }, 7)
local centered = raised.mesh:GetCenter().Magnitude < 0.001
raised.destroy()
assert(centered, "off-center profile or odd segment count")
return "MESH02 origin and MESH01 PASS: 66 vertices, 128 faces, split UV, normals, Hull preview, teardown"
