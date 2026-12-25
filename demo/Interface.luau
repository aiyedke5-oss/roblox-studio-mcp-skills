-- Edit-only authoring pass. Runtime code only binds and restyles these instances.
local function build(screen: ScreenGui, ui: Folder)
    local theme = require(ui.Theme)
    local icons = require(ui.IconRegistry)
    local off, rel = UDim2.fromOffset, UDim2.fromScale
    local rgb = Color3.fromRGB
    local ink, paper, milk = theme.TextColor, theme.SurfaceColor, rgb(255, 255, 255)
    local blue = rgb(28, 142, 201)
    local function make(cls: string, parent: Instance, name: string, props: { [string]: any }?): any
        local obj: any = Instance.new(cls)
        obj.Name = name
        if obj:IsA("GuiObject") then
            obj.BorderSizePixel = 0
            obj.BackgroundTransparency = 1
        end
        for k, v in props or {} do
            obj[k] = v
        end
        obj.Parent = parent
        return obj
    end
    local function shape(node: GuiObject, color: Color3, r: number, weight: number)
        node.BackgroundColor3 = color
        node.BackgroundTransparency = 0
        if r > 0 then
            make("UICorner", node, "Radius", { CornerRadius = UDim.new(0, r) })
        end
        if weight > 0 then
            make(
                "UIStroke",
                node,
                "Outline",
                { Thickness = weight, Color = ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
            )
        end
    end
    local function gradient(node: GuiObject, top: Color3, bottom: Color3)
        make("UIGradient", node, "Tint", { Rotation = 90, Color = ColorSequence.new(top, bottom) })
    end
    local function centered(obj: GuiObject, x: number, y: number)
        obj.AnchorPoint = Vector2.new(0.5, 0.5)
        obj.Position = UDim2.new(0.5, x, 0.5, y)
        return obj
    end
    local function frame(parent: Instance, name: string, x: number, y: number, w: number, h: number)
        return make("Frame", parent, name, { Position = off(x, y), Size = off(w, h) })
    end
    local function art(parent: Instance, name: string, key: string, x: number, y: number, size: number)
        local a = make(
            "ImageLabel",
            parent,
            name,
            { Position = off(x, y), Size = off(size, size), Active = false, Selectable = false }
        )
        assert(icons.apply(a, key))
        return a
    end
    local function dots(node: GuiObject, r: number, alpha: number)
        local texture = make("ImageLabel", node, "Studs", {
            Size = rel(1, 1),
            ZIndex = 0,
            Active = false,
            Selectable = false,
            Interactable = false,
            ImageTransparency = alpha,
        })
        assert(icons.apply(texture, "Stud", 32))
        make("UICorner", texture, "Radius", { CornerRadius = UDim.new(0, r) })
    end
    local function text(
        parent: Instance,
        name: string,
        caption: string,
        x: number,
        y: number,
        w: number,
        h: number,
        size: number,
        color: Color3,
        border: number?
    )
        local t = make("TextLabel", parent, name, {
            Position = off(x, y),
            Size = off(w, h),
            Font = theme.FontFamily,
            Text = caption,
            TextSize = size,
            TextColor3 = color,
        })
        if border then
            make("UIStroke", t, "Contour", { Color = ink, Thickness = border })
        end
        return t
    end
    local function action(
        parent: Instance,
        key: string,
        title: string,
        x: number,
        y: number,
        w: number,
        h: number,
        color: Color3,
        icon: string?,
        size: number
    )
        local b = make("TextButton", parent, key, {
            Position = off(x, y),
            Size = off(w, h),
            Text = "",
            AutoButtonColor = false,
            Selectable = true,
            Active = true,
        })
        local face = make("Frame", b, "Face", { Size = UDim2.new(1, -6, 1, -10) })
        centered(face, 0, -2)
        make("UIScale", face, "Motion")
        local shade = make("Frame", face, "Depth", { Size = rel(1, 1), Position = off(0, 5), ZIndex = 0 })
        shape(shade, color:Lerp(ink, 0.34), theme.CornerRadius, theme.StrokeThickness)
        local surface = make("Frame", face, "Surface", { Size = rel(1, 1) })
        shape(surface, color, theme.CornerRadius, theme.StrokeThickness)
        gradient(surface, milk, rgb(235, 247, 251))
        local shine =
            make("Frame", surface, "Highlight", { Position = off(11, 3), Size = UDim2.new(1, -22, 0, 3) })
        shape(shine, milk, 3, 0)
        shine.BackgroundTransparency = 0.52
        local cut = 0
        if icon then
            cut = h - 14
            local a = art(face, "Icon", icon, 0, 0, cut)
            a.AnchorPoint = Vector2.new(0, 0.5)
            a.Position = UDim2.new(0, 7, 0.5, 0)
        end
        local label = text(face, "Caption", title, 0, 0, 1, 1, size, ink)
        label.Position = off(cut, 0)
        label.Size = UDim2.new(1, -cut, 1, 0)
        return b
    end
    screen.ResetOnSpawn = false
    screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    screen.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screen.DisplayOrder = 8
    local root = make("Frame", screen, "Root", { Size = rel(1, 1) })
    local wallet = frame(root, "Wallet", 0, 0, 144, 52)
    wallet.AnchorPoint = Vector2.new(1, 0)
    wallet.Position = UDim2.new(1, -19, 0, 14)
    shape(wallet, paper, 25, 3)
    art(wallet, "Token", "Coin", -6, -4, 60)
    text(wallet, "Balance", "350", 52, 0, 82, 50, 28, ink)
    local pin = art(wallet, "Pinned", "Board", -71, -3, 57)
    pin.Visible = false
    local home = action(root, "Home", "Menu", 17, 12, 148, 64, paper, "Island", 22)
    home.Visible = false
    local hero = frame(root, "Hero", 0, 0, 510, 362)
    centered(hero, 0, 0)
    hero.Position = rel(0.5, 0.413)
    make("UIScale", hero, "Zoom")
    local title = frame(hero, "Logo", 0, 0, 510, 256)
    title.Rotation = -5
    art(title, "Island", "Island", 170, -23, 172)
    text(title, "Shadow", "SUNFIN", 0, 79, 510, 113, 105, ink, 8)
    local word = text(title, "Sunfin", "SUNFIN", 0, 71, 510, 113, 105, milk, 7)
    gradient(word, rgb(255, 253, 147), rgb(255, 166, 23))
    local sub = text(title, "Bay", "BAY", 35, 158, 440, 97, 92, milk, 7)
    gradient(sub, milk, rgb(160, 255, 248))
    local play = action(hero, "Play", "Explore", 115, 278, 280, 80, theme.SuccessColor, "Play", 37)
    dots(play.Face.Surface, 16, 0.82)
    local dock = frame(root, "Dock", 0, 0, 542, 80)
    dock.AnchorPoint = Vector2.new(0.5, 1)
    dock.Position = UDim2.new(0.5, 0, 1, -16)
    make("UIScale", dock, "Zoom")
    make("UIListLayout", dock, "Row", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    for i, data in
        {
            { "Shop", "Shop", theme.AccentColor },
            { "Pack", "Bag", rgb(121, 237, 228) },
            {
                "Settings",
                "Settings",
                paper,
            },
        }
    do
        local b = action(dock, data[1], data[2], 0, 0, if i == 3 then 196 else 160, 72, data[3], data[1], 23)
        b.LayoutOrder = i
    end
    local host = make("ScrollingFrame", root, "Overlay", {
        Visible = false,
        Size = rel(1, 1),
        ZIndex = 4,
        Active = true,
        ScrollingDirection = Enum.ScrollingDirection.XY,
        CanvasSize = off(0, 0),
        ScrollBarThickness = 4,
    })
    local panel = make("CanvasGroup", host, "Panel", { Visible = false, Size = off(668, 394) })
    centered(panel, 0, 0)
    make("UIScale", panel, "Zoom")
    local back = make("Frame", panel, "Depth", { Position = off(11, 18), Size = UDim2.new(1, -22, 1, -26) })
    shape(back, blue, 26, 4)
    local sheet = make("Frame", panel, "Sheet", { Position = off(11, 9), Size = UDim2.new(1, -22, 1, -26) })
    shape(sheet, paper, 26, 4)
    local head = make("Frame", sheet, "Header", { Size = UDim2.new(1, 0, 0, 77) })
    shape(head, theme.PrimaryColor, 24, 0)
    gradient(head, rgb(152, 255, 253), rgb(100, 209, 248))
    dots(head, 24, 0.80)
    local foot =
        make("Frame", head, "Edge", { Position = UDim2.new(0, 0, 1, -16), Size = UDim2.new(1, 0, 0, 16) })
    shape(foot, paper, 0, 0)
    local edge = make("Frame", foot, "Trim", { Size = UDim2.new(1, 0, 0, 3) })
    shape(edge, ink, 0, 0)
    art(head, "Icon", "Shop", 14, -2, 70)
    local h = text(head, "Heading", "Surf Shop", 89, 0, 312, 60, 36, milk, 3)
    h.TextXAlignment = Enum.TextXAlignment.Left
    local cash = frame(head, "Cash", 0, 0, 112, 38)
    cash.Position = UDim2.new(1, -198, 0, 12)
    shape(cash, paper, 18, 2)
    art(cash, "Coin", "Coin", -4, -4, 46)
    text(cash, "Amount", "350", 38, 0, 66, 38, 22, ink)
    local close = action(head, "Close", "×", 0, 0, 56, 54, theme.ErrorColor, nil, 32)
    close.Position = UDim2.new(1, -63, 0, 4)
    local cards = frame(sheet, "Cards", 20, 84, 606, 230)
    make("UIListLayout", cards, "Layout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    local names = { "Coral Board", "Duck Float", "Reef Mask" }
    local colors = { rgb(255, 206, 174), rgb(255, 227, 116), rgb(151, 231, 248) }
    for i, key in { "Board", "Duck", "Mask" } do
        local card = frame(cards, key, 0, 0, 194, 230)
        card.LayoutOrder = i
        shape(card, milk, 18, 2.5)
        local well = frame(card, "Well", 7, 7, 180, 118)
        shape(well, colors[i], 12, 0)
        gradient(well, milk, rgb(242, 223, 208))
        dots(well, 12, 0.77)
        centered(art(well, "Art", key, 0, 0, 112), 0, 0)
        text(card, "Title", names[i], 0, 126, 194, 39, 23, ink)
        action(card, "Action", "Buy", 12, 164, 170, 56, theme.SuccessColor, nil, 20)
    end
    local settings = frame(sheet, "Options", 20, 90, 606, 218)
    settings.Visible = false
    local label = text(
        settings,
        "Help",
        "Reduce menu motion and button effects.",
        0,
        10,
        606,
        70,
        21,
        theme.MutedTextColor
    )
    label.TextWrapped = true
    centered(
        action(settings, "Motion", "Reduce motion: Off", 0, 0, 282, 68, theme.AccentColor, nil, 21),
        0,
        24
    )
    local status =
        text(sheet, "Status", "Choose a souvenir for your bag.", 0, 0, 1, 1, 17, theme.MutedTextColor)
    status.Font = theme.BodyFont
    status.TextWrapped = true
    status.Size = UDim2.new(1, -28, 0, 45)
    status.Position = UDim2.new(0, 14, 1, -50)
end
return build
