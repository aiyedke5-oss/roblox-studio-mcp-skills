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

local function build(profile: { Ring }, segments: number): Plan
    local rows = #profile
    -- Local guardrails for a single prop in studs. Validate before allocating buffers.
    assert(rows >= 2 and rows <= 128, "expected 2 to 128 rings")
    assert(segments >= 3 and segments <= 256 and segments % 1 == 0, "expected 3 to 256 whole segments")
    assert(2 * segments * rows <= 20000, "triangle budget exceeded")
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
        local a = 2 * math.pi * s / segments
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

    local function side(row: number, s: number, band: number): Corner
        local index = s % segments + 1
        return {
            p = (row - 1) * segments + index,
            n = (band - 1) * segments + index,
            uv = (row - 1) * (segments + 1) + s + 1,
        }
    end

    for i = 1, rows - 1 do
        -- Smooth around a band, creased between bands. Account for its slope.
        local ny = (profile[i].radius - profile[i + 1].radius) / (profile[i + 1].y - profile[i].y)
        local inv = 1 / math.sqrt(1 + ny * ny)
        for s = 0, segments - 1 do
            local x, z = sample(s)
            table.insert(mesh.normals, { x = x * inv, y = ny * inv, z = z * inv })
            local a, b = side(i, s, i), side(i + 1, s, i)
            local c, d = side(i + 1, s + 1, i), side(i, s + 1, i)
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

return { build = build }
