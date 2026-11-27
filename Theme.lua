--// Game-inspired UI theme
-- Edit this file to restyle the interface. No UIGradient objects are used.

local GAME_FONT = Font.new(
    "rbxasset://fonts/families/GothamSSm.json",
    Enum.FontWeight.Regular,
    Enum.FontStyle.Normal
)

THEME = {
    Colors = {
        Black = Color3.fromRGB(0, 0, 0),
        White = Color3.fromRGB(255, 255, 255),
        Red = Color3.fromRGB(234, 118, 121),
        Purple = Color3.fromRGB(170, 170, 255),

        -- Main palette
        Background = Color3.fromRGB(0, 0, 0),
        Sidebar = Color3.fromRGB(0, 0, 0),
        TabButton = Color3.fromRGB(0, 0, 0),
        RowBackground = Color3.fromRGB(0, 0, 0),
        ToggleOff = Color3.fromRGB(0, 0, 0),
        ToggleOn = Color3.fromRGB(170, 170, 255),
        Accent = Color3.fromRGB(234, 118, 121),
        ActiveOutline = Color3.fromRGB(170, 170, 255),
        SliderBar = Color3.fromRGB(0, 0, 0),
        SliderFill = Color3.fromRGB(234, 118, 121),
        Text = Color3.fromRGB(255, 255, 255),
        SecondaryText = Color3.fromRGB(170, 170, 255),
        Indicator = Color3.fromRGB(234, 118, 121),
    },

    Transparency = {
        Background = 0.8,
        Sidebar = 0.8,
        Tab = 0.8,
        Row = 0.8,
        ToggleOff = 0.8,
        ToggleOn = 0.12,
        SliderTrack = 0.72,
        Stroke = 0.22,
    },

    Typography = {
        Font = GAME_FONT,
        TabFont = GAME_FONT,
        BodyFont = GAME_FONT,
        ButtonFont = GAME_FONT,
        TabTextSize = 14,
        BodyTextSize = 14,
        ButtonTextSize = 12,
    },

    Window = {
        Size = UDim2.new(0, 500, 0, 340),
        Position = UDim2.new(0.5, -250, 0.5, -170),
        CornerRadius = 9,
        OutlineThickness = 1.25,
    },

    Indicator = {
        Size = UDim2.new(0, 8, 0, 8),
        CornerRadius = UDim.new(1, 0),
    },

    Sidebar = {
        Width = 130,
        CornerRadius = 9,
        TopPadding = 12,
        ButtonGap = 7,
    },

    Content = {
        Size = UDim2.new(1, -146, 1, -24),
        Position = UDim2.new(0, 140, 0, 12),
    },

    Tabs = {
        Size = UDim2.new(0.9, 0, 0, 32),
        CornerRadius = 6,
    },

    Pages = {
        ScrollBarThickness = 4,
        ItemGap = 7,
    },

    Controls = {
        RowSize = UDim2.new(1, -6, 0, 36),
        RowCornerRadius = 7,
        StrokeThickness = 1,
        HorizontalPadding = 11,

        LabelSize = UDim2.new(0.7, 0, 1, 0),
        StatusSize = UDim2.new(0, 15, 0, 15),
        StatusPosition = UDim2.new(1, -15, 0.5, -7.5),
        StatusCornerRadius = 5,

        RowWithSideButtonSize = UDim2.new(1, -51, 1, 0),
        FullRowSize = UDim2.new(1, 0, 1, 0),
        SideButtonSize = UDim2.new(0, 44, 1, 0),
        SideButtonPosition = UDim2.new(1, -44, 0, 0),
        SideButtonCornerRadius = 6,
    },

    Slider = {
        LabelSize = UDim2.new(0.3, 0, 1, 0),
        TrackSize = UDim2.new(0.7, 0, 0, 10),
        TrackPosition = UDim2.new(0.3, 0, 0.5, -5),
        CornerRadius = 5,
    },
}

-- Backwards-compatible alias used by existing feature and UI code.
COLORS = THEME.Colors
