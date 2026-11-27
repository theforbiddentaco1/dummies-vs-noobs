--// Game-inspired UI theme
-- Edit this file to restyle the interface without changing feature modules.
-- Palette is based on the supplied in-game HUD reference.

local FONT_FAMILY = "rbxasset://fonts/families/GothamSSm.json"
local GAME_FONT = Font.new(FONT_FAMILY, Enum.FontWeight.Regular, Enum.FontStyle.Normal)

THEME = {
    Colors = {
        Background = Color3.fromRGB(34, 32, 31),
        Sidebar = Color3.fromRGB(39, 36, 35),
        TabButton = Color3.fromRGB(55, 49, 48),
        Accent = Color3.fromRGB(234, 118, 121), -- requested red: #EA7679
        ToggleOff = Color3.fromRGB(69, 62, 60),
        ToggleOn = Color3.fromRGB(234, 118, 121),
        RowBackground = Color3.fromRGB(49, 44, 43),
        Text = Color3.fromRGB(245, 242, 240),
        ActiveOutline = Color3.fromRGB(20, 18, 18),
        SliderBar = Color3.fromRGB(30, 27, 27),
        SliderFill = Color3.fromRGB(234, 118, 121),
        White = Color3.fromRGB(255, 255, 255),
        Black = Color3.fromRGB(18, 16, 16),
        Indicator = Color3.fromRGB(234, 118, 121),
    },

    Typography = {
        FontFace = GAME_FONT,
        TabFontFace = GAME_FONT,
        BodyFontFace = GAME_FONT,
        ButtonFontFace = GAME_FONT,
        TabTextSize = 14,
        BodyTextSize = 14,
        ButtonTextSize = 12,
    },

    -- Transparency is Roblox BackgroundTransparency: 0 = opaque, 1 = invisible.
    Transparency = {
        Window = 0.16,
        Sidebar = 0.12,
        Row = 0.18,
        Tab = 0.16,
        ToggleOn = 0.08,
        ToggleOff = 0.22,
        SliderTrack = 0.12,
        SliderFill = 0.06,
        Active = 0.08,
        Tab = 0.16,
    },

    Window = {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 59, 57)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(29, 27, 27)),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.12),
                NumberSequenceKeypoint.new(1, 0.28),
            }),
            Rotation = 90,
        },
        Sidebar = {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(61, 54, 52)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 31, 30)),
            }),
            Transparency = NumberSequence.new(0.16),
            Rotation = 90,
        },
        Row = {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(75, 65, 64)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(43, 38, 38)),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.12),
                NumberSequenceKeypoint.new(1, 0.24),
            }),
            Rotation = 90,
        },
        Active = {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 163, 163)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(206, 88, 94)),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.02),
                NumberSequenceKeypoint.new(1, 0.12),
            }),
            Rotation = 90,
        },
        Slider = {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 164, 163)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 91, 96)),
            }),
            Transparency = NumberSequence.new(0.04),
            Rotation = 0,
        },
    },

    Window = {
        Size = UDim2.new(0, 500, 0, 320),
        Position = UDim2.new(0.5, -250, 0.5, -160),
        CornerRadius = 8,
        OutlineThickness = 1.5,
    },

    Indicator = {
        Size = UDim2.new(0, 8, 0, 8),
        CornerRadius = UDim.new(1, 0),
    },

    Sidebar = {
        Width = 130,
        CornerRadius = 8,
        TopPadding = 12,
        ButtonGap = 6,
    },

    Content = {
        Size = UDim2.new(1, -142, 1, -20),
        Position = UDim2.new(0, 136, 0, 12),
    },

    Tabs = {
        Size = UDim2.new(0.9, 0, 0, 32),
        CornerRadius = 6,
    },

    Pages = {
        ScrollBarThickness = 6,
        ItemGap = 9,
    },

    Controls = {
        RowSize = UDim2.new(1, -10, 0, 36),
        RowCornerRadius = 8,
        StrokeThickness = 1.25,
        HorizontalPadding = 12,
        LabelSize = UDim2.new(0.7, 0, 1, 0),
        StatusSize = UDim2.new(0, 40, 0, 16),
        StatusPosition = UDim2.new(1, -50, 0.5, -8),
        StatusCornerRadius = 5,
        RowWithSideButtonSize = UDim2.new(1, -50, 1, 0),
        FullRowSize = UDim2.new(1, 0, 1, 0),
        SideButtonSize = UDim2.new(0, 44, 1, 0),
        SideButtonPosition = UDim2.new(1, -44, 0, 0),
        SideButtonCornerRadius = 4,
    },

    Slider = {
        LabelSize = UDim2.new(0.3, 0, 1, 0),
        TrackSize = UDim2.new(0.7, 0, 0, 11),
        TrackPosition = UDim2.new(0.3, 0, 0.5, -5),
        CornerRadius = 4,
    },
}

-- Text styling is centralized so every label/button gets identical readable text.
function applyThemeText(instance)
    if not instance or not (instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox")) then
        return
    end
    instance.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    instance.TextStrokeTransparency = 0
    instance.TextTransparency = 0
    instance.FontFace = THEME.Typography.BodyFontFace
end

-- Convert visible UI labels to title case while preserving common acronyms.
function titleCaseLabel(value)
    local result = tostring(value):gsub("(%S+)", function(word)
        local lower = string.lower(word)
        if lower == "qte" then return "QTE" end
        if lower == "killaura" then return "KillAura" end
        if lower == "5k" then return "5K" end
        return lower:sub(1, 1):upper() .. lower:sub(2)
    end)
    return result
end

-- Applies flat styles only. No UIGradient instances are created.
function applyThemeStyle(instance, styleName)
    if not instance or not instance:IsA("GuiObject") then return end
    local transparency = THEME.Transparency[styleName]
    if transparency ~= nil then
        instance.BackgroundTransparency = transparency
    end
    local gradient = instance:FindFirstChild("ThemeGradient")
    if gradient then gradient:Destroy() end
end

COLORS = THEME.Colors
