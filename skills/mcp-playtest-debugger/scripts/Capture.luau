--!strict
-- Wrap in memory and pass existing roots on a single side. No yielding, binding, source reads or edits.
type Options = {
    id: string,
    limit: number?,
    minimum: number?,
    actions: { GuiButton }?,
    labels: { TextLabel }?,
    icons: { ImageLabel | ImageButton }?,
    frames: { number }?,
    mode: string?,
    device: string?,
    build: string?,
}
type Box = { l: number, t: number, r: number, b: number }
type Button = { box: Box, path: string, screen: ScreenGui }

local function rect(n: GuiBase2d, size: Vector2?): Box
    local p = n.AbsolutePosition
    local edge = p + (size or n.AbsoluteSize)
    return { l = p.X, t = p.Y, r = edge.X, b = edge.Y }
end

local function clipped(a: Box, b: Box): Box
    return {
        l = math.max(a.l, b.l),
        t = math.max(a.t, b.t),
        r = math.min(a.r, b.r),
        b = math.min(a.b, b.b),
    }
end

local function inside(a: Box, b: Box): boolean
    return a.l >= b.l - 1 and a.t >= b.t - 1 and a.r <= b.r + 1 and a.b <= b.b + 1
end

local function visible(n: GuiObject): (ScreenGui?, boolean)
    local here: Instance? = n
    local rotated = false
    for _ = 1, 80 do
        if not here then
            return nil, false
        elseif here:IsA("ScreenGui") then
            return if here.Enabled then here else nil, rotated
        elseif here:IsA("GuiObject") then
            if not here.Visible then
                return nil, false
            end
            rotated = rotated or here.Rotation % 360 ~= 0
        end
        here = here.Parent
    end
    error("excessive GUI nesting")
end

local function enabled(button: GuiButton): boolean
    return button.Active and button.Interactable
end

local function bounded(n: number, max: number)
    assert(n >= 1 and n <= max and n % 1 == 0, "invalid scan bounds")
    return n
end

return function(roots: { Instance }, options: Options)
    local run = game:GetService("RunService")
    assert(run:IsStudio() and #roots >= 1 and #roots <= 32)
    assert(#options.id <= 80 and options.id:match("^[%w._-]+$"))
    local limit = bounded(options.limit or 2000, 16000)
    local minimum = bounded(options.minimum or 44, 512)
    local side = if run:IsEdit() then "Edit" elseif run:IsClient() then "Client" else "Server"
    local player = game:GetService("Players").LocalPlayer
    local gui = player and player:FindFirstChildOfClass("PlayerGui")
    local issues: { { code: string, path: string, actual: string } } = {}
    local metrics = {
        scanned = 0,
        screens = 0,
        labels = 0,
        images = 0,
        buttons = 0,
        disabled = 0,
        parts = 0,
        unanchored = 0,
        transparent = 0,
        spawns = 0,
        enabledSpawns = 0,
        emissionRate = 0,
        required = 0,
        minimum = minimum,
    }
    local buttons: { Button } = {}
    local surveyed: { [ScreenGui]: boolean } = {}
    local seen: { [Instance]: string } = {}
    local queue: { Instance } = {}
    local partial = false
    local function flag(code: string, path: string, actual: string)
        if #issues < 48 then
            table.insert(issues, { code = code, path = path, actual = actual })
        else
            partial = true
        end
    end
    local function enqueue(n: Instance, prefix: string)
        if seen[n] then
            return
        end
        if #queue >= limit then
            partial = true
            return
        end
        -- Relative display hints only. The queue ordinal distinguishes duplicate names.
        local name = if n:IsA("Player") then "Player" else n.Name:sub(1, 48):gsub("[^%w _%-]", "_")
        table.insert(queue, n)
        seen[n] = (prefix .. "/" .. name):sub(-145) .. "#" .. #queue
    end
    local function checkButton(n: GuiButton, screen: ScreenGui, rotated: boolean, path: string)
        if not enabled(n) then
            metrics.disabled += 1
            return
        end
        metrics.buttons += 1
        if not surveyed[screen] then
            surveyed[screen] = true
            local inset = screen.ScreenInsets.Name
            if inset == "None" or inset == "DeviceSafeInsets" then
                flag("INSETS", path, inset)
            end
        end
        for _, target in { n.NextSelectionUp, n.NextSelectionDown, n.NextSelectionLeft, n.NextSelectionRight } do
            if
                not target.Selectable
                or not visible(target)
                or (target:IsA("GuiButton") and not enabled(target))
            then
                flag("FOCUS", path, "explicit target unavailable")
                break
            end
        end
        local size = n.AbsoluteSize
        if math.min(size.X, size.Y) < minimum then
            flag("TOUCH", path, string.format("%.1f x %.1f under %d", size.X, size.Y, minimum))
        end
        if rotated then
            flag("ROTATED", path, "nonzero rotation")
            return
        end
        local box = rect(n)
        local visibleBox = clipped(box, rect(screen))
        local parent = n.Parent
        local scrolling, cropped = false, false
        while parent and parent ~= screen do
            if parent:IsA("ScrollingFrame") then
                local window = rect(parent, parent.AbsoluteWindowSize)
                if not scrolling then
                    local start = parent.AbsolutePosition - parent.CanvasPosition
                    local edge = start + parent.AbsoluteCanvasSize
                    if not inside(box, { l = start.X, t = start.Y, r = edge.X, b = edge.Y }) then
                        flag("SCROLL", path, "exceeds canvas")
                    elseif not parent.ScrollingEnabled and not inside(box, window) then
                        flag("SCROLL", path, "disabled scroll outside window")
                    end
                end
                visibleBox = clipped(visibleBox, window)
                scrolling = true
            elseif parent:IsA("GuiObject") and parent.ClipsDescendants then
                local clip = rect(parent)
                cropped = cropped or (not scrolling and not inside(box, clip))
                visibleBox = clipped(visibleBox, clip)
            end
            parent = parent.Parent
        end
        if cropped or (not scrolling and not inside(box, rect(screen))) then
            flag("CLIP", path, if cropped then "ancestor clip" else "screen boundary")
        end
        if visibleBox.r <= visibleBox.l or visibleBox.b <= visibleBox.t then
            return
        end
        if #buttons >= 160 then
            partial = true
            return
        end
        for _, other in buttons do
            local intersection = clipped(visibleBox, other.box)
            if intersection.r - intersection.l > 1 and intersection.b - intersection.t > 1 then
                flag("OVERLAP", path, other.path .. " at display order " .. other.screen.DisplayOrder)
                break
            end
        end
        table.insert(buttons, { box = visibleBox, path = path, screen = screen })
    end
    local function inspect(n: Instance, path: string)
        if n:IsA("BasePart") then
            metrics.parts += 1
            if not n.Anchored then
                metrics.unanchored += 1
            end
            if n.Transparency > 0 and n.Transparency < 1 then
                metrics.transparent += 1
            end
            if n:IsA("SpawnLocation") then
                metrics.spawns += 1
                if n.Enabled then
                    metrics.enabledSpawns += 1
                    if not n.Anchored or not n.CanCollide or not n:IsDescendantOf(workspace) then
                        flag("SPAWN", path, "unanchored, noncollidable or outside Workspace")
                    end
                end
            end
        elseif n:IsA("ParticleEmitter") and n.Enabled then
            metrics.emissionRate += n.Rate
            if n.TimeScale == 0 and n.Rate > 0 then
                flag("FROZEN", path, "positive rate at zero time scale")
            end
        elseif n:IsA("ScreenGui") and n.Enabled then
            if side == "Client" and gui and n:IsDescendantOf(gui) then
                metrics.screens += 1
            else
                flag("UI_CONTEXT", path, "no live PlayerGui on this side")
            end
        elseif n:IsA("GuiObject") and side == "Client" and gui then
            local screen, rotated = visible(n)
            if not screen or not screen:IsDescendantOf(gui) then
                return
            end
            if (n:IsA("TextLabel") or n:IsA("TextButton") or n:IsA("TextBox")) and n.Text ~= "" then
                metrics.labels += 1
                if not n.TextFits then
                    flag("TEXT", path, "TextFits is false")
                end
            end
            if
                (n:IsA("ImageButton") or n:IsA("ImageLabel"))
                and n.ImageTransparency < 1
                and n.Image ~= ""
            then
                metrics.images += 1
                if not n.IsLoaded then
                    flag("IMAGE", path, "image pending")
                end
            end
            if n:IsA("GuiButton") then
                checkButton(n, screen, rotated, path)
            end
        end
    end
    for _, root in roots do
        assert(root:IsDescendantOf(game), "use existing roots in this DataModel")
        enqueue(root, "")
    end
    local scanned = 0
    while scanned < #queue do
        scanned += 1
        local n = queue[scanned]
        local path = seen[n]
        local ok = pcall(function()
            inspect(n, path)
            for _, child in n:GetChildren() do
                enqueue(child, path)
                if #queue == limit and partial then
                    break
                end
            end
        end)
        if not ok then
            partial = true
            flag("UNREADABLE", path, "property or children inaccessible")
        end
    end
    metrics.scanned = scanned
    local function required(n: GuiObject, valid: boolean, code: string)
        metrics.required += 1
        assert(metrics.required <= 160)
        if side ~= "Client" or not gui or not seen[n] then
            flag("UI_CONTEXT", seen[n] or "outside scan", "required check outside client scan")
        elseif not visible(n) or not n:IsDescendantOf(gui) or not valid then
            flag(code, seen[n], "required element unavailable")
        end
    end
    for _, n in options.actions or {} do
        required(n, enabled(n), "ACTION")
    end
    for _, n in options.labels or {} do
        required(n, n.Text:find("%S") ~= nil and n.TextTransparency < 1, "LABEL")
    end
    for _, n in options.icons or {} do
        required(n, n.ImageContent.SourceType.Name ~= "None" and n.ImageTransparency < 1, "ICON")
    end
    local camera = workspace.CurrentCamera
    local view = if side == "Client" and camera then tostring(camera.ViewportSize) else nil
    return {
        schema = 1,
        id = options.id,
        environment = {
            side = side,
            mode = options.mode or "studio",
            studio = version(),
            viewport = view,
            build = options.build,
            device = options.device,
        },
        scan = { metrics = metrics, partial = partial, issues = issues },
        frames = options.frames,
    }
end
