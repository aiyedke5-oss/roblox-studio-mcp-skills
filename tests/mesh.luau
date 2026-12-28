--!strict
local Lathe = require("../skills/roblox-mesh-materials/assets/templates/Lathe")

local function cross(a: Lathe.Point, b: Lathe.Point, c: Lathe.Point): Lathe.Point
    local x, y, z = b.x - a.x, b.y - a.y, b.z - a.z
    local u, v, w = c.x - a.x, c.y - a.y, c.z - a.z
    return { x = y * w - z * v, y = z * u - x * w, z = x * v - y * u }
end

local function dot(a: Lathe.Point, b: Lathe.Point): number
    return a.x * b.x + a.y * b.y + a.z * b.z
end

local profile = {
    { y = -2, radius = 0.7 },
    { y = -1, radius = 1.4 },
    { y = 1.5, radius = 0.6 },
    { y = 2, radius = 0.9 },
}

local function inspect(rows: { Lathe.Ring }, segments: number)
    local plan = Lathe.build(rows, segments)
    assert(#plan.positions == #rows * segments + 2)
    assert(#plan.triangles == 2 * #rows * segments)
    local edges: { [number]: { [number]: boolean } } = {}
    for i = 1, #plan.positions do
        edges[i] = {}
    end
    local volume = 0
    for _, face in plan.triangles do
        local a, b, c = face[1], face[2], face[3]
        local first = plan.positions[a.p]
        local normal = cross(first, plan.positions[b.p], plan.positions[c.p])
        volume += dot(first, normal) / 6
        local u, v, w = plan.uvs[a.uv], plan.uvs[b.uv], plan.uvs[c.uv]
        assert((v.u - u.u) * (w.v - u.v) > (w.u - u.u) * (v.v - u.v), "collapsed or flipped UV")
        for i, corner in face do
            local n = plan.normals[corner.n]
            assert(math.abs(dot(n, n) - 1) < 1e-8 and dot(normal, n) > 0)
            local uv = plan.uvs[corner.uv]
            assert(uv.u >= 0 and uv.u <= 1 and uv.v >= 0 and uv.v <= 1)
            local start, finish = corner.p, face[i % 3 + 1].p
            assert(start ~= finish and not edges[start][finish], "duplicate directed edge")
            edges[start][finish] = true
        end
    end
    for i, outgoing in edges do
        assert(next(outgoing), "unreferenced position")
        for j in outgoing do
            assert(edges[j][i], "open boundary")
        end
    end
    -- Independent signed volume check against a stack of regular-polygon frusta.
    local expected = 0
    for i = 2, #rows do
        local a, b = rows[i - 1], rows[i]
        expected += (b.y - a.y) * (a.radius ^ 2 + a.radius * b.radius + b.radius ^ 2)
    end
    expected *= segments * math.sin(2 * math.pi / segments) / 6
    assert(math.abs(expected - volume) < 1e-8 * expected, "inverted or missing geometry")

    local first = plan.triangles[1][1]
    local last = plan.triangles[2 * segments][3]
    assert(first.p == last.p and first.n == last.n and first.uv ~= last.uv, "broken seam")
    local rim = plan.triangles[2 * segments * (#rows - 1) + 1][2]
    assert(rim.p == first.p and rim.n ~= first.n and rim.uv ~= first.uv, "smoothed cap")
end

for _, segments in { 3, 7, 16, 24, 256 } do
    inspect(profile, segments)
end
local cylinder = { { y = 0, radius = 1 }, { y = 1, radius = 1 } }
inspect(cylinder, 8)
for _, invalid in { 0, 2, 3.5, 257, math.huge, 0 / 0 } do
    assert(not pcall(Lathe.build, profile, invalid))
end
for _, invalid in { -1, 0, 0.001, math.huge, 0 / 0 } do
    assert(not pcall(Lathe.build, { profile[1], { y = 1, radius = invalid } }, 8))
end
assert(not pcall(Lathe.build, {}, 8))
assert(not pcall(Lathe.build, { profile[2], profile[1] }, 8))
assert(not pcall(Lathe.build, { profile[2], profile[2] }, 8))
local tall: { Lathe.Ring } = {}
for i = 1, 100 do
    table.insert(tall, { y = i, radius = 1 })
end
assert(#Lathe.build(tall, 100).triangles == 20000)
assert(not pcall(Lathe.build, tall, 101))
print("Lathe: welded edges, signed volume, normals, UV seams, caps and invalid budgets passed")

local n = Lathe.segmentsFor(64, 0.5)
assert(64 * (1 - math.cos(math.pi / n)) <= 0.5 and 64 * (1 - math.cos(math.pi / (n - 1))) > 0.5)
assert(not pcall(Lathe.segmentsFor, 1, 0))
assert(not pcall(Lathe.segmentsFor, 1000000, 0.00001))
local spun = Lathe.buildWithOptions(
    profile,
    16,
    { seamAngle = math.pi / 2, smoothAngle = math.pi, maxTriangles = 128 }
)
assert(#spun.normals == 4 * 16 + 2 and #spun.triangles == 128)
assert(math.abs(spun.positions[1].x) < 1e-10 and math.abs(spun.positions[1].z - 0.7) < 1e-10)
local hard = Lathe.buildWithOptions(profile, 16, { smoothAngle = 0.01 })
assert(hard.triangles[1][2].n ~= hard.triangles[33][1].n)
assert(spun.triangles[1][2].n == spun.triangles[33][1].n)
assert(spun.triangles[1][1].n ~= spun.triangles[97][2].n)
for _, tri in spun.triangles do
    local normal = cross(spun.positions[tri[1].p], spun.positions[tri[2].p], spun.positions[tri[3].p])
    for _, corner in tri do
        local shade = spun.normals[corner.n]
        assert(dot(normal, shade) > 0 and math.abs(dot(shade, shade) - 1) < 1e-8)
    end
end
assert(not pcall(Lathe.buildWithOptions, profile, 16, { maxTriangles = 127 } :: Lathe.Options))
assert(not pcall(Lathe.buildWithOptions, profile, 16, { seamAngle = math.huge } :: Lathe.Options))
print("Lathe options PASS chord error, smoothing, seam rotation and local budget")
