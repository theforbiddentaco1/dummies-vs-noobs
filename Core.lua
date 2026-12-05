if not game:IsLoaded() then
    game.Loaded:Wait()
end

--// Configuration and shared services
CONFIG = {
    WeaponMod = true,
    Hitboxes = true,
    SelfHeal = false,
    KillAura = true,
    MaxRadius = false,
    KillAuraRange = 16,
    KillAuraAngle = 120,
    AutoParry = true,
    MercyYourself = false,
    Kaboom = true,
    HealBeam = true,
    DeathBeam = true,
    AutoQTE = true,
    RegularVisuals = true,
    MechanicalVisuals = true,
    AntiBlind = true,
    AutoPlace = false,
    BolterCoins = true,
    BolterCoinMultiplier = 2,
    AutoRefill = true,
}

Players = game:GetService("Players")
UserInputService = game:GetService("UserInputService")
RunService = game:GetService("RunService")
ReplicatedStorage = game:GetService("ReplicatedStorage")
LocalPlayer = Players.LocalPlayer

-- COLORS is supplied by Theme.lua (loaded before Core.lua).
COLORS = THEME.Colors

WeaponModEnabled = CONFIG.WeaponMod
HitboxesEnabled = CONFIG.Hitboxes
SelfHealEnabled = CONFIG.SelfHeal
KillAuraEnabled = CONFIG.KillAura
KillAuraAngle = CONFIG.KillAuraAngle
MaxRadiusEnabled = CONFIG.MaxRadius
KillAuraRange = CONFIG.KillAuraRange
AutoParryEnabled = CONFIG.AutoParry
setMagneticGrenadeTracking = nil
MercyYourselfEnabled = CONFIG.MercyYourself
KaboomEnabled = CONFIG.Kaboom
HealBeamEnabled = CONFIG.HealBeam
DeathBeamEnabled = CONFIG.DeathBeam
AutoQTEEnabled = CONFIG.AutoQTE
RegularVisualsEnabled = CONFIG.RegularVisuals
MechanicalVisualsEnabled = CONFIG.MechanicalVisuals
AntiBlindEnabled = CONFIG.AntiBlind
AutoPlaceEnabled = CONFIG.AutoPlace
BolterCoinsEnabled = CONFIG.BolterCoins
AutoRefillEnabled = CONFIG.AutoRefill
BolterCoinMultiplier = CONFIG.BolterCoinMultiplier

isMercyProcessing = false
mercyAttributeConnection = nil
isHoldingH = false
isHoldingJ = false
HealBeamVisual = nil
BeamVisual = nil

DeathBeamRange = 62.5
deathAuraTools = { "Shovel", "Overcharger", "Rallying Cry", "Machete", "Torqueblade", "Handaxes", "Stealth Knife" }
DEATH_TICK_RATE = 0.1

SNIPER_PARRY_OFFSET = 0.1
DIFFICULTY_TIERS = {
    { Min = 2.0,  Max = math.huge, Delay = 0.75 },
    { Min = 1.5,  Max = 2.0,       Delay = 0.90 },
    { Min = 1.2,  Max = 1.5,       Delay = 1.10 },
    { Min = 1.0,  Max = 1.2,       Delay = 1.40 },
    { Min = 0.75, Max = 1.0,       Delay = 1.50 },
}
DEFAULT_DELAY = 1.5

DifficultyRatioValue = ReplicatedStorage:WaitForChild("Values"):WaitForChild("DifficultyRatio")
trackedTanks = {}
trackedEnemies = {} 
trackedBeacons = {}
assignedSoundOwners = {}
latestWarningId = 0

ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name, ScreenGui.ResetOnSpawn, ScreenGui.ZIndexBehavior = "CustomModGui", false, Enum.ZIndexBehavior.Sibling

function parentGui(gui)
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
        gui.Parent = game:GetService("CoreGui")
    else
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

pcall(function()
    parentGui(ScreenGui)
end)

IndicatorGui = Instance.new("ScreenGui")
IndicatorGui.Name, IndicatorGui.ResetOnSpawn, IndicatorGui.ZIndexBehavior = "HealIndicatorGui", false, Enum.ZIndexBehavior.Sibling
pcall(function()
    parentGui(IndicatorGui)
end)

Dot = Instance.new("Frame")
Dot.Name, Dot.Size, Dot.AnchorPoint, Dot.BackgroundColor3, Dot.Visible, Dot.Parent = "CursorDot", THEME.Indicator.Size, Vector2.new(0.5, 0.5), COLORS.Indicator, false, IndicatorGui
DotCorner = Instance.new("UICorner")
DotCorner.CornerRadius, DotCorner.Parent = THEME.Indicator.CornerRadius, Dot

MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = THEME.Window.AnchorPoint or Vector2.new(0.5, 0.5)
MainFrame.Size = THEME.Window.Size
MainFrame.Position = THEME.Window.Position
MainFrame.BackgroundColor3 = COLORS.Background
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = false
MainFrame.Parent = ScreenGui
local windowConstraint = Instance.new("UISizeConstraint")
windowConstraint.MinSize = THEME.Window.MinimumSize or Vector2.new(420, 340)
windowConstraint.Parent = MainFrame
applyThemeStyle(MainFrame, "Window")
MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, THEME.Window.CornerRadius)
MainCorner.Parent = MainFrame
MainStroke = Instance.new("UIStroke")
MainStroke.Color = COLORS.ActiveOutline
MainStroke.Thickness = THEME.Window.OutlineThickness
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

-- Top navigation; tabs sit just above the content panel like the supplied reference.
TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.BackgroundTransparency = 1
TabBar.Position = UDim2.new(0, THEME.Tabs.Left, 0, THEME.Tabs.Top)
TabBar.Size = UDim2.new(1, -70, 0, THEME.Tabs.Height)
TabBar.ZIndex = 3
TabBar.Parent = MainFrame

TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, THEME.Tabs.Gap)
TabLayout.Parent = TabBar

Container = Instance.new("Frame")
Container.Name = "Container"
Container.Size = THEME.Content.Size
Container.Position = THEME.Content.Position
Container.BackgroundColor3 = COLORS.Background
Container.BorderSizePixel = 0
Container.ClipsDescendants = true
Container.Parent = MainFrame
applyThemeStyle(Container, "Window")
ContainerCorner = Instance.new("UICorner")
ContainerCorner.CornerRadius = UDim.new(0, 5)
ContainerCorner.Parent = Container
ContainerStroke = Instance.new("UIStroke")
ContainerStroke.Color = COLORS.ActiveOutline
ContainerStroke.Thickness = 1
ContainerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ContainerStroke.Parent = Container

CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.AnchorPoint = Vector2.new(1, 0)
CloseButton.Size = THEME.CloseButton.Size
CloseButton.Position = UDim2.new(1, THEME.CloseButton.Offset.X, 0, THEME.CloseButton.Offset.Y)
CloseButton.BackgroundColor3 = COLORS.TabButton
CloseButton.BackgroundTransparency = 0.12
CloseButton.BorderSizePixel = 0
CloseButton.Text = "X"
CloseButton.TextColor3 = COLORS.White
CloseButton.TextSize = 18
CloseButton.FontFace = THEME.Typography.BoldFontFace
CloseButton.ZIndex = 5
CloseButton.Parent = MainFrame
applyThemeText(CloseButton)
CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, THEME.CloseButton.CornerRadius)
CloseCorner.Parent = CloseButton
CloseStroke = Instance.new("UIStroke")
CloseStroke.Color = COLORS.ActiveOutline
CloseStroke.Thickness = 1
CloseStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
CloseStroke.Parent = CloseButton
CloseButton.MouseButton1Click:Connect(function() MainFrame.Visible = false end)

-- Existing feature controls are regrouped into three pages.
tabs, tabFrames, tabButtons = {"General", "Fixes", "Shop", "Utilities"}, {}, {}

function switchTab(tabName)
    for name, frame in pairs(tabFrames) do frame.Visible = (name == tabName) end
    for name, btn in pairs(tabButtons) do
        local active = (name == tabName)
        btn.BackgroundColor3 = active and COLORS.Purple or COLORS.TabButton
        btn.TextColor3 = COLORS.White
        local stroke = btn:FindFirstChild("TabStroke")
        if stroke then
            stroke.Color = active and COLORS.Purple or COLORS.ActiveOutline
            stroke.Thickness = active and 1.5 or 1
        end
    end
end

for i, name in ipairs(tabs) do
    local TabBtn = Instance.new("TextButton")
    TabBtn.Name = name .. "Tab"
    TabBtn.Size = UDim2.new(0, THEME.Tabs.Width, 1, 0)
    TabBtn.BackgroundColor3 = COLORS.TabButton
    TabBtn.BackgroundTransparency = THEME.Transparency.Tab
    TabBtn.BorderSizePixel = 0
    TabBtn.Text = name
    TabBtn.TextColor3 = COLORS.White
    TabBtn.FontFace = THEME.Typography.TabFontFace
    TabBtn.TextSize = THEME.Typography.TabTextSize
    TabBtn.LayoutOrder = i
    TabBtn.ZIndex = 4
    TabBtn.Parent = TabBar
    applyThemeText(TabBtn)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, THEME.Tabs.CornerRadius)
    corner.Parent = TabBtn
    local stroke = Instance.new("UIStroke")
    stroke.Name = "TabStroke"
    stroke.Color = COLORS.ActiveOutline
    stroke.Thickness = 1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = TabBtn

    local PageFrame = Instance.new("ScrollingFrame")
    PageFrame.Name = name .. "Page"
    PageFrame.Size = UDim2.new(1, 0, 1, 0)
    PageFrame.BackgroundTransparency = 1
    PageFrame.BorderSizePixel = 0
    PageFrame.ScrollBarThickness = THEME.Pages.ScrollBarThickness
    PageFrame.ScrollBarImageColor3 = COLORS.Accent
    PageFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    PageFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    PageFrame.ScrollingDirection = Enum.ScrollingDirection.Y
    PageFrame.ClipsDescendants = true
    PageFrame.Visible = false
    PageFrame.Parent = Container
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 9)
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingBottom = UDim.new(0, 8)
    padding.Parent = PageFrame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, THEME.Pages.ItemGap)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = PageFrame

    tabFrames[name], tabButtons[name] = PageFrame, TabBtn
    TabBtn.MouseButton1Click:Connect(function() switchTab(name) end)
end
switchTab("General")

function createSectionHeader(parentPage, title)
    local section = Instance.new("Frame")
    section.Name = title:gsub("%W", "") .. "Section"
    section.Size = UDim2.new(1, -8, 0, THEME.Sections.Height)
    section.BackgroundTransparency = 1
    section.BorderSizePixel = 0
    section.LayoutOrder = -100
    section.Parent = parentPage

    local label = Instance.new("TextLabel")
    label.Name = "SectionTitle"
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 1, 0)
    label.Text = title
    label.TextColor3 = COLORS.White
    label.TextSize = THEME.Sections.TextSize
    label.FontFace = THEME.Typography.SectionFontFace
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Parent = section
    applyThemeText(label)

    local divider = Instance.new("Frame")
    divider.Name = "Divider"
    divider.AnchorPoint = Vector2.new(0, 1)
    divider.Position = UDim2.new(0, 0, 1, -1)
    divider.Size = UDim2.new(1, 0, 0, THEME.Sections.DividerThickness)
    divider.BackgroundColor3 = COLORS.ActiveOutline
    divider.BackgroundTransparency = 0.15
    divider.BorderSizePixel = 0
    divider.Parent = section
    return section
end

updateSelfHealUI, destroyVisualizer = nil, nil
adjustHitboxesAndHead, resizeButterzone = nil, nil

-- Defaults needed by feature loops before the GUI controls are created.
SelfHealAllEnabled = true
DeathBeamAllEnabled = false
setAntiBlind = nil
