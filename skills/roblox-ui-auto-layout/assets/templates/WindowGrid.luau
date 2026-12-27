--!strict
-- Virtual grid for fixed-height tiles. The caller owns the GuiObjects, focus and signals.
export type Binding = {
    read slot: number,
    read index: number,
    read key: string,
    read x: number,
    read y: number,
    read width: number,
    read height: number,
    read visible: boolean,
}

local function new(capacity: number)
    assert(capacity % 1 == 0 and capacity >= 1 and capacity <= 1024)
    local active: { [number]: Binding } = {}
    local keys: { string } = {}
    local refreshed = false

    local function setItems(items: { string })
        local seen: { [string]: boolean } = {}
        local count = 0
        for i, key in items do
            assert(i % 1 == 0 and i >= 1 and i <= #items)
            assert(type(key) == "string" and key ~= "" and not seen[key], "expected unique inventory keys")
            count += 1
            seen[key] = true
        end
        assert(count == #items)
        keys = table.clone(items)
        refreshed = true
    end

    local function layout(
        offset: number,
        viewport: number,
        columns: number,
        width: number,
        height: number,
        gap: number
    )
        assert(columns % 1 == 0 and columns >= 1 and columns <= capacity)
        assert(math.abs(offset) < math.huge and viewport >= 0 and viewport < math.huge)
        assert(width > 0 and height > 0 and gap >= 0 and width + height + gap < math.huge)
        local stride = height + gap
        local rows = math.ceil(#keys / columns)
        local extent = math.max(0, rows * stride - gap)
        assert(extent < math.huge and columns * (width + gap) < math.huge)
        local top = math.clamp(offset, 0, math.max(0, extent - viewport))
        -- Include one spare row on each side. Clamp the last, possibly partial, row.
        local first = math.max(0, math.floor(top / stride) - 1) * columns + 1
        local last = if viewport == 0
            then 0
            else math.min(#keys, (math.ceil((top + viewport) / stride) + 1) * columns)
        assert(last - first + 1 <= capacity, "increase tile pool for viewport and overscan")
        local hidden: { number } = {}
        local changed: { Binding } = {}
        for slot, previous in active do
            if refreshed or previous.index < first or previous.index > last then
                active[slot] = nil
                table.insert(hidden, slot)
            end
        end
        for i = first, last do
            local slot = (i - 1) % capacity + 1
            local x = (i - 1) % columns * (width + gap)
            local y = math.floor((i - 1) / columns) * stride
            local visible = y < top + viewport and y + height > top
            local previous = active[slot]
            if
                previous
                and previous.x == x
                and previous.y == y
                and previous.width == width
                and previous.height == height
                and previous.visible == visible
            then
                continue
            end
            local binding = {
                slot = slot,
                index = i,
                key = keys[i],
                x = x,
                y = y,
                width = width,
                height = height,
                visible = visible,
            }
            table.freeze(binding)
            active[slot] = binding
            table.insert(changed, binding)
        end
        refreshed = false
        return { hidden = hidden, changed = changed, canvasHeight = extent, offset = top }
    end

    local function resolve(held: Binding): string?
        -- Object identity, not index or key equality, invalidates delayed clicks and image loads.
        if refreshed or not held.visible or active[held.slot] ~= held then
            return nil
        end
        return held.key
    end

    local function clear()
        table.clear(active)
        table.clear(keys)
        refreshed = false
    end

    return table.freeze({ setItems = setItems, layout = layout, resolve = resolve, clear = clear })
end

return table.freeze({ new = new })
