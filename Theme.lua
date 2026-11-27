--// Central UI theme
-- Edit this file to change the overall look and layout of the interface.
-- Theme is loaded before Core.lua and UI.lua by MainLoader.lua.

THEME = {
    Colors = {
        Background = Color3.fromHex("#121212"),
        Sidebar = Color3.fromHex("#1A1A1A"),
        TabButton = Color3.fromHex("#262626"),
        Accent = Color3.fromHex("#5C5C5C"),
        ToggleOff = Color3.fromHex("#333333"),
        ToggleOn = Color3.fromHex("#666666"),
        RowBackground = Color3.fromHex("#1A1A1A"),
        Text = Color3.fromRGB(200, 200, 200),
        ActiveOutline = Color3.fromHex("#404040"),
        SliderBar = Color3.fromHex("#121212"),
        SliderFill = Color3.fromHex("#5C5C5C"),
        White = Color3.fromRGB(255, 255, 255),
        Black = Color3.fromRGB(0, 0, 0),
        Indicator = Color3.fromRGB(46, 204, 113),
    },

    Typography = {
        TabFont = Enum.Font.GothamBold,
        BodyFont = Enum.Font.GothamMedium,
        ButtonFont = Enum.Font.GothamBold,
        TabTextSize = 14,
        BodyTextSize = 14,
        ButtonTextSize = 12,
    },

    Window = {
        Size = UDim2.new(0, 500, 0, 320),
        Position = UDim2.new(0.5, -250, 0.5, -160),
        CornerRadius = 8,
        OutlineThickness = 2,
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
        ItemGap = 6,
    },

    Controls = {
        RowSize = UDim2.new(1, -6, 0, 35),
        RowCornerRadius = 6,
        StrokeThickness = 1,
        HorizontalPadding = 10,

        LabelSize = UDim2.new(0.7, 0, 1, 0),
        StatusSize = UDim2.new(0, 16, 0, 16),
        StatusPosition = UDim2.new(1, -16, 0.5, -8),
        StatusCornerRadius = 4,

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

-- Backwards-compatible alias used by existing feature and UI code.
COLORS = THEME.Colors
