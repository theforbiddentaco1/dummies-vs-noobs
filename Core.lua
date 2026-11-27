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
MainFrame.Name, MainFrame.Size, MainFrame.Position, MainFrame.BackgroundColor3, MainFrame.BorderSizePixel, MainFrame.ClipsDescendants, MainFrame.Parent = "MainFrame", THEME.Window.Size, THEME.Window.Position, COLORS.Background, 0, false, ScreenGui

applyThemeStyle(MainFrame, "Window")
MainCorner = Instance.new("UICorner"); MainCorner.CornerRadius, MainCorner.Parent = UDim.new(0, THEME.Window.CornerRadius), MainFrame
MainStroke = Instance.new("UIStroke"); MainStroke.Color, MainStroke.Thickness, MainStroke.Parent = COLORS.ActiveOutline, THEME.Window.OutlineThickness, MainFrame

Sidebar = Instance.new("Frame"); Sidebar.Name, Sidebar.Size, Sidebar.Position, Sidebar.BackgroundColor3, Sidebar.BorderSizePixel, Sidebar.Parent = "Sidebar", UDim2.new(0, THEME.Sidebar.Width, 1, 0), UDim2.new(0, 0, 0, 0), COLORS.Sidebar, 0, MainFrame
applyThemeStyle(Sidebar, "Sidebar")
SidebarCorner = Instance.new("UICorner"); SidebarCorner.CornerRadius, SidebarCorner.Parent = UDim.new(0, THEME.Sidebar.CornerRadius), Sidebar

SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding, SidebarLayout.HorizontalAlignment, SidebarLayout.VerticalAlignment, SidebarLayout.SortOrder, SidebarLayout.Parent = UDim.new(0, THEME.Sidebar.ButtonGap), Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top, Enum.SortOrder.LayoutOrder, Sidebar

SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop, SidebarPadding.Parent = UDim.new(0, THEME.Sidebar.TopPadding), Sidebar

Container = Instance.new("Frame")
Container.Name, Container.Size, Container.Position, Container.BackgroundTransparency, Container.Parent = "Container", THEME.Content.Size, THEME.Content.Position, 1, MainFrame

tabs, tabFrames, tabButtons = {"mods", "[ + ]", "toggles", "visual"}, {}, {}

function switchTab(tabName)
    for name, frame in pairs(tabFrames) do frame.Visible = (name == tabName) end
    for name, btn in pairs(tabButtons) do
        if name == tabName then
            btn.BackgroundColor3 = COLORS.ToggleOn
            btn.TextColor3 = COLORS.White
        else
            btn.BackgroundColor3 = COLORS.TabButton
            btn.TextColor3 = COLORS.Text
        end
    end
end

for i, name in ipairs(tabs) do
    local TabBtn = Instance.new("TextButton")
    TabBtn.Name, TabBtn.Size, TabBtn.BackgroundColor3, TabBtn.BorderSizePixel, TabBtn.Text, TabBtn.TextColor3, TabBtn.FontFace, TabBtn.TextSize, TabBtn.LayoutOrder, TabBtn.Parent = name .. "Tab", THEME.Tabs.Size, COLORS.TabButton, 0, titleCaseLabel(name), COLORS.Text, THEME.Typography.TabFontFace, THEME.Typography.TabTextSize, i, Sidebar
    applyThemeText(TabBtn)
    
    applyThemeStyle(TabBtn, "Tab")
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius, BtnCorner.Parent = UDim.new(0, THEME.Tabs.CornerRadius), TabBtn
    
    local PageFrame = Instance.new("ScrollingFrame")
    PageFrame.Name = name .. "Page"
    PageFrame.Size = UDim2.new(1, 0, 1, 0)
    PageFrame.BackgroundTransparency = 1
    PageFrame.ScrollBarThickness = THEME.Pages.ScrollBarThickness
    PageFrame.ScrollBarImageColor3 = COLORS.Accent
    PageFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    PageFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    PageFrame.Visible = false
    PageFrame.Parent = Container
    -- Inset content so each row's UIStroke stays fully inside the scroll viewport.
    local PagePadding = Instance.new("UIPadding")
    PagePadding.PaddingLeft = UDim.new(0, 3)
    PagePadding.PaddingRight = UDim.new(0, 5)
    PagePadding.PaddingTop = UDim.new(0, 3)
    PagePadding.PaddingBottom = UDim.new(0, 4)
    PagePadding.Parent = PageFrame
    
    tabFrames[name], tabButtons[name] = PageFrame, TabBtn
    
    TabBtn.MouseButton1Click:Connect(function() switchTab(name) end)
    
    if i == 1 then 
        PageFrame.Visible = true 
        TabBtn.BackgroundColor3 = COLORS.ToggleOn
        TabBtn.TextColor3 = COLORS.White
    end
end

TogglesLayout = Instance.new("UIListLayout")
TogglesLayout.Padding, TogglesLayout.Parent = UDim.new(0, THEME.Pages.ItemGap), tabFrames["toggles"]

ModsLayout = Instance.new("UIListLayout")
ModsLayout.Padding, ModsLayout.Parent = UDim.new(0, THEME.Pages.ItemGap), tabFrames["mods"]

PlusLayout = Instance.new("UIListLayout")
PlusLayout.Padding, PlusLayout.SortOrder, PlusLayout.Parent = UDim.new(0, THEME.Pages.ItemGap), Enum.SortOrder.LayoutOrder, tabFrames["[ + ]"]

VisualLayout = Instance.new("UIListLayout")
VisualLayout.Padding, VisualLayout.Parent = UDim.new(0, THEME.Pages.ItemGap), tabFrames["visual"]

updateSelfHealUI, destroyVisualizer = nil, nil
adjustHitboxesAndHead, resizeButterzone = nil, nil

-- Defaults needed by feature loops before the GUI controls are created.
SelfHealAllEnabled = true
DeathBeamAllEnabled = false
setAntiBlind = nil
