--!strict
-- One session controller. Views are native authored children of StarterGui.SunfinGui.
local players = game:GetService("Players")
local player = players.LocalPlayer
local ui = game:GetService("ReplicatedStorage"):WaitForChild("Sunfin", 10)
local pg = player:WaitForChild("PlayerGui", 10)
assert(ui and pg, "Client dependencies missing")
local screen = pg:WaitForChild("SunfinGui", 10)
assert(screen and screen:IsA("ScreenGui"), "Missing screen")
local function module(name: string): any
    local child = ui:WaitForChild(name, 6)
    assert(child and child:IsA("ModuleScript"), name)
    return require(child)
end
local root: any = screen:WaitForChild("Root", 5)
assert(root and not root:GetAttribute("Bound"), "Missing or duplicate Sunfin mount")
local cleanup = module("ConnectionCleanup")
local button = module("ButtonAnimator")
local transition = module("PanelAnimator")
local focus = module("ModalController")
local preload = module("AssetPreloader")
local layout = module("ResponsiveLayout")
local registry = module("IconRegistry")
local theme = module("Theme")
local channel = ui:WaitForChild("Request", 6)
assert(channel and channel:IsA("RemoteEvent"))
local gui = game:GetService("GuiService")
local scope = cleanup(screen)
root:SetAttribute("Bound", true)
scope.add(function()
    root:SetAttribute("Bound", nil)
end)
local overlay = root.Overlay
local panel = overlay.Panel
local sheet = panel.Sheet
local head = sheet.Header
local cards = sheet.Cards
local keys = { "Board", "Duck", "Mask" }
local reduced = false
local function reduce(): boolean
    return reduced
end
local showStatus, unbindStatus = module("NotificationController")(sheet.Status, reduce)
scope.add(unbindStatus)
local setOpen, unbindPanel = transition(panel, reduce)
scope.add(unbindPanel)
local refreshers = {}
for _, b in root:GetDescendants() do
    if b:IsA("GuiButton") then
        local dispose, refresh = button(b, b.Face.Motion, reduce)
        table.insert(refreshers, refresh)
        scope.add(dispose)
    end
end
local mode = ""
local exploring = false
local pending = 0
local serial = 0
local coins = 0
local bag: { [string]: boolean } = {}
local pin = ""
local prices: { [string]: number } = {}
local loaded = false
local message = "Loading gear…"
local failure = false
local function render()
    local cash = if loaded then tostring(coins) else "…"
    root.Wallet.Balance.Text = cash
    head.Cash.Amount.Text = cash
    root.Wallet.Pinned.Visible = pin ~= ""
    if pin ~= "" then
        registry.apply(root.Wallet.Pinned, pin)
    end
    local inventory = mode == "Pack"
    local settings = mode == "Settings"
    if mode ~= "" then
        registry.apply(head.Icon, mode)
    end
    head.Heading.Text = if settings then "Settings" elseif inventory then "My Bag" else "Surf Shop"
    cards.Visible = not settings
    sheet.Options.Visible = settings
    head.Cash.Visible = not settings
    sheet.Options.Motion.Face.Caption.Text = if reduced then "Reduce motion: On" else "Reduce motion: Off"
    local caption = if settings then "Your device preference also applies." else message
    local tone = if settings
        then theme.MutedTextColor
        elseif failure then Color3.fromRGB(163, 52, 42)
        else Color3.fromRGB(16, 99, 92)
    showStatus(caption, tone, not settings and (failure or pin ~= "" or message == "Saved to your bag!"))
    for _, key in keys do
        local card = cards[key]
        local b = card.Action
        local owned = bag[key] == true
        local disabled = if inventory then not owned or pin == key else owned
        b.Interactable = loaded and pending == 0 and not disabled
        b.Selectable = b.Interactable
        b.Face.Caption.Text = if pending ~= 0
            then "Wait…"
            elseif not loaded then "Offline"
            elseif inventory then (if not owned
                then "Locked"
                elseif pin == key then "Pinned"
                else "Pin to HUD")
            elseif owned then "Owned"
            else "Buy  ·  " .. tostring(prices[key])
        b.Face.Surface.BackgroundColor3 = if b.Interactable
            then theme.SuccessColor
            else Color3.fromRGB(211, 228, 224)
        card.Well.Art.ImageTransparency = if inventory and not owned then 0.55 else 0
    end
end
local function resize()
    local size = root.AbsoluteSize
    if size.X < 1 or size.Y < 1 then
        return
    end
    local large = gui.PreferredTextSize ~= Enum.PreferredTextSize.Medium
    local m = layout(size.X, size.Y, large)
    local stack = m.stacked
    local zoom = math.max(0.82, m.scale)
    panel.Size = UDim2.fromOffset(m.width, m.height)
    panel.Zoom.Scale = zoom
    overlay.CanvasSize = UDim2.fromOffset(math.max(size.X, m.width * zoom), math.max(size.Y, m.height * zoom))
    overlay.ScrollingEnabled = m.useScroll
    overlay.CanvasPosition = Vector2.zero
    local w = m.width - 62
    head.Heading.Size = UDim2.fromOffset(if stack then 129 else 312, 60)
    head.Heading.TextSize = if stack then 22 else 36
    head.Heading.Position = UDim2.fromOffset(if stack then 61 else 89, 0)
    head.Icon.Size = UDim2.fromOffset(if stack then 51 else 70, if stack then 51 else 70)
    head.Icon.Position = UDim2.fromOffset(if stack then 7 else 14, if stack then 4 else -2)
    head.Cash.Position = UDim2.new(1, if stack then -155 else -198, 0, 12)
    head.Cash.Size = UDim2.fromOffset(if stack then 80 else 112, 38)
    head.Cash.Amount.Size = UDim2.fromOffset(if stack then 42 else 66, 38)
    head.Cash.Amount.TextSize = if stack then 17 else 22
    cards.Size = UDim2.fromOffset(w, if stack then 356 else 230)
    cards.Layout.FillDirection = if stack then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
    cards.Layout.Padding = UDim.new(0, m.gap)
    sheet.Options.Size = cards.Size
    sheet.Options.Help.Size = UDim2.new(1, 0, 0, 85)
    sheet.Options.Help.Position = UDim2.new(0, 0, 0.5, -105)
    sheet.Status.TextSize = if stack then 14 else 17
    for _, key in keys do
        local card = cards[key]
        card.Size = UDim2.fromOffset(if stack then w else m.cardWidth, m.cardHeight)
        card.Well.Size = if stack then UDim2.fromOffset(104, 98) else UDim2.fromOffset(180, 118)
        card.Well.Art.Size = if stack then UDim2.fromOffset(92, 92) else UDim2.fromOffset(112, 112)
        card.Title.Size = UDim2.fromOffset(194, 39)
        card.Title.Position = if stack then UDim2.fromOffset(115, 7) else UDim2.fromOffset(0, 126)
        card.Action.Position = if stack then UDim2.fromOffset(127, 48) else UDim2.fromOffset(12, 164)
    end
    local short = size.Y < 460
    local portrait = size.Y > size.X and size.X < 600
    root.Hero.Zoom.Scale = math.min(1.25, (size.X - 16) / 510, math.max(0.55, (size.Y - 90) / 362))
    root.Hero.Position = UDim2.fromScale(0.5, if portrait then 0.36 elseif short then 0.40 else 0.42)
    root.Dock.Zoom.Scale = math.min(1.12, (size.X - 12) / 542, if short then 0.85 else 1.12)
    root.Dock.Position = UDim2.new(
        0.5,
        0,
        1,
        if portrait then -math.min(158, math.floor(size.Y * 0.23)) elseif short then -5 else -18
    )
    root.Wallet.Pinned.Position = if size.X < 410 then UDim2.fromOffset(84, 60) else UDim2.fromOffset(-71, -3)
    root.Wallet.Position = UDim2.new(1, -14, 0, if short then 5 else 14)
end
local function camera()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    if exploring then
        cam.CameraType = Enum.CameraType.Custom
        cam.FieldOfView = 70
        local rig = player.Character
        local human = if rig then rig:FindFirstChildOfClass("Humanoid") else nil
        if human then
            cam.CameraSubject = human
        end
    else
        cam.CameraType = Enum.CameraType.Scriptable
        cam.FieldOfView = 48
        cam.CFrame = CFrame.lookAt(Vector3.new(0, 11, 39), Vector3.new(0, 3, -5))
    end
end
local cameraLink: RBXScriptConnection? = nil
local function detachCamera()
    if cameraLink then
        cameraLink:Disconnect()
        cameraLink = nil
    end
end
local function bindCamera()
    detachCamera()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    cameraLink = cam:GetPropertyChangedSignal("CameraType"):Connect(function()
        if
            scope.alive()
            and not exploring
            and cam == workspace.CurrentCamera
            and cam.CameraType ~= Enum.CameraType.Scriptable
        then
            camera()
        end
    end)
    camera()
end
scope.watch(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
scope.add(function()
    detachCamera()
    if not exploring then
        exploring = true
        camera()
    end
end)
local function background()
    local idle = mode == ""
    root.Hero.Visible = idle and not exploring
    root.Home.Visible = idle and exploring
    root.Wallet.Visible = idle
    root.Dock.Visible = idle
end
local modal, unbindModal
local function close()
    if mode == "" then
        return
    end
    mode = ""
    root:SetAttribute("Page", mode)
    panel.Interactable = false
    background()
    modal(false)
    setOpen(false)
end
modal, unbindModal = focus(panel, head.Close, close)
scope.add(unbindModal)
scope.watch(panel:GetPropertyChangedSignal("Visible"):Connect(function()
    overlay.Visible = panel.Visible
end))
local function send(op: string, key: string)
    if pending ~= 0 then
        return
    end
    serial += 1
    local token = serial
    pending = token
    failure = false
    message = if op == "read" then "Loading gear…" else "Checking with the shop…"
    render()
    channel:FireServer(token, op, key)
    task.delay(5, function()
        if scope.alive() and pending == token then
            pending = 0
            loaded = false
            failure = true
            message = "No reply. Reopen to refresh."
            render()
        end
    end)
end
local function open(key: string)
    if mode ~= "" then
        return
    end
    mode = key
    root:SetAttribute("Page", mode)
    if loaded and pending == 0 then
        failure = false
        message = if key == "Shop"
            then "Pick a souvenir for your bag."
            elseif next(bag) == nil then "Bag empty. Find a souvenir in the shop."
            else "Pin a favorite to your HUD."
    elseif not loaded and pending == 0 then
        send("read", "")
    end
    render()
    overlay.Visible = true
    panel.Interactable = true
    resize()
    setOpen(true)
    modal(true)
    background()
end
local messages = {
    ready = "Pick a souvenir for your bag.",
    bought = "Saved to your bag!",
    pinned = "Pinned to your HUD!",
    funds = "Not enough coins. Pick a cheaper item.",
    invalid = "Request rejected. Nothing changed.",
    owned = "Already in your bag.",
}
scope.watch(channel.OnClientEvent:Connect(function(token, code, balance, owned, choice, catalog)
    if pending == 0 or token ~= pending then
        return
    end
    pending = 0
    coins, bag, pin, prices = balance, owned, choice, catalog
    loaded = true
    message = messages[code] or "Please refresh."
    if code == "ready" and mode == "Pack" and next(bag) == nil then
        message = "Bag empty. Find a souvenir in the shop."
    end
    failure = code == "funds" or code == "invalid"
    render()
end))
for _, key in keys do
    scope.watch(cards[key].Action.Activated:Connect(function()
        if
            pending == 0
            and loaded
            and (mode == "Shop" or mode == "Pack")
            and cards[key].Action.Interactable
        then
            send(if mode == "Shop" then "buy" else "pin", key)
        end
    end))
end
for _, key in { "Shop", "Pack", "Settings" } do
    scope.watch(root.Dock[key].Activated:Connect(function()
        open(key)
    end))
end
scope.watch(head.Close.Activated:Connect(close))
scope.watch(sheet.Options.Motion.Activated:Connect(function()
    reduced = not reduced
    for _, refresh in refreshers do
        refresh()
    end
    setOpen(true, true)
    render()
end))
scope.watch(root.Hero.Play.Activated:Connect(function()
    exploring = true
    camera()
    background()
end))
scope.watch(root.Home.Activated:Connect(function()
    exploring = false
    camera()
    background()
end))
scope.watch(player.CharacterAdded:Connect(function()
    task.defer(function()
        if scope.alive() then
            camera()
        end
    end)
end))
scope.watch(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize))
scope.watch(gui:GetPropertyChangedSignal("PreferredTextSize"):Connect(resize))
local function contrast()
    overlay.BackgroundColor3 = theme.SurfaceColor
    overlay.BackgroundTransparency = 0.91 * gui.PreferredTransparency
end
scope.watch(gui:GetPropertyChangedSignal("PreferredTransparency"):Connect(contrast))
scope.add(preload({ root.Hero.Logo.Island, root.Hero.Play.Face.Surface.Studs }, 3, function(result)
    for _, state in result do
        if state ~= "Success" then
            root:SetAttribute("ArtFallback", true)
            break
        end
    end
end))
contrast()
resize()
bindCamera()
background()
send("read", "")
