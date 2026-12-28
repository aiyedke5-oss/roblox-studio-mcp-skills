--!strict
-- Closed tube with a changing radius, rotation-minimizing cross sections and flat shading.
-- Accepts a simple polyline. Local checks do not detect nonadjacent self-intersection.
export type Section = { point: vector, radius: number }
type Corner = { p: number, n: number, uv: number }
type P = { x: number, y: number, z: number }
local function point(v: vector): P
    return { x = v.x, y = v.y, z = v.z }
end
export type Options = { guide: vector?, aspect: number?, smooth: boolean?, maxTriangles: number? }
local function build(path: { Section }, sides: number, options: Options?)
    local rows = #path
    assert(rows >= 2 and rows <= 128 and sides >= 3 and sides <= 64 and sides % 1 == 0, "invalid resolution")
    local aspect = if options and options.aspect then options.aspect else 1
    local budget = if options and options.maxTriangles then options.maxTriangles else 20000
    assert(aspect > 0 and aspect < math.huge, "invalid secondary radius scale")
    assert(budget % 1 == 0 and 2 * rows * sides <= math.min(20000, budget), "triangle budget exceeded")
    local count = 0
    for i in path do
        assert(i % 1 == 0 and i >= 1 and i <= rows, "expected a dense path")
        count += 1
    end
    assert(count == rows, "expected a dense path")
    local lengths = { 0 }
    local directions: { vector } = {}
    for i = 1, rows do
        local v = path[i]
        assert(vector.magnitude(v.point) < 5000 and v.radius >= 0.005 and v.radius <= 100)
        assert(v.radius * aspect >= 0.005 and v.radius * aspect <= 100, "secondary radius outside range")
        if i > 1 then
            local delta = v.point - path[i - 1].point
            local d = vector.magnitude(delta)
            assert(d >= vector.create(0.01, 0, 0).x, "section spacing too small")
            directions[i - 1] = delta / d
            lengths[i] = lengths[i - 1] + d
        end
    end
    local positions: { P } = {}
    local vertices: { vector } = {}
    local triangles: { { Corner } } = {}
    local uvs: { { u: number, v: number } } = {}
    local normals: { P } = {}
    local u = vector.create(0, 1, 0)
    if options and options.guide then
        local g = options.guide
        assert(vector.magnitude(g) > 0 and vector.magnitude(g) < math.huge, "invalid guide")
        u = vector.normalize(g)
        assert(math.abs(vector.dot(u, directions[1])) < 0.9999, "guide parallel to path")
    elseif math.abs(vector.dot(u, directions[1])) > 0.95 then
        u = vector.create(1, 0, 0)
    end
    local previous = directions[1]
    local function vertex(p: vector)
        table.insert(positions, point(p))
        table.insert(vertices, p)
    end
    for i = 1, rows do
        local t = (directions[i - 1] or directions[1]) + (directions[i] or directions[rows - 1])
        assert(vector.magnitude(t) > 0.25, "reversing tangent")
        t = vector.normalize(t)
        -- Minimal rotation between tangents. Avoid normalizing a zero cross on straight runs.
        local k = vector.cross(previous, t)
        local c = vector.dot(previous, t)
        assert(c > -0.98, "folded section")
        u = u + vector.cross(k, u) + vector.cross(k, vector.cross(k, u)) / (1 + c)
        u = vector.normalize(u - t * vector.dot(t, u))
        local v = vector.cross(t, u)
        for j = 0, sides do
            local a = 2 * math.pi * j / sides
            if j < sides then
                local p = path[i].point + path[i].radius * (math.cos(a) * u + math.sin(a) * aspect * v)
                if i > 1 then
                    -- A tight bend can send the inner rail backwards even with a valid tangent.
                    local rail = p - vertices[#vertices + 1 - sides]
                    assert(vector.dot(rail, directions[i - 1]) > 0, "folded rail")
                end
                vertex(p)
            end
            table.insert(uvs, { u = 0.02 + 0.96 * j / sides, v = 0.02 + 0.64 * lengths[i] / lengths[rows] })
        end
        previous = t
    end
    local function face(a: number, b: number, c: number, ua: number, ub: number, uc: number)
        local n = vector.cross(vertices[b] - vertices[a], vertices[c] - vertices[a])
        assert(vector.magnitude(n) > 1e-9, "degenerate face")
        table.insert(normals, point(vector.normalize(n)))
        local id = #normals
        table.insert(
            triangles,
            { { p = a, n = id, uv = ua }, { p = b, n = id, uv = ub }, { p = c, n = id, uv = uc } }
        )
    end
    for i = 0, rows - 2 do
        for j = 0, sides - 1 do
            local a, b = i * sides + j + 1, i * sides + (j + 1) % sides + 1
            local k = i * (sides + 1) + j + 1
            face(a, b, b + sides, k, k + 1, k + sides + 2)
            face(a, b + sides, a + sides, k, k + sides + 2, k + sides + 1)
        end
    end
    if options and options.smooth then
        -- Accumulate unnormalized crosses so wider facets contribute more. Positions
        -- are welded across the UV seam. Caps are added later with separate normals.
        local sums: { vector } = table.create(#vertices, vector.create(0, 0, 0))
        for _, tri in triangles do
            local a, b, c = vertices[tri[1].p], vertices[tri[2].p], vertices[tri[3].p]
            local n = vector.cross(b - a, c - a)
            for _, corner in tri do
                sums[corner.p] += n
            end
        end
        table.clear(normals)
        for i, sum in sums do
            assert(vector.magnitude(sum) > 1e-9, "opposing surface normals")
            sums[i] = vector.normalize(sum)
            normals[i] = point(sums[i])
        end
        for _, tri in triangles do
            local a, b, c = vertices[tri[1].p], vertices[tri[2].p], vertices[tri[3].p]
            local n = vector.cross(b - a, c - a)
            for _, corner in tri do
                assert(vector.dot(n, sums[corner.p]) > 0, "smooth normal crosses a fold")
                corner.n = corner.p
            end
        end
    end
    for _, i in { 1, rows } do
        vertex(path[i].point)
        local x = if i == 1 then 0.25 else 0.75
        local sign = if i == 1 then -1 else 1
        table.insert(uvs, { u = x, v = 0.83 })
        local base = #uvs
        for j = 0, sides - 1 do
            local a = 2 * math.pi * j / sides
            -- The first cap faces against the path. Mirror its island to retain UV winding.
            table.insert(uvs, { u = x + 0.14 * math.cos(a), v = 0.83 + sign * 0.14 * math.sin(a) })
            local m, n = j + 1, (j + 1) % sides + 1
            if i == 1 then
                m, n = n, m
            end
            face(#vertices, (i - 1) * sides + m, (i - 1) * sides + n, base, base + m, base + n)
        end
    end
    return { positions = positions, normals = normals, uvs = uvs, triangles = triangles }
end
local function buildDefault(path: { Section }, sides: number)
    return build(path, sides, nil)
end
return { build = buildDefault, buildWithOptions = build }
