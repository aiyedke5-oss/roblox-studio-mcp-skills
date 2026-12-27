return function(face, pivot, scale)
    local det = scale[1] * scale[2] * scale[3]
    if det == 0 then
        return nil
    end
    local out = {}
    for i, corner in face do
        local p, n = {}, {}
        local sum = 0
        for k = 1, 3 do
            p[k] = pivot[k] + (corner.p[k] - pivot[k]) * scale[k]
            n[k] = corner.n[k] / scale[k]
            sum += n[k] ^ 2
        end
        for k = 1, 3 do
            n[k] /= math.sqrt(sum)
        end
        out[i] = { p = p, n = n, uv = table.clone(corner.uv) }
    end
    if det < 0 then
        out[2], out[3] = out[3], out[2]
    end
    return out
end
