--!strict
-- Pure layout for a header, a row or stack of three cards, and a status line.
return function(width: number, height: number, largeText: boolean)
    assert(width > 0 and height > 0 and width < math.huge and height < math.huge)
    local stacked = width < 570 and height >= 500
    local w = if stacked then 376 else 668
    local h = if stacked then 510 else 394
    local scale = math.min((width - 8) / w, (height - 6) / h, if largeText then 1.18 else 1.08)
    return {
        stacked = stacked,
        width = w,
        height = h,
        scale = math.max(0.1, scale),
        useScroll = scale < 0.82,
        cardWidth = if stacked then 314 else 194,
        cardHeight = if stacked then 112 else 230,
        gap = if stacked then 10 else 12,
    }
end
