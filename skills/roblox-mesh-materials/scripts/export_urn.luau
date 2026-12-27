--!strict
-- Luau CLI. Redirect stdout to an empty .obj file. Geometry and normals use Y-up.
local Lathe = require("../assets/templates/Lathe")
local plan = Lathe.build({
    { y = -2, radius = 0.7 },
    { y = -1, radius = 1.4 },
    { y = 1.5, radius = 0.6 },
    { y = 2, radius = 0.9 },
}, 16)
print("o FiredUrn")
for _, p in plan.positions do
    -- This example uses 0.28 meters per stud in the external scene.
    print(string.format("v %.8f %.8f %.8f", p.x * 0.28, p.y * 0.28, p.z * 0.28))
end
for _, uv in plan.uvs do
    print(string.format("vt %.8f %.8f", uv.u, 1 - uv.v))
end
for _, n in plan.normals do
    print(string.format("vn %.8f %.8f %.8f", n.x, n.y, n.z))
end
local function token(c: Lathe.Corner): string
    return string.format("%d/%d/%d", c.p, c.uv, c.n)
end
for _, f in plan.triangles do
    print("f " .. token(f[1]) .. " " .. token(f[2]) .. " " .. token(f[3]))
end
