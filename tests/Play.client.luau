-- Bundle, then run once in a Studio Play Client with normal motion enabled.
local pg = game:GetService("Players").LocalPlayer.PlayerGui
local gui = Instance.new("ScreenGui")
gui.Name = "GuiDesignScratch"
gui.Parent = pg
local function checkClassic()
    local s = Surface.withStyle({ classic = true })
    local colors = { "D6F780", "A4CD52", "72AD31", "367D0B", "E6FF93" }
    local root = s.box(gui, "StyleTest", 0, 0, 900, 664, 1)
    root.Visible = false
    local button = s.button(root, "Primary", 450, 560, 324, 90, 3)
    local face = s.plate(button, colors)
    assert(button.Heel.Rim.LineJoinMode == Enum.LineJoinMode.Miter and button.Heel.Rim.Thickness == 4)
    assert(not button:FindFirstChildWhichIsA("UICorner", true) and face.Size.Y.Offset == -10)
    assert(face.Studs.TileSize == UDim2.fromOffset(56, 896))
    local title = s.text(button, "Title", "Evrimleş", 0, 0, 324, 84, 36, 6)
    assert(title.FontFace.Weight == Enum.FontWeight.Heavy and title.Rim.Thickness > 3.5)
    assert(title.Rim.LineJoinMode == Enum.LineJoinMode.Round)
    local bar = s.well(root, "Track", 54, 416, 792, 50, 2)
    assert(bar.Lining.Rim.LineJoinMode == Enum.LineJoinMode.Miter)
    local tall = s.box(root, "Tall", 40, 100, 320, 300, 2)
    assert(not s.plate(tall, colors):FindFirstChild("Studs"))
    local plain = Surface.withStyle({ classic = true, studs = false, font = Enum.Font.BuilderSansBold })
    local badge = plain.badge(root, "Count", 80, 60, 112, 48, colors, "10", 24, 4)
    assert(not badge.Face:FindFirstChild("Studs") and not badge.Heel:FindFirstChild("Round"))
    assert(badge.Value.Font == Enum.Font.BuilderSansBold)
    local hints = 0
    local unbind = Motion.bind(button, function() end, {
        rest = function()
            return 0.85
        end,
        hint = function(visible)
            if not visible then
                hints += 1
            end
        end,
    })
    button.Press.Scale = 0.5
    button.Interactable = false
    task.wait(0.35)
    assert(math.abs(button.Press.Scale - 0.85) < 0.001, "disabled scale")
    button.Press.Scale = 0.75
    unbind()
    unbind()
    assert(hints == 2 and math.abs(button.Press.Scale - 0.85) < 0.001, "binding cleanup")
    root:Destroy()
end
local function check()
    checkClassic()
    local s = Surface
    local host = s.box(gui, "Sample", 0, 0, 520, 400, 2)
    local amount = s.text(host, "Value", "0", 0, 0, 120, 40, 30, 3)
    local update = Motion.counter(amount, 0)
    local completed = 0
    local function count()
        completed += 1
    end
    update(99, count)
    update(51, count)
    local wallet = s.scale(amount, "Bounce", 0.67)
    Motion.pop(wallet, 0.86, 0.24, 0.67)
    local plate = s.box(host, "Material", 10, 150, 110, 60, 4)
    local colors = { "EEEEEE", "BBBBBB", "AAAAAA", "444444", "FAFAFA" }
    assert(not s.plate(plate, colors, 12, 5):FindFirstChild("Studs"))
    local other = s.withStyle({ ink = "694637", font = Enum.Font.Gotham })
    local trial = other.text(host, "Style", "Sample", 0, 0, 100, 32, 18, 2)
    assert(trial.Font == Enum.Font.Gotham and trial.Font ~= amount.Font)
    local banner = s.box(host, "Banner", 280, 22, 220, 54, 4)
    local face = s.plate(banner, colors, 14, 5, false)
    local grain = s.stripStuds(face, 12, 18, 0.68)
    assert(grain.TileSize == UDim2.fromOffset(36, 576) and grain.ImageRectSize == Vector2.zero)
    local effects = s.box(host, "Effects", 0, 0, 520, 400, 7)
    local uri = "rbxasset://textures/studs.dds"
    local icon = s.icon(host, "Sample", uri, 50, 80, 60, 60, 5)
    local star = s.icon(host, "Target", uri, 415, 100, 50, 50, 4)
    local slot = s.box(host, "Slot", 175, 42, 95, 95, 4)
    s.squareStuds(slot)
    local p = s.icon(
        slot,
        "Crop",
        { image = uri, offset = Vector2.new(0, 32), size = Vector2.new(32, 32) },
        47,
        47,
        76,
        76,
        4
    )
    assert(p.ImageRectOffset == Vector2.new(0, 32))
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.fromOffset(450, 150)
    scroll.Position = UDim2.fromOffset(0, 225)
    scroll.CanvasSize = UDim2.fromOffset(0, 410)
    scroll.Parent = host
    local page = s.box(scroll, "Page", 6, 5, 400, 380, 2)
    local flip = Effects.pager(scroll, page, Motion)
    task.wait()
    scroll.CanvasPosition = Vector2.new(0, 83)
    flip(1, 1, function()
        page:SetAttribute("Selected", 1)
    end)
    task.wait(0.06)
    flip(-1, 1, function()
        page:SetAttribute("Selected", 2)
    end)
    local extent = Vector2.new(520, 400)
    local stale = false
    local stop = Effects.arc(effects, extent, icon, star, 0.32, 95, 92, 54, function()
        stale = true
    end)
    stop()
    Effects.arc(effects, extent, icon, star, 0.32, 95, 92, 54, count)
    Effects.arc(effects, extent, slot, star, 0.32, 95, 92, 54, count, function(layer)
        local group = Instance.new("CanvasGroup")
        group.Parent = layer
        return group
    end)
    Effects.reward(effects, extent, icon, star, false)
    local sources = { icon, p, star }
    local interrupted = Effects.merge(effects, extent, sources, amount, function()
        stale = true
    end)
    task.wait(0.04)
    interrupted()
    local merged = 0
    Effects.merge(effects, extent, sources, amount, function()
        merged += 1
        Effects.ring(effects, extent, amount)
    end)
    local bar = s.box(host, "Fill", 0, 0, 20, 10, 9)
    Motion.progress(bar, 100, 0, 0)
    assert(bar.Size.X.Scale == 0)
    Motion.progress(bar, 90, 100, 0.44, function()
        stale = true
    end)
    Motion.progress(bar, 40, 100, 0.25)
    local enter = s.scale(bar, "Enter", 0.8)
    local stop = Motion.stagger({ enter })
    stop()
    assert(math.abs(enter.Scale - 0.8) < 0.001)
    Motion.stagger({ enter })
    task.wait(1.55)
    assert(math.abs(enter.Scale - 0.8) < 0.001 and math.abs(bar.Size.X.Scale - 0.4) < 0.001)
    assert(merged == 1, "merge callback count")
    assert(not stale and completed == 3, "cancelled callbacks leaked")
    assert(math.abs(wallet.Scale - 0.67) < 0.001, "wrong rest scale")
    assert(amount.Text == "51" and #effects:GetChildren() == 0, "counter or cleanup")
    assert(page:GetAttribute("Selected") == 2 and page.Position == UDim2.fromOffset(6, 5), "newest page lost")
    assert(not scroll:FindFirstChild("Previous") and scroll.CanvasPosition.Y == 0, "orphan or offset")
    return "PASS classic style, progress, stagger, counter, cancellation, atlas, flight, merge, ring, scatter, interrupted pager"
end
local ok, message = pcall(check)
gui:Destroy()
assert(ok, message)
return message
