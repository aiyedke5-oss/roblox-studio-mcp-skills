-- Deliberately faulty offline fixture. Keep out of games.
return function(face, pivot, scale)
    local out = table.clone(face)
    for _, corner in out do
        for i = 1, 3 do
            corner.p[i] *= scale[i]
        end
    end
    return out
end
