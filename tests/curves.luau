--!strict
local Sweep = require("../skills/roblox-mesh-materials/assets/templates/Sweep")
local V = vector.create
local function at(x: number, y: number, z: number, radius: number): Sweep.Section
    return { point = V(x, y, z), radius = radius }
end

local function vec(p: { x: number, y: number, z: number }): vector
    return V(p.x, p.y, p.z)
end

local function inspect(path: { Sweep.Section }, sides: number): number
    local plan = Sweep.build(path, sides)
    local rows = #path
    assert(#plan.positions == rows * sides + 2)
    assert(#plan.normals == #plan.triangles and #plan.triangles == 2 * rows * sides)
    assert(#plan.uvs == (rows + 2) * (sides + 1))
    local distance = { 0 }
    local axis: { vector } = {}
    for i = 2, rows do
        local delta = path[i].point - path[i - 1].point
        distance[i] = distance[i - 1] + vector.magnitude(delta)
        axis[i - 1] = vector.normalize(delta)
    end
    for i, section in path do
        local t = if i == 1
            then axis[1]
            elseif i == rows then axis[i - 1]
            else vector.normalize(axis[i] + axis[i - 1])
        for j = 1, sides do
            local spoke = vec(plan.positions[(i - 1) * sides + j]) - section.point
            assert(math.abs(vector.magnitude(spoke) - section.radius) < 1e-5, "incorrect radius")
            assert(math.abs(vector.dot(spoke, t)) < 1e-5, "tilted ring")
        end
        for j = 1, sides + 1 do
            local uv = plan.uvs[(i - 1) * (sides + 1) + j]
            assert(math.abs((uv.u - 0.02) / 0.96 - (j - 1) / sides) < 1e-7)
            assert(math.abs((uv.v - 0.02) / 0.64 - distance[i] / distance[rows]) < 1e-7)
        end
    end
    local edges: { [number]: { [number]: boolean } } = {}
    local used: { [number]: boolean } = {}
    for id = 1, #plan.positions do
        edges[id] = {}
    end
    local volume = 0
    local flank = (rows - 1) * sides * 2
    for id, face in plan.triangles do
        local a, b, c = face[1], face[2], face[3]
        local p = vec(plan.positions[a.p])
        local area = vector.cross(vec(plan.positions[b.p]) - p, vec(plan.positions[c.p]) - p)
        volume += vector.dot(p - path[1].point, area) / 6
        local n = vec(plan.normals[id])
        assert(vector.magnitude(area) > 1e-9 and vector.magnitude(vector.normalize(area) - n) < 1e-5)
        local u, v, w = plan.uvs[a.uv], plan.uvs[b.uv], plan.uvs[c.uv]
        assert((v.u - u.u) * (w.v - u.v) > (v.v - u.v) * (w.u - u.u), "collapsed or mirrored UV")
        for j, corner in face do
            assert(corner.n == id, "flat normal must be unique to the triangle")
            local from, to = corner.p, face[j % 3 + 1].p
            assert(from ~= to and not edges[from][to], "duplicate edge direction")
            edges[from][to] = true
            used[corner.uv] = true
            local uv = plan.uvs[corner.uv]
            assert(uv.u > 0 and uv.u < 1 and uv.v > 0 and uv.v < 1)
            if id <= flank then
                local row = math.floor((corner.uv - 1) / (sides + 1))
                local column = (corner.uv - 1) % (sides + 1)
                assert(from == row * sides + column % sides + 1, "seam must split UVs and weld positions")
                assert(uv.v < 0.67)
            else
                local start = id <= flank + sides
                assert(uv.v > 0.68 and (uv.u < 0.5) == start, "cap island overlaps")
                assert(vector.dot(n, if start then -axis[1] else axis[rows - 1]) > 0.9999, "inverted cap")
            end
        end
    end
    for id = 1, #plan.uvs do
        assert(used[id], "unused UV")
    end
    for id, outgoing in edges do
        assert(next(outgoing), "unused position")
        for target in outgoing do
            assert(edges[target][id], "open edge")
        end
    end
    assert(volume > 0, "inside out")
    return volume
end

local horn = {
    at(0, 0, 0, 0.82),
    at(0.4, 1.55, 0, 0.65),
    at(1.45, 2.63, 0, 0.46),
    at(1.9, 3.7, 0.18, 0.28),
    at(1.76, 4.92, 0.36, 0.045),
}
for _, sides in { 3, 7, 10, 32, 64 } do
    inspect(horn, sides)
    -- Analytic regular-polygon frustum. Midpoint lies on the same taper.
    for _, endPoint in { V(0, 5, 0), V(0, -5, 0), V(4, 0, 3), V(-3, 4, 0) } do
        local path = {
            at(0, 0, 0, 1),
            { point = endPoint * 0.5, radius = 0.625 },
            { point = endPoint, radius = 0.25 },
        }
        local volume = inspect(path, sides)
        local expected = 5 * sides * math.sin(2 * math.pi / sides) * (1 + 0.25 + 0.25 ^ 2) / 6
        assert(math.abs(volume / expected - 1) < 1e-5, "wrong frustum volume")
    end
end
local full: { Sweep.Section } = {}
for i = 1, 128 do
    table.insert(full, at(0, i, 0, 1))
end
inspect(full, 64)
table.insert(full, at(0, 129, 0, 1))
assert(not pcall(Sweep.build, full, 64))
local base = at(0, 0, 0, 1)
local nextPoint = at(1, 0, 0, 1)
for _, invalid in { -1, 0, 2, 3.5, 65, math.huge, 0 / 0 } do
    assert(not pcall(Sweep.build, horn, invalid))
end
for _, invalid in { -1, 0, 0.004, 101, math.huge, 0 / 0 } do
    assert(not pcall(Sweep.build, { base, at(1, 0, 0, invalid) }, 8))
end
for _, invalid in { 0, 0.001, 5000, math.huge, 0 / 0 } do
    assert(not pcall(Sweep.build, { base, at(invalid, 0, 0, 1) }, 8))
end
assert(not pcall(Sweep.build, {}, 8))
assert(not pcall(Sweep.build, { base }, 8))
assert(not pcall(Sweep.build, { [1] = base, [2] = nextPoint, [9] = horn[4] }, 8))
assert(not pcall(Sweep.build, { base, nextPoint, base }, 8))
assert(not pcall(Sweep.build, { base, at(0.1, 0, 0, 1), at(0.1, 0.1, 0, 1) }, 8))
print("Sweep PASS horn, frusta, seams, winding, flat normals, closed edges, full budget and rejections")

local pipe = { at(0, 1, 0, 1), at(0, 4, 0, 1), at(0.5, 7, 0, 0.85) }
local smooth =
    Sweep.buildWithOptions(pipe, 12, { guide = V(1, 0, 0), aspect = 0.5, smooth = true, maxTriangles = 72 })
assert(#smooth.triangles == 72 and #smooth.normals == 36 + 24)
assert(math.abs(smooth.positions[1].x - 1) < 1e-6 and math.abs(smooth.positions[4].z + 0.5) < 1e-6)
local left, right = smooth.triangles[1][1], smooth.triangles[23][2]
assert(left.p == right.p and left.uv ~= right.uv and left.n == right.n)
for i, tri in smooth.triangles do
    local a, b, c =
        vec(smooth.positions[tri[1].p]), vec(smooth.positions[tri[2].p]), vec(smooth.positions[tri[3].p])
    for _, corner in tri do
        assert((corner.n > 36) == (i > 48))
        local shade = vec(smooth.normals[corner.n])
        assert(
            math.abs(vector.magnitude(shade) - 1) < 1e-5 and vector.dot(shade, vector.cross(b - a, c - a)) > 0
        )
    end
end
assert(not pcall(Sweep.buildWithOptions, pipe, 12, { guide = V(0, 1, 0) } :: Sweep.Options))
assert(not pcall(Sweep.buildWithOptions, pipe, 12, { aspect = 0 } :: Sweep.Options))
assert(not pcall(Sweep.buildWithOptions, pipe, 12, { maxTriangles = 71 } :: Sweep.Options))
print("Sweep options PASS elliptical guide, smooth seam, flat caps and local budget")
