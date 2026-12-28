--!strict
-- Revolve a radius profile around Y. The low and high ends are closed.
-- Positions, normals and UVs have separate indices. No engine APIs or asset IDs.
export type Ring = { y: number, radius: number }
export type Point = { x: number, y: number, z: number }
export type UV = { u: number, v: number }
export type Corner = { p: number, n: number, uv: number }
export type Plan = {
    positions: { Point },
    normals: { Point },
    uvs: { UV },
    triangles: { { Corner } },
}

export type Options = { seamAngle: number?, smoothAngle: number?, maxTriangles: number? }

-- Sagitta of one chord in the same units as the largest radius (studs or pixels).
local function segmentsFor(radius: number, tolerance: number): number
    assert(
        radius > 0 and radius < math.huge and tolerance > 0 and tolerance < math.huge,
        "invalid error target"
    )
    local n = math.max(3, math.ceil(math.pi / math.acos(math.max(-1, 1 - tolerance / radius))))
    assert(n <= 256, "error target requires more than 256 segments")
    return n
end

local function build(profile: { Ring }, segments: number, options: Options?): Plan
    local offset = if options and options.seamAngle then options.seamAngle else 0
    local angle = if options and options.smoothAngle then options.smoothAngle else 0
    local budget = if options and options.maxTriangles then options.maxTriangles else 20000
    assert(math.abs(offset) < math.huge and angle >= 0 and angle <= math.pi, "invalid angle in radians")
    offset %= 2 * math.pi
    assert(budget >= 1 and budget % 1 == 0, "invalid triangle budget")
    local rows = #profile
    -- Local guardrails for a single prop in studs. Validate before allocating buffers.
    assert(rows >= 2 and rows <= 128, "expected 2 to 128 rings")
    assert(segments >= 3 and segments <= 256 and segments % 1 == 0, "expected 3 to 256 whole segments")
    assert(2 * segments * rows <= math.min(20000, budget), "triangle budget exceeded")
    local distance = { 0 }
    for i = 1, rows do
        local ring = profile[i]
        assert(math.abs(ring.y) <= 1000 and ring.radius >= 0.01 and ring.radius <= 1000, "invalid ring")
        if i > 1 then
            local previous = profile[i - 1]
            local rise = ring.y - previous.y
            assert(rise >= 0.001, "expected rings in increasing height order")
            distance[i] = distance[i - 1] + math.sqrt(rise * rise + (ring.radius - previous.radius) ^ 2)
        end
    end

    local mesh: Plan = { positions = {}, normals = {}, uvs = {}, triangles = {} }
    local function sample(s: number): (number, number)
        local a = offset + 2 * math.pi * s / segments
        return math.cos(a), math.sin(a)
    end

    -- One welded position per slice, one extra UV column to unwrap the seam at +X.
    for i = 1, rows do
        local ring = profile[i]
        local v = 0.62 - 0.60 * distance[i] / distance[rows]
        for s = 0, segments - 1 do
            local x, z = sample(s)
            table.insert(mesh.positions, { x = x * ring.radius, y = ring.y, z = z * ring.radius })
            table.insert(mesh.uvs, { u = 0.02 + 0.96 * s / segments, v = v })
        end
        table.insert(mesh.uvs, { u = 0.98, v = v })
    end

    -- Compute unit slopes before emitting normals. Share one normal strip at
    -- smooth transitions and allocate a band strip only when a rim needs it.
    local slopes: { { radial: number, y: number } } = {}
    for i = 1, rows - 1 do
        local ny = (profile[i].radius - profile[i + 1].radius) / (profile[i + 1].y - profile[i].y)
        local inv = 1 / math.sqrt(1 + ny * ny)
        slopes[i] = { radial = inv, y = ny * inv }
    end
    local function strip(radial: number, y: number): number
        local base = #mesh.normals
        for s = 0, segments - 1 do
            local x, z = sample(s)
            table.insert(mesh.normals, { x = x * radial, y = y, z = z * radial })
        end
        return base
    end

    local shared: { [number]: number } = {}
    if angle > 0 then
        local threshold = math.cos(angle)
        for row = 2, rows - 1 do
            local a, b = slopes[row - 1], slopes[row]
            if a.radial * b.radial + a.y * b.y >= threshold - 1e-12 then
                local radial, y = a.radial + b.radial, a.y + b.y
                local length = math.sqrt(radial * radial + y * y)
                for _, n in { a, b } do
                    assert(radial * n.radial + y * n.y > 0, "reduce smoothing angle")
                end
                shared[row] = strip(radial / length, y / length)
            end
        end
    end
    local function side(row: number, s: number, base: number): Corner
        local index = s % segments + 1
        return {
            p = (row - 1) * segments + index,
            n = (shared[row] or base) + index,
            uv = (row - 1) * (segments + 1) + s + 1,
        }
    end
    for i, slope in slopes do
        local base = if shared[i] and shared[i + 1] then 0 else strip(slope.radial, slope.y)
        for s = 0, segments - 1 do
            local a, b = side(i, s, base), side(i + 1, s, base)
            local c, d = side(i + 1, s + 1, base), side(i, s + 1, base)
            table.insert(mesh.triangles, { a, b, c })
            table.insert(mesh.triangles, { a, c, d })
        end
    end

    local function cap(row: number, up: number, u: number)
        table.insert(mesh.positions, { x = 0, y = profile[row].y, z = 0 })
        table.insert(mesh.normals, { x = 0, y = up, z = 0 })
        table.insert(mesh.uvs, { u = u, v = 0.81 })
        local center = { p = #mesh.positions, n = #mesh.normals, uv = #mesh.uvs }
        local function rim(s: number): Corner
            local index = s % segments + 1
            return { p = (row - 1) * segments + index, n = center.n, uv = center.uv + index }
        end
        for s = 0, segments - 1 do
            local x, z = sample(s)
            table.insert(mesh.uvs, { u = u + 0.15 * x, v = 0.81 - up * 0.15 * z })
            local a, b = rim(s), rim(s + 1)
            if up > 0 then
                a, b = b, a
            end
            table.insert(mesh.triangles, { center, a, b })
        end
    end
    cap(1, -1, 0.25)
    cap(rows, 1, 0.75)
    return mesh
end

local function buildDefault(profile: { Ring }, segments: number)
    return build(profile, segments, nil)
end
return { build = buildDefault, buildWithOptions = build, segmentsFor = segmentsFor }
