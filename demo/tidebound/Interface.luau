local Shared = script.Parent
local S = require(Shared.Surface).withStyle({ classic = true, ink = "071937", lining = "547AB5" })
local M = require(Shared.Motion)
local X = require(Shared.Expedition)
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local V, P, U = Vector2.new, UDim2.fromOffset, UDim2.fromScale
local C = Color3.fromHex
local function atlas()
    local pixels = buffer.create(432 * 432 * 4)
    for i = 0, 11 do
        local b = game:GetService("EncodingService")
            :Base64Decode(buffer.fromstring(Shared.Icons["Band" .. i].Value))
        buffer.copy(pixels, i * 62208, b)
    end
    local img = assert(game:GetService("AssetService"):CreateEditableImage({ Size = V(432, 432) }))
    img:WritePixelsBuffer(V(0, 0), img.Size, pixels)
    return img
end
local aqua = { "81FCFF", "1FBDF5", "2468D8", "133899", "5DF4FF" }
local gold = { "FFF784", "FFBA2E", "FA7123", "B13C21", "FFF68C" }
local royal = { "F590FF", "AB60FF", "6945D8", "46178C", "FFA7FF" }
local lime = { "C4FF66", "72E433", "32B940", "147539", "EDFF93" }
local red = { "FF9C6E", "FF505E", "D82452", "991B37", "FFBBA8" }

local function new(screen, send)
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local hud = S.box(screen, "HUD", 0, 0, 1, 1, 2)
    hud.Size = U(1, 1)
    local ok, img = pcall(atlas)
    screen:SetAttribute("Atlas", ok)
    local content = if ok then Content.fromObject(img) else nil
    local function icon(parent, i, x, y, size)
        if not ok then
            local words = { "G", "XP", "BAG", "I", "II", "III", "P", "DEF", "N" }
            return S.text(
                parent,
                "Fallback",
                words[i],
                x - size * 0.5,
                y - size * 0.5,
                size,
                size,
                math.min(23, size * 0.52),
                8
            )
        end
        local im = Instance.new("ImageLabel")
        im.Name = "Art"
        im.BackgroundTransparency = 1
        im.AnchorPoint = V(0.5, 0.5)
        im.ImageContent = content
        im.ImageRectOffset = V(({ 0, 144, 287 })[(i - 1) % 3 + 1], ({ 0, 144, 279 })[math.ceil(i / 3)])
        im.ImageRectSize = V(143, if i > 6 then 148 elseif i == 6 then 133 else 138)
        im.Size = P(size, size)
        im.Position = P(x, y)
        im.ZIndex = 7
        im.Parent = parent
        return im
    end
    local function label(p, n, msg, x, y, w, h, size, color, align)
        local l = S.text(p, n, msg, x, y, w, h, size, 9, color, align, math.min(3.5, 0.11 * size))
        l.TextScaled = true
        local cap = Instance.new("UITextSizeConstraint")
        cap.MaxTextSize = size
        cap.MinTextSize = 8
        cap.Parent = l
        return l
    end
    local function button(p, name, x, y, w, h, colors, msg, callback, size)
        local b = S.button(p, name, x, y, w, h, 10)
        S.plate(b, colors, 12, 5, 21, 0.8, 3)
        local caption = label(b, "Label", msg, 4, 0, w - 8, h - 5, size or 21)
        M.bind(b, callback)
        return b, caption
    end
    local function meter(parent, name, w, h, x, y, c)
        local track = S.box(parent, name, x, y, w, h, 5, "071833", h / 2, "05142B", 2)
        local fill = S.box(track, "Fill", 0, 0, w, h, 1, "FFFFFF", h / 2)
        S.gradient(fill, c[1], c[2], c[3])
        return fill
    end
    local function zone(name, w, h, x, y)
        local f = S.box(hud, name, 0, 0, w, h, 4)
        f.AnchorPoint = V(x, y)
        S.scale(f, "Fit")
        return f
    end
    local top = zone("Voyage", 318, 112, 0, 0)
    local panel = S.well(top, "Vitals", 0, 0, 287, 62, 2, 16)
    icon(panel, 2, 28, 31, 54)
    local level = label(panel, "Level", "LV 1", 55, 2, 62, 26, 19, "90FEFF")
    local coins = label(panel, "GoldAmount", "0", 162, 2, 109, 26, 21, "FFE575", Enum.TextXAlignment.Left)
    icon(panel, 1, 143, 15, 28)
    local increase = M.counter(coins, 0)
    local health = meter(panel, "Health", 215, 16, 56, 35, lime)
    local route = S.well(top, "Wayfinder", 0, 70, 287, 44, 3, 12)
    icon(route, 9, 20, 22, 44)
    local quest =
        label(route, "Objective", "Joining the coast…", 43, 5, 235, 34, 16, nil, Enum.TextXAlignment.Left)
    local bag = zone("Satchel", 88, 83, 1, 0)
    local open = false
    local data, life, serial, choice = nil, 0, 0, "Tide"
    local bar = zone("Actions", 364, 86, 0.5, 1)
    local regent = zone("Encounter", 354, 60, 0.5, 0)
    local enemy = S.well(regent, "Enemy", 0, 0, 354, 60, 2, 14)
    local title = label(enemy, "Name", "Sunken Regent", 4, 1, 346, 31, 22, "FFD86A")
    local boss = meter(enemy, "Life", 321, 13, 16, 36, red)
    regent.Visible = false
    local actionLabels = {}
    local function fire(op, id)
        if not data then
            return
        end
        serial += 1
        send(op, life, serial, id or "")
    end
    local function act(name)
        if not open then
            fire("Act", name)
        end
    end
    local gamepad = false
    local actions = {
        { "Slash", "F", "RT", 4, aqua },
        { "Guard", "Q", "LT", 8, gold },
        { "Dash", "E", "RB", 9, lime },
        { "Wave", "R", "X", 2, royal },
    }
    for i, t in actions do
        local b, word = button(bar, t[1], 45 + 91 * (i - 1), 43, 78, 78, t[5], "", function()
            act(t[1])
        end, 16)
        local art = icon(b, t[4], 39, 28, 56)
        word.Position = P(0, 49)
        word.Size = P(78, 24)
        word.Text = t[1]
        local badge = S.well(b, "Key", -4, -6, 28, 23, 12, 6)
        label(badge, "KeyName", t[2], 0, 0, 28, 23, 15)
        actionLabels[t[1]] = { word = word, badge = badge, art = art, untilTime = 0 }
    end
    local veil = S.box(screen, "Curtain", 0, 0, 0, 0, 10, "001329")
    veil.Size = U(1, 1)
    veil.BackgroundTransparency = 0.36
    veil.Visible = false
    veil.Active = true
    local fit = S.box(veil, "Fit", 0, 0, 790, 510, 1)
    fit.AnchorPoint = V(0.5, 0.5)
    fit.Position = U(0.5, 0.5)
    S.scale(fit, "FitScale")
    local window = S.well(fit, "Armory", 0, 0, 790, 510, 2, 20)
    S.scale(window, "Motion")
    window.AnchorPoint = V(0.5, 0.5)
    window.Position = U(0.5, 0.5)
    window.Visible = false
    local head = S.box(window, "Header", 0, 0, 790, 75, 8)
    S.plate(head, aqua, 17, 6, 24, 0.77)
    icon(head, 3, 36, 29, 86)
    local heading = label(head, "Heading", "Tidebound", 86, 1, 238, 64, 39, nil, Enum.TextXAlignment.Left)
    local wallet = S.well(head, "Purse", 453, 11, 238, 47, 12, 14)
    icon(wallet, 1, 21, 23, 40)
    icon(wallet, 7, 152, 23, 41)
    local balance = label(wallet, "Balance", "0", 41, 2, 88, 42, 23, "FFE583")
    local pearls = label(wallet, "Pearls", "0", 176, 2, 55, 42, 22)
    local function toggle()
        if not data then
            return
        end
        open = not open
        hud.Visible = not open
        if open then
            veil.Visible = true
        end
        M.window(window, open, function()
            if not open then
                veil.Visible = false
            end
        end)
        if gamepad then
            Gui.SelectedObject = if open then head.Close else nil
        end
    end
    local close = button(head, "Close", 748, 35, 56, 53, red, "×", toggle, 37)
    local pack, packText = button(bag, "Pack", 44, 41, 80, 78, gold, "Pack", toggle, 18)
    icon(pack, 3, 40, 24, 65)
    packText.Position = P(0, 46)
    packText.Size = P(80, 29)
    local collection = S.box(window, "Collection", 18, 89, 750, 252, 4)
    local cardList = {}
    local function selectBlade(id)
        choice = id
        for key, c in cardList do
            c.mark.Visible = choice == key
        end
    end
    for i, key in { "Tide", "Coral", "Night" } do
        local item = X.catalog[key]
        local card = S.button(collection, key, 122 + 253 * (i - 1), 126, 237, 249, 3)
        local plate = S.box(card, "Inset", 0, 0, 237, 249, 2)
        S.plate(plate, ({ aqua, gold, royal })[i], 15, 6, 32, 0.78, 3)
        local halo = S.box(card, "Chosen", -5, -5, 247, 259, 1, "FFF297", 18, "FFBB35", 2)
        label(card, "Blade", item.name, 7, 5, 222, 38, 27)
        label(card, "Tier", item.tier, 10, 41, 217, 23, 17, "FFF4AF")
        icon(card, item.icon, 119, 127, 126)
        local info = label(card, "Power", "", 7, 192, 222, 24, 18)
        local tag = label(card, "Tag", "", 6, 215, 225, 25, 16, "BDFEFF")
        cardList[key] = { card = card, mark = halo, info = info, tag = tag }
        M.bind(card, function()
            selectBlade(key)
            if data then
                data.refresh()
            end
        end, { hoverScale = 1.018 })
    end
    local controls = S.box(window, "Forge", 18, 359, 754, 135, 5)
    local xp = meter(controls, "Experience", 350, 24, 7, 6, aqua)
    local xpText = label(controls, "Level", "", 5, 1, 350, 34, 17)
    local progress = label(controls, "Record", "", 370, 0, 377, 38, 18, "FFDE85")
    local get, getText = button(controls, "Get", 121, 88, 236, 73, lime, "Equip", function()
        local have = choice == "Tide" or data[string.lower(choice)]
        fire(if have then "Equip" else "Obtain", choice)
    end, 23)
    local upgrade, upgradeText = button(controls, "Temper", 377, 88, 237, 73, gold, "Temper", function()
        fire("Upgrade")
    end, 20)
    local gift, giftText = button(controls, "Daily", 633, 88, 236, 73, royal, "Daily", function()
        fire("Daily")
    end, 21)
    local toast = S.well(screen, "Notice", 0, 0, 435, 52, 20, 14)
    toast.AnchorPoint = V(0.5, 0.5)
    toast.Position = U(0.5, 0.72)
    S.scale(toast, "Fit")
    local message = label(toast, "Message", "", 8, 0, 419, 52, 21, "FFF698")
    toast.Visible = false
    local deadline = 0
    local markers = {}
    local function directions()
        local coast = workspace:FindFirstChild("Tidebound")
        if not coast then
            return
        end
        for _, name in { "Dawn", "Dusk" } do
            local island = coast:FindFirstChild(name)
            local heart = island and island:FindFirstChild("Heart")
            if heart and not markers[heart] then
                local sign = Instance.new("BillboardGui")
                sign.Name = "Bearing"
                sign.Size = P(118, 40)
                sign.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
                sign.AlwaysOnTop = true
                sign.MaxDistance = 175
                sign.Parent = heart
                label(
                    sign,
                    "Goal",
                    string.upper(name),
                    2,
                    2,
                    114,
                    32,
                    21,
                    if name == "Dawn" then "FFDE65" else "E2B5FF"
                )
                markers[heart] = sign
            end
        end
        for heart, sign in markers do
            if not heart.Parent then
                markers[heart] = nil
            else
                local id = string.lower(heart.Parent.Name)
                local lit = data[id]
                sign.Enabled = not lit and not open and hud.Visible and screen.Enabled
                if lit and not sign:GetAttribute("Lit") then
                    heart.Color = C("26ECEB")
                    sign:SetAttribute("Lit", true)
                end
            end
        end
    end
    local function objective()
        if not data.dawn then
            return "Light Dawn  •  west bridge"
        elseif not data.dusk then
            return "Light Dusk  •  east bridge"
        elseif not data.warden then
            return "Defeat the Sunken Regent"
        elseif data.night then
            return if data.temper == 3 then "Reef keeper  •  arena rematch" else "Temper your blade in Pack"
        end
        return if data.pearls >= 2 then "Craft Starfall in Pack" else "Win pearls to craft Starfall"
    end
    local function refresh()
        increase(data.coins)
        level.Text = "LV " .. data.level
        balance.Text = tostring(data.coins)
        pearls.Text = tostring(data.pearls)
        for key, c in cardList do
            local have = key == "Tide" or data[string.lower(key)]
            c.info.Text = (18 + X.catalog[key].bonus + data.temper * 3) .. " DAMAGE"
            c.tag.Text = if key == data.equipped
                then "EQUIPPED"
                elseif have then "OWNED"
                elseif key == "Night" then "2 PEARLS"
                else "45 GOLD"
        end
        local have = choice == "Tide" or data[string.lower(choice)]
        local locked = choice == data.equipped
        getText.Text = if locked
            then "Equipped"
            elseif have then "Equip"
            elseif choice == "Coral" then "Buy · 45 gold"
            else "Craft · 2 pearls"
        get.Interactable = not locked
        upgradeText.Text = if data.temper == 3
            then "Max temper"
            else "Temper · " .. (30 * (data.temper + 1)) .. " gold"
        upgrade.Interactable = data.temper < 3
        gift.Interactable = data.day < math.floor(workspace:GetServerTimeNow() / 86400)
        giftText.Text = if gift.Interactable then "Daily · +15 gold" else "Gift claimed"
        for _, b in { get, upgrade, gift } do
            b.Face.BackgroundColor3 = C(if b.Interactable then "FFFFFF" else "748298")
        end
        M.progress(xp, data.xp % 100, 100, 0.25)
        xpText.Text = "Lv " .. data.level .. "     " .. (data.xp % 100) .. " / 100 XP"
        progress.Text = if data.warden
            then "Reef keeper   ·   " .. data.wins .. (if data.wins == 1 then " win" else " wins")
            else "First win unlocks Reef keeper"
        quest.Text = objective()
        selectBlade(choice)
    end
    local function sync(generation, last, state, reason)
        if generation < life or (data and generation == life and state.revision < data.revision) then
            return
        end
        if not data or generation ~= life then
            choice = state.equipped
            serial = 0
        end
        data = state
        life = generation
        serial = math.max(serial, last)
        data.refresh = refresh
        refresh()
        if reason and reason ~= "" then
            message.Text = reason
            toast.Visible = true
            deadline = os.clock() + 2.1
        end
    end
    local function resize()
        local w, h = screen.AbsoluteSize.X, screen.AbsoluteSize.Y
        local flat = h < 436 and w > h * 1.35
        local compact = w < 630 and not flat
        local scale = math.clamp(math.min(w / 1070, h / 655), 0.69, 1.08)
        top.Fit.Scale = scale
        top.Position = P(15, 12)
        bag.Fit.Scale = scale
        bag.Position = UDim2.new(1, -15, 0, 12)
        regent.Fit.Scale = scale
        regent.Position = UDim2.new(0.5, 0, 0, if w < 960 * scale then (if flat then 66 else 104) else 12)
        local touch = Input.PreferredInput == Enum.PreferredInput.Touch
        gamepad = Input.PreferredInput == Enum.PreferredInput.Gamepad
        packText.Text = if gamepad then "Y · Pack" elseif touch then "Pack" else "B · Pack"
        for _, a in actions do
            local badge = actionLabels[a[1]].badge
            badge.Visible = not touch
            badge.KeyName.Text = if gamepad then a[3] else a[2]
        end
        local barScale = math.min(scale, (w - 16) / 364)
        bar.Fit.Scale = barScale
        bar.Position = UDim2.new(0.5, 0, 1, if touch and w < 550 and not flat then -182 else -18)
        toast.Fit.Scale = math.min(1, (w - 14) / 435)
        toast.Position = U(0.5, if open then 0.55 else 0.63)
        local width, height = if compact then 396 else 790, if compact then 532 else 510
        if flat then
            width, height = 868, 350
        end
        fit.Size = P(width, height)
        fit.FitScale.Scale = math.min(1.24, (w - 16) / width, (h - 18) / height)
        window.Size = fit.Size
        head.Size = P(width, 75)
        close.Position = P(width - 40, 35)
        close.Size = P(62, 60)
        close.Label.Size = P(54, 55)
        xp.Parent.Size = P(if flat then 314 else 350, 24)
        xpText.Size = P(if flat then 314 else 350, 34)
        progress.Size = P(if flat then 263 else 377, 38)
        if flat then
            heading.Text = "Tidebound"
            heading.Size = P(238, 64)
            wallet.Position = P(518, 11)
            collection.Position = P(15, 86)
            controls.Position = P(15, 303)
            controls.Size = P(840, 34)
            progress.Position = P(330, -1)
            for i, b in { get, upgrade, gift } do
                b.Position = P(725, -181 + 84 * (i - 1))
                b.Size = P(212, 71)
                b.Label.Size = P(204, 66)
            end
        elseif compact then
            heading.Text = "Pack"
            heading.Size = P(77, 64)
            wallet.Position = P(166, 16)
            wallet.Size = P(238, 47)
            collection.Position = P(14, 100)
            controls.Position = P(13, 233)
            controls.Size = P(370, 280)

            progress.Position = P(0, 38)
            for i, b in { get, upgrade, gift } do
                b.Position = P(184, 108 + (i - 1) * 69)
                b.Size = P(345, 59)
                b.Label.Size = P(337, 54)
            end
        else
            heading.Text = "Tidebound"
            heading.Size = P(238, 64)
            wallet.Position = P(453, 11)
            collection.Position = P(18, 89)
            controls.Position = P(18, 359)
            controls.Size = P(754, 135)
            progress.Position = P(370, 0)
            for i, b in { get, upgrade, gift } do
                b.Position = P(121 + 256 * (i - 1), 88)
                b.Size = P(236, 73)
                b.Label.Size = P(228, 68)
            end
        end
        collection.Magnify.Scale = if compact then 0.49 elseif flat then 0.80 else 1
        wallet.Magnify.Scale = if compact then 0.64 else 1
    end
    S.scale(collection, "Magnify")
    S.scale(wallet, "Magnify")
    local resizeLink = screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    local inputLink = Input:GetPropertyChangedSignal("PreferredInput"):Connect(resize)
    resize()
    local lastHP, lastEnemy = -1, -1
    local function step(root, hum, proxy)
        local now = os.clock()
        if deadline < now then
            toast.Visible = false
        end
        if not data or not hum or not root then
            return
        end
        directions()
        if hum.Health ~= lastHP then
            lastHP = hum.Health
            M.progress(health, lastHP, hum.MaxHealth, 0.19)
        end
        local target = proxy and proxy:GetAttribute("Health")
        regent.Visible = data.dawn
            and data.dusk
            and target ~= nil
            and (root.Position - Vector3.new(0, 4, -16)).Magnitude <= 31
        if regent.Visible and lastEnemy ~= target then
            lastEnemy = target
            M.progress(boss, target, 180, 0.12)
            title.Text = if target == 0 then "Regent defeated" else "Sunken Regent   " .. target .. " / 180"
        end
        for key, b in actionLabels do
            local remains = b.untilTime - now
            b.word.Text = if remains > 0.05 then string.format("%.1f", remains) else key
        end
        if not open and data.dawn and data.dusk and regent.Visible and target > 0 then
            quest.Text = if proxy:GetAttribute("State") == "wind"
                then "Guard or dash now!"
                else "Strike inside the circle"
        elseif data.dawn and data.dusk then
            quest.Text = objective()
        end
    end
    local function cue(key, delay)
        if actionLabels[key] then
            actionLabels[key].untilTime = os.clock() + delay
        end
    end
    local function destroy()
        for _, sign in markers do
            sign:Destroy()
        end
        resizeLink:Disconnect()
        inputLink:Disconnect()
        if ok then
            img:Destroy()
        end
    end
    return {
        act = act,
        toggle = toggle,
        sync = sync,
        step = step,
        cue = cue,
        destroy = destroy,
        inArena = function()
            return regent.Visible and data and data.dawn and data.dusk
        end,
        isOpen = function()
            return open
        end,
    }
end
return new
