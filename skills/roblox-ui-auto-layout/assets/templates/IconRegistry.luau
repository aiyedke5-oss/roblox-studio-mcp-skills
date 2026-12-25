--!strict
-- Source art lives beside templates in assets/sunfin. Recheck permission in the destination.
local atlas = "rbxassetid://80591341535183"
local stud = "rbxassetid://72939595953404"
local function entry(id: string, file: string, purpose: string, x: number, y: number, side: number)
    return table.freeze({
        id = id,
        purpose = purpose,
        source = file,
        license = "Original generated artwork, MIT",
        status = "Restricted. Loaded in local Edit and solo Play. Moderation unconfirmed.",
        offset = Vector2.new(x, y),
        size = Vector2.new(side, side),
    })
end
local function icon(purpose: string, x: number, y: number)
    return entry(atlas, "Atlas.png", purpose, x, y, 202)
end
local items = table.freeze({
    Island = icon("Home and island mark", 24, 32),
    Coin = icon("Session currency", 234, 33),
    Settings = icon("Preferences", 445, 32),
    Shop = icon("Open shop", 24, 247),
    Pack = icon("Open inventory", 234, 243),
    Play = icon("Explore island", 444, 245),
    Board = icon("Coral board", 20, 453),
    Duck = icon("Duck float", 229, 449),
    Mask = icon("Reef mask", 436, 451),
    Stud = entry(stud, "Stud.png", "Repeating bevel", 0, 0, 96),
})
local function apply(view: ImageLabel | ImageButton, name: string, tileSize: number?): boolean
    local item = items[name]
    if not item or not string.match(item.id, "^rbxassetid://[1-9]%d*$") then
        view.Image = ""
        return false
    end
    local tiled = name == "Stud"
    if tiled then
        local pixels = tileSize or 32
        assert(pixels > 0 and pixels < math.huge)
        view.TileSize = UDim2.fromOffset(pixels, pixels)
    end
    view.ImageRectOffset = item.offset
    view.ImageRectSize = if tiled then Vector2.zero else item.size
    view.ScaleType = if tiled then Enum.ScaleType.Tile else Enum.ScaleType.Fit
    view.Image = item.id
    return true
end
return table.freeze({ items = items, apply = apply })
