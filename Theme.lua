--// Game-inspired UI theme
-- Edit this file to restyle the interface without changing feature modules.
-- Palette is based on the supplied in-game HUD reference.

local FONT_FAMILY = "rbxasset://fonts/families/GothamSSm.json"
local GAME_FONT = Font.new(FONT_FAMILY, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local GAME_FONT_BOLD = Font.new(FONT_FAMILY, Enum.FontWeight.Bold, Enum.FontStyle.Normal)

THEME = {
    Colors = {
        Background = Color3.fromRGB(0, 0, 0),
        Sidebar = Color3.fromRGB(0, 0, 0),
        TabButton = Color3.fromRGB(0, 0, 0),
        Accent = Color3.fromRGB(234, 118, 121), -- requested red: #EA7679
        Purple = Color3.fromRGB(170, 170, 255), -- requested lavender accent
        ToggleOff = Color3.fromRGB(0, 0, 0),
        ToggleOn = Color3.fromRGB(234, 118, 121),
        RowBackground = Color3.fromRGB(0, 0, 0),
        Text = Color3.fromRGB(255, 255, 255),
        ActiveOutline = Color3.fromRGB(0, 0, 0),
        SliderBar = Color3.fromRGB(30, 27, 27),
        SliderFill = Color3.fromRGB(234, 118, 121),
        White = Color3.fromRGB(255, 255, 255),
        Black = Color3.fromRGB(0, 0, 0),
        Indicator = Color3.fromRGB(234, 118, 121),
    },

    Typography = {
        FontFace = GAME_FONT,
        RegularFontFace = GAME_FONT,
        BoldFontFace = GAME_FONT_BOLD,
        TabFontFace = GAME_FONT_BOLD,
        SectionFontFace = GAME_FONT_BOLD,
        BodyFontFace = GAME_FONT,
        ButtonFontFace = GAME_FONT,
        ValueFontFace = GAME_FONT,
        TabTextSize = 14,
        BodyTextSize = 14,
        ButtonTextSize = 12,
        SectionTextSize = 15,
    },

    -- Transparency is Roblox BackgroundTransparency: 0 = opaque, 1 = invisible.
    Transparency = {
        Window = 0.80,
        Sidebar = 1,
        Row = 0.80,
        Tab = 0.80,
        ToggleOn = 0.08,
        ToggleOff = 0.80,
        SliderTrack = 0.80,
        SliderFill = 0.06,
        Active = 0.08,
    },

    Window = {
        Size = UDim2.new(0.30, 0, 0.375, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        MinimumSize = Vector2.new(420, 340),
        CornerRadius = 7,
        OutlineThickness = 1,
    },

    Indicator = {
        Size = UDim2.new(0, 8, 0, 8),
        CornerRadius = UDim.new(1, 0),
    },

    Sidebar = { Width = 0, CornerRadius = 0, TopPadding = 0, ButtonGap = 0 },

    Content = {
        Size = UDim2.new(1, -18, 1, -52),
        Position = UDim2.new(0, 9, 0, 44),
    },

    Tabs = {
        Height = 34,
        Gap = 5,
        Width = 112,
        CornerRadius = 6,
        Top = 7,
        Left = 9,
        StrokeThickness = 1,
    },

    CloseButton = { Size = UDim2.new(0, 28, 0, 28), Offset = Vector2.new(-7, 7), CornerRadius = 5 },

    Sections = { Height = 30, Gap = 10, DividerThickness = 1, TextSize = 15 },

    Pages = {
        ScrollBarThickness = 4,
        ItemGap = 9,
    },

    Controls = {
        RowSize = UDim2.new(1, -8, 0, 34),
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
    -- FontFace is assigned by each control so Regular/Bold hierarchy is preserved.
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
