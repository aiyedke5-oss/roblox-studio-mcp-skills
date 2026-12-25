--!strict
-- Shared style tokens. The authoring pass bakes static properties into native instances.
local rgb = Color3.fromRGB
return table.freeze({
    PrimaryColor = rgb(17, 181, 188),
    SecondaryColor = rgb(50, 125, 202),
    AccentColor = rgb(255, 201, 66),
    SurfaceColor = rgb(255, 250, 228),
    TextColor = rgb(15, 58, 83),
    MutedTextColor = rgb(56, 90, 106),
    SuccessColor = rgb(130, 229, 96),
    WarningColor = rgb(255, 183, 55),
    ErrorColor = rgb(255, 116, 99),
    SpacingScale = table.freeze({ 4, 8, 12, 16, 24, 32 }),
    CornerRadius = 16,
    StrokeThickness = 3,
    FontFamily = Enum.Font.FredokaOne,
    BodyFont = Enum.Font.GothamBold,
    FontSizeScale = table.freeze({ 14, 16, 19, 24, 32, 48 }),
    AnimationDuration = table.freeze({ Press = 0.085, Hover = 0.14, Panel = 0.22, Reward = 0.36 }),
})
