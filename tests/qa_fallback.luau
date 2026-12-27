-- Test only on the local Play client. Pass in Interface with the atlas call locally forced to fail.
local test = Instance.new("ScreenGui")
test.Name = "FallbackCheck"
test.Parent = game.Players.LocalPlayer.PlayerGui
local ui
local ok, report = pcall(function()
    ui = build(test, function()
        error("test sent unexpected intent")
    end)
    ui.sync(
        1,
        0,
        { revision = 2, equipped = "Tide", level = 1, xp = 0, coins = 12, day = 0, pearls = 0, temper = 0 },
        ""
    )
    ui.sync(
        1,
        0,
        { revision = 1, equipped = "Tide", level = 1, xp = 0, coins = 9, day = 0, pearls = 0, temper = 0 },
        ""
    )
    ui.toggle()
    task.wait(0.59)
    local count, clipped = 0, 0
    for _, x in test:GetDescendants() do
        if x.Name == "Fallback" then
            count += 1
            if x.Text == "" or not x.TextFits then
                clipped += 1
            end
        end
    end
    assert(test:GetAttribute("Atlas") == false and ui.isOpen() and count > 0 and clipped == 0)
    assert(test.HUD.Voyage.Vitals.GoldAmount.Text == "12")
    return { count, clipped }
end)
if ui then
    ui.destroy()
end
test:Destroy()
assert(ok, tostring(report))
return report
