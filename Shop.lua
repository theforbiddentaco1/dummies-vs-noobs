--// Shop, upgrades, and spawn-kit teleport controls
--// Loaded after UI.lua so tabFrames and shared theme helpers already exist.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local shopPage = tabFrames["Shop"]
local utilitiesPage = tabFrames["Utilities"]

if not shopPage or not utilitiesPage then
    warn("[Shop] Required GUI pages were not created.")
    return
end

local searchBox = Instance.new("TextBox")
searchBox.Name = "ShopSearch"
searchBox.Size = UDim2.new(1, -8, 0, 30)
searchBox.BackgroundColor3 = COLORS.TabButton
searchBox.BackgroundTransparency = 0.15
searchBox.BorderSizePixel = 0
searchBox.ClearTextOnFocus = false
searchBox.PlaceholderText = "search items and upgrades..."
searchBox.Text = ""
searchBox.TextColor3 = COLORS.Text
searchBox.PlaceholderColor3 = COLORS.Text
searchBox.TextSize = THEME.Typography.BodyTextSize
searchBox.FontFace = THEME.Typography.BodyFontFace
searchBox.LayoutOrder = 0
searchBox.Parent = shopPage
applyThemeText(searchBox)
local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 4)
searchCorner.Parent = searchBox

local function notify(title, message)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = message,
            Duration = 3,
        })
    end)
end

local function createHeader(parent, title, order)
    local header = Instance.new("Frame")
    header.Name = title:gsub("%W", "") .. "Header"
    header.Size = UDim2.new(1, -8, 0, THEME.Sections.Height)
    header.BackgroundTransparency = 1
    header.BorderSizePixel = 0
    header.LayoutOrder = order
    header.Parent = parent

    local label = Instance.new("TextLabel")
    label.Name = "SectionTitle"
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = COLORS.White
    label.TextSize = THEME.Sections.TextSize
    label.FontFace = THEME.Typography.SectionFontFace
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Parent = header
    applyThemeText(label)

    local divider = Instance.new("Frame")
    divider.AnchorPoint = Vector2.new(0, 1)
    divider.Position = UDim2.new(0, 0, 1, -1)
    divider.Size = UDim2.new(1, 0, 0, THEME.Sections.DividerThickness)
    divider.BackgroundColor3 = COLORS.ActiveOutline
    divider.BackgroundTransparency = 0.15
    divider.BorderSizePixel = 0
    divider.Parent = header
    return header
end

local function createActionRow(parent, labelText, buttonText, order, callback)
    local row = Instance.new("Frame")
    row.Name = labelText:gsub("%W", "") .. "Row"
    row.Size = THEME.Controls.RowSize
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    applyThemeStyle(row, "Row")
    row.BackgroundTransparency = 1

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, THEME.Controls.RowCornerRadius)
    corner.Parent = row

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.new(0, THEME.Controls.HorizontalPadding, 0, 0)
    label.Size = UDim2.new(1, -116, 1, 0)
    label.Text = labelText
    label.TextColor3 = COLORS.Text
    label.TextSize = THEME.Typography.BodyTextSize
    label.FontFace = THEME.Typography.BodyFontFace
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row
    applyThemeText(label)

    local button = Instance.new("TextButton")
    button.Name = "ActionButton"
    button.AnchorPoint = Vector2.new(1, 0.5)
    button.Position = UDim2.new(1, -8, 0.5, 0)
    button.Size = UDim2.new(0, 88, 0, 26)
    button.BackgroundColor3 = COLORS.TabButton
    button.BorderSizePixel = 0
    button.AutoButtonColor = true
    button.Text = buttonText
    button.TextColor3 = COLORS.White
    button.TextSize = THEME.Typography.ButtonTextSize
    button.FontFace = THEME.Typography.ButtonFontFace
    button.Parent = row
    applyThemeStyle(button, "Active")
    applyThemeText(button)

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 4)
    buttonCorner.Parent = button

    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Color = COLORS.ActiveOutline
    buttonStroke.Thickness = THEME.Controls.StrokeThickness
    buttonStroke.Parent = button

    button.MouseButton1Click:Connect(callback)
    return row, button
end

local ITEMS = {
    Good = {
        {Name = "DMR", Price = 16},
        {Name = "Rifle", Price = 15},
        {Name = "SMG", Price = 10},
        {Name = "Shotgun", Price = 12},
        {Name = "RPG", Price = 10},
    },
    Misc = {
        {Name = "Shovel", Price = 7},
        {Name = "Machete", Price = 4},
        {Name = "Jetpack", Price = 20},
        {Name = "Aidkit", Price = 5},
        {Name = "Barrier kit", Price = 10},
        {Name = "FAST", Price = 10},
        {Name = "PDC kit", Price = 10},
    },
}

local MODIFIERS = {
    {"Jetpack", {{"Terminal Velocity", 17}, {"Aerorig", 17}}},
    {"Shovel", {{"Overcharger", 12}, {"Rallying Cry", 6}}},
    {"Machete", {{"Torqueblade", 10}, {"Handaxes", 10}}},
    {"Aidkit", {{"Mercy Kill", 9}, {"Lifeline", 9}}},
    {"SMG", {{"Loose Trigger", 14}}},
    {"DMR", {{"Gift of Fire", 17}, {"Armour Peeler", 17}}},
    {"Shotgun", {{"Sprinter's Streak", 14}, {"Hallsweeper", 15}}},
    {"Rifle", {{"Bolter", 15}, {"Harpoon Gun", 15}}},
    {"Barrier kit", {{"BRACE", 15}, {"Hallucinator kit", 12}}},
    {"Ammo Box", {{"Combat Toolkit", 10}, {"PROXY", 10}}},
    {"Defibrillator", {{"Pacemaker", 14}, {"Resuscitator", 14}}},
    {"Medical Bow", {{"Recurve", 17}, {"Vitabow", 17}}},
    {"RPG", {{"Shockwave Device", 14}, {"Rocket Stormer", 14}}},
    {"Burst Rifle", {{"Stonewall", 14}, {"Steelforge", 14}}},
    {"Grenade Launcher", {{"Parabolic Hydra", 15}, {"Intraplanar Device", 15}}},
    {"Akimbo", {{"Gunslingers", 15}, {"Voltaic Impact", 15}}},
}

createHeader(shopPage, "Armoury", 1)

local order = 2
local shopSearchEntries = {}
for _, category in ipairs({"Good", "Misc"}) do
    local categoryHeader = createHeader(shopPage, category, order)
    order += 1

    for _, item in ipairs(ITEMS[category]) do
        local itemRow, button = createActionRow(
            shopPage,
            string.format("%s - $%d", item.Name, item.Price),
            "buy",
            order,
            function() end
        )
        order += 1
        table.insert(shopSearchEntries, {row = itemRow, key = item.Name})
        local confirmed = false
        local resetId = 0
        button.MouseButton1Click:Connect(function()
            if not confirmed then
                confirmed = true
                resetId += 1
                local currentId = resetId
                button.Text = "sure?"
                task.delay(1.25, function()
                    if confirmed and resetId == currentId and button.Parent then
                        confirmed = false
                        button.Text = "buy"
                    end
                end)
                return
            end

            confirmed = false
            button.Text = "buy"
            local remoteFolder = ReplicatedStorage:FindFirstChild("Remotes")
            local armoury = remoteFolder and remoteFolder:FindFirstChild("Armoury")
            local buyRemote = armoury and armoury:FindFirstChild("BuyItem")
            if not buyRemote then
                notify("shop", "Armoury.BuyItem remote was not found")
                return
            end

            local ok, result = pcall(function()
                return buyRemote:InvokeServer(item.Name)
            end)
            if ok then
                notify("shop", "purchase requested: " .. item.Name)
            else
                notify("shop", "purchase failed: " .. tostring(result))
            end
        end)
    end
end

createHeader(shopPage, "Modifiers", order)
order += 1

for _, section in ipairs(MODIFIERS) do
    local modifierHeader = createHeader(shopPage, section[1], order)
    order += 1
    table.insert(shopSearchEntries, {row = modifierHeader, key = section[1]})

    for _, upgrade in ipairs(section[2]) do
        local upgradeRow, button = createActionRow(
            shopPage,
            string.format("%s - $%d", upgrade[1], upgrade[2]),
            "buy",
            order,
            function() end
        )
        order += 1
        table.insert(shopSearchEntries, {row = upgradeRow, key = section[1] .. " " .. upgrade[1]})

        local confirmed = false
        local resetId = 0
        button.MouseButton1Click:Connect(function()
            if not confirmed then
                confirmed = true
                resetId += 1
                local currentId = resetId
                button.Text = "sure?"
                task.delay(1.25, function()
                    if confirmed and resetId == currentId and button.Parent then
                        confirmed = false
                        button.Text = "buy"
                    end
                end)
                return
            end

            confirmed = false
            button.Text = "buy"
            local remoteFolder = ReplicatedStorage:FindFirstChild("Remotes")
            local modifier = remoteFolder and remoteFolder:FindFirstChild("Modifier")
            local buyRemote = modifier and modifier:FindFirstChild("Buy")
            if not buyRemote then
                notify("shop", "Modifier.Buy remote was not found")
                return
            end

            local ok, result = pcall(function()
                return buyRemote:InvokeServer(section[1], upgrade[1])
            end)
            if ok then
                notify("shop", "purchase requested: " .. upgrade[1])
            else
                notify("shop", "purchase failed: " .. tostring(result))
            end
        end)
    end
end

local function applyShopSearch()
    local query = string.lower((searchBox.Text or ""):match("^%s*(.-)%s*$"))
    for _, entry in ipairs(shopSearchEntries) do
        entry.row.Visible = query == "" or string.find(string.lower(entry.key), query, 1, true) ~= nil
    end
end
searchBox:GetPropertyChangedSignal("Text"):Connect(applyShopSearch)

-- Spawn-kit teleports from the supplied shop GUI, moved into the main menu's Utilities page.
local KITS = {"Assault", "Medic", "Recon", "Scout", "Specialist", "Engineer"}
local utilityOrder = 1

local deleteFog = utilitiesPage:FindFirstChild("DeleteFogButton")
if deleteFog then
    deleteFog.LayoutOrder = utilityOrder
    utilityOrder += 1
end

createHeader(utilitiesPage, "Spawn Kit Teleports", utilityOrder)
utilityOrder += 1

for _, kitName in ipairs(KITS) do
    local row = createActionRow(utilitiesPage, kitName, "teleport", utilityOrder, function() end)
    utilityOrder += 1
    local button = row:FindFirstChild("ActionButton")
    if button then
        button.MouseButton1Click:Connect(function()
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root then
                notify("tp", "character root part was not found")
                return
            end

            local kitsFolder
            local spawnBox = Workspace:FindFirstChild("SpawnBox")
            kitsFolder = spawnBox and spawnBox:FindFirstChild("Kits")
            if not kitsFolder then
                notify("tp", "SpawnBox.Kits folder was not found")
                return
            end

            local kitPart = kitsFolder:FindFirstChild(kitName)
            if not kitPart or not kitPart:IsA("BasePart") then
                notify("tp", kitName .. " kit part was not found")
                return
            end

            local originalCFrame = root.CFrame
            local ok, err = pcall(function()
                root.CFrame = kitPart.CFrame
                task.wait(0.25)

                local prompt = kitPart:FindFirstChildWhichIsA("ProximityPrompt", true)
                if not prompt then
                    error("kit proximity prompt was not found")
                end
                if typeof(fireproximityprompt) ~= "function" then
                    error("fireproximityprompt is unavailable in this environment")
                end
                fireproximityprompt(prompt)
                task.wait(0.25)
            end)

            local currentCharacter = LocalPlayer.Character
            local currentRoot = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
            if currentRoot then
                currentRoot.CFrame = originalCFrame
            end

            if ok then
                notify("tp", "requested " .. kitName .. " kit")
            else
                notify("tp", tostring(err))
            end
        end)
    end
end

-- Keybind reference is intentionally the final Utilities section.
local keybindHeader = utilitiesPage:FindFirstChild("KeybindsSection")
if keybindHeader then
    keybindHeader.LayoutOrder = utilityOrder
    utilityOrder += 1
end

local keybindRows = {}
for _, child in ipairs(utilitiesPage:GetChildren()) do
    if child:IsA("GuiObject") and child.Name:match("KeybindRow$") then
        table.insert(keybindRows, child)
    end
end
local keybindOrder = {
    ["=KeybindRow"] = 1,
    ["KKeybindRow"] = 2,
    ["HKeybindRow"] = 3,
    ["JKeybindRow"] = 4,
    ["PKeybindRow"] = 5,
    ["MKeybindRow"] = 6,
}
table.sort(keybindRows, function(a, b)
    return (keybindOrder[a.Name] or math.huge) < (keybindOrder[b.Name] or math.huge)
end)
for _, row in ipairs(keybindRows) do
    row.LayoutOrder = utilityOrder
    utilityOrder += 1
end


-- Keep the Utilities page in a predictable order after all modules have added controls.
local function setUtilityOrder(name, value)
    local object = utilitiesPage:FindFirstChild(name)
    if object then
        object.LayoutOrder = value
    end
end

setUtilityOrder("DeleteFogButton", 1)
setUtilityOrder("AutomationSection", 2)
setUtilityOrder("AutoRefillToggleRow", 3)
setUtilityOrder("BolterCoinsContainer", 4)
setUtilityOrder("MercyContainer", 5)
setUtilityOrder("SpawnKitTeleportsHeader", 6)
for index, kitName in ipairs(KITS) do
    setUtilityOrder(kitName:gsub("%W", "") .. "Row", 6 + index)
end
setUtilityOrder("KeybindsSection", 13)
for index, row in ipairs(keybindRows) do
    row.LayoutOrder = 13 + index
end
