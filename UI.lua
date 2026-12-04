function createToggleRow(parentPage, name, labelText, initialState, onClickCallback)
    local ToggleRow = Instance.new("TextButton")
    ToggleRow.Name, ToggleRow.Size, ToggleRow.BackgroundColor3, ToggleRow.BorderSizePixel, ToggleRow.AutoButtonColor, ToggleRow.Text = name .. "ToggleRow", THEME.Controls.RowSize, COLORS.RowBackground, 0, false, ""
    ToggleRow.LayoutOrder = #parentPage:GetChildren() + 1
    ToggleRow.Parent = parentPage

    applyThemeStyle(ToggleRow, "Row")
    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius, RowCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), ToggleRow
    
    local RowStroke = Instance.new("UIStroke")
    RowStroke.Color, RowStroke.Thickness, RowStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, ToggleRow
    RowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local RowPadding = Instance.new("UIPadding")
    RowPadding.PaddingLeft, RowPadding.PaddingRight, RowPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), ToggleRow

    local ToggleLabel = Instance.new("TextLabel")
    ToggleLabel.Size, ToggleLabel.BackgroundTransparency, ToggleLabel.Text, ToggleLabel.TextColor3, ToggleLabel.FontFace, ToggleLabel.TextSize, ToggleLabel.TextXAlignment, ToggleLabel.Parent = THEME.Controls.LabelSize, 1, titleCaseLabel(labelText), COLORS.Text, THEME.Typography.BodyFontFace, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, ToggleRow
    applyThemeText(ToggleLabel)

    local StatusBox = Instance.new("Frame")
    StatusBox.Size, StatusBox.Position, StatusBox.BackgroundColor3, StatusBox.BorderSizePixel, StatusBox.Parent = THEME.Controls.StatusSize, THEME.Controls.StatusPosition, (initialState and COLORS.ToggleOn or COLORS.ToggleOff), 0, ToggleRow

    applyThemeStyle(StatusBox, initialState and "Active" or "Tab")
    local BoxCorner = Instance.new("UICorner")
    BoxCorner.CornerRadius, BoxCorner.Parent = UDim.new(0, THEME.Controls.StatusCornerRadius), StatusBox

    ToggleRow.MouseButton1Click:Connect(function()
        local newState = onClickCallback()
        StatusBox.BackgroundColor3 = newState and COLORS.ToggleOn or COLORS.ToggleOff
    end)
    
    if name == "SelfHeal" then
        updateSelfHealUI = function()
            StatusBox.BackgroundColor3 = SelfHealEnabled and COLORS.ToggleOn or COLORS.ToggleOff
            Dot.Visible = SelfHealEnabled
        end
        Dot.Visible = initialState
    end
    
    return ToggleRow
end


-- Page headings and divider styling mirror the supplied in-game settings panel.
createSectionHeader(tabFrames["Fixes"], "Fixes")
createSectionHeader(tabFrames["Utilities"], "Keybinds")

local function createKeybindRow(keyName, description, order)
    local row = Instance.new("Frame")
    row.Name = keyName .. "KeybindRow"
    row.Size = THEME.Controls.RowSize
    row.BackgroundColor3 = COLORS.RowBackground
    row.BackgroundTransparency = THEME.Transparency.Row
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = tabFrames["Utilities"]
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, THEME.Controls.RowCornerRadius)
    corner.Parent = row
    local stroke = Instance.new("UIStroke")
    stroke.Color = COLORS.ActiveOutline
    stroke.Thickness = THEME.Controls.StrokeThickness
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = row
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.new(0, THEME.Controls.HorizontalPadding, 0, 0)
    label.Size = UDim2.new(1, -100, 1, 0)
    label.Text = description
    label.TextColor3 = COLORS.Text
    label.TextSize = THEME.Typography.BodyTextSize
    label.FontFace = THEME.Typography.BodyFontFace
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row
    applyThemeText(label)
    local key = Instance.new("TextLabel")
    key.BackgroundColor3 = COLORS.TabButton
    key.BackgroundTransparency = THEME.Transparency.Tab
    key.BorderSizePixel = 0
    key.AnchorPoint = Vector2.new(1, 0.5)
    key.Position = UDim2.new(1, -8, 0.5, 0)
    key.Size = UDim2.new(0, 58, 0, 25)
    key.Text = keyName
    key.TextColor3 = COLORS.Accent
    key.TextSize = THEME.Typography.ButtonTextSize
    key.FontFace = THEME.Typography.ButtonFontFace
    key.Parent = row
    applyThemeText(key)
    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 4)
    keyCorner.Parent = key
end

createKeybindRow("=", "Show / hide menu", 2)
createKeybindRow("K", "Toggle self heal", 3)
createKeybindRow("H", "Hold healing action", 4)
createKeybindRow("J", "Hold secondary action", 5)
createKeybindRow("P", "Run auto placement", 6)
createKeybindRow("M", "Run Kaboom", 7)

local deleteFogButton = Instance.new("TextButton")
deleteFogButton.Name = "DeleteFogButton"
deleteFogButton.Size = THEME.Controls.RowSize
deleteFogButton.BackgroundColor3 = COLORS.RowBackground
deleteFogButton.BackgroundTransparency = THEME.Transparency.Row
deleteFogButton.BorderSizePixel = 0
deleteFogButton.AutoButtonColor = true
deleteFogButton.Text = "Delete Fog"
deleteFogButton.TextColor3 = COLORS.Text
deleteFogButton.TextSize = THEME.Typography.ButtonTextSize
deleteFogButton.FontFace = THEME.Typography.ButtonFontFace
deleteFogButton.LayoutOrder = 1
deleteFogButton.Parent = tabFrames["Utilities"]
applyThemeStyle(deleteFogButton, "Row")
applyThemeText(deleteFogButton)

local deleteFogCorner = Instance.new("UICorner")
deleteFogCorner.CornerRadius = UDim.new(0, THEME.Controls.RowCornerRadius)
deleteFogCorner.Parent = deleteFogButton

local deleteFogStroke = Instance.new("UIStroke")
deleteFogStroke.Color = COLORS.ActiveOutline
deleteFogStroke.Thickness = THEME.Controls.StrokeThickness
deleteFogStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
deleteFogStroke.Parent = deleteFogButton

deleteFogButton.MouseButton1Click:Connect(function()
    local lighting = game:GetService("Lighting")

    for _, child in ipairs(lighting:GetChildren()) do
        child:Destroy()
    end

    local lightingFolders = {}
    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant:IsA("Folder") and descendant.Name == "Lighting" then
            table.insert(lightingFolders, descendant)
        end
    end

    for _, folder in ipairs(lightingFolders) do
        if folder.Parent then
            for _, child in ipairs(folder:GetChildren()) do
                if not (child:IsA("Folder") and child.Name == "Lighting") then
                    child:Destroy()
                end
            end
        end
    end
end)

createToggleRow(tabFrames["General"], "RegularVisuals", "regular units", RegularVisualsEnabled, function()
    RegularVisualsEnabled = not RegularVisualsEnabled
    updateVisuals()
    return RegularVisualsEnabled
end)

createToggleRow(tabFrames["General"], "MechanicalVisuals", "mechanical units", MechanicalVisualsEnabled, function()
    MechanicalVisualsEnabled = not MechanicalVisualsEnabled
    updateVisuals()
    return MechanicalVisualsEnabled
end)

createToggleRow(tabFrames["Fixes"], "Hitboxes", "hitboxes", HitboxesEnabled, function() 
    HitboxesEnabled = not HitboxesEnabled 
    if HitboxesEnabled then
        for _, instance in ipairs(workspace:GetChildren()) do
            if instance:IsA("Model") then
                task.spawn(adjustHitboxesAndHead, instance)
            end
        end
        local storage = workspace:FindFirstChild("MouseTargetFilterStorage")
        if storage then
            for _, instance in ipairs(storage:GetChildren()) do
                if instance:IsA("Model") then
                    task.spawn(adjustHitboxesAndHead, instance)
                end
            end
        end
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then 
                task.spawn(resizeButterzone, player.Character) 
            end
        end
    end
    return HitboxesEnabled 
end)


createToggleRow(tabFrames["Fixes"], "AntiBlind", "anti blind", AntiBlindEnabled, function()
    AntiBlindEnabled = not AntiBlindEnabled

    if setAntiBlind then
        setAntiBlind(AntiBlindEnabled)
    end

    return AntiBlindEnabled
end)


SelfHealAllEnabled = true

SelfHealContainer = Instance.new("Frame")
SelfHealContainer.Name = "SelfHealContainer"
SelfHealContainer.Size = THEME.Controls.RowSize
SelfHealContainer.BackgroundTransparency = 1
SelfHealContainer.Parent = tabFrames["General"]

SelfHealRow = createToggleRow(tabFrames["General"], "SelfHeal", "self heal", SelfHealEnabled, function() 
    SelfHealEnabled = not SelfHealEnabled 
    return SelfHealEnabled 
end)
SelfHealRow.Parent = SelfHealContainer
SelfHealRow.Size = THEME.Controls.RowWithSideButtonSize

SelfHealAllBtn = Instance.new("TextButton")
SelfHealAllBtn.Name = "SelfHealAllBtn"
SelfHealAllBtn.Size = THEME.Controls.SideButtonSize
SelfHealAllBtn.Position = THEME.Controls.SideButtonPosition
SelfHealAllBtn.BackgroundColor3 = (SelfHealAllEnabled and COLORS.White or COLORS.Black)
SelfHealAllBtn.BorderSizePixel = 0
SelfHealAllBtn.Text = "All"
SelfHealAllBtn.TextColor3 = (SelfHealAllEnabled and COLORS.Black or COLORS.Text)
SelfHealAllBtn.FontFace = THEME.Typography.ButtonFontFace
SelfHealAllBtn.TextSize = THEME.Typography.ButtonTextSize
SelfHealAllBtn.Parent = SelfHealContainer
applyThemeText(SelfHealAllBtn)

applyThemeStyle(SelfHealAllBtn, "Active")
SelfHealAllCorner = Instance.new("UICorner")
SelfHealAllCorner.CornerRadius = UDim.new(0, THEME.Controls.SideButtonCornerRadius)
SelfHealAllCorner.Parent = SelfHealAllBtn

SelfHealAllStroke = Instance.new("UIStroke")
SelfHealAllStroke.Color = COLORS.ActiveOutline
SelfHealAllStroke.Thickness = THEME.Controls.StrokeThickness
SelfHealAllStroke.Parent = SelfHealAllBtn

SelfHealAllBtn.MouseButton1Click:Connect(function()
    SelfHealAllEnabled = not SelfHealAllEnabled
    SelfHealAllBtn.BackgroundColor3 = SelfHealAllEnabled and COLORS.White or COLORS.Black
    SelfHealAllBtn.TextColor3 = SelfHealAllEnabled and COLORS.Black or COLORS.Text
end)

createToggleRow(tabFrames["General"], "HealBeam", "heal beam", HealBeamEnabled, function() 
    HealBeamEnabled = not HealBeamEnabled 
    if not HealBeamEnabled and HealBeamVisual then
        HealBeamVisual:Destroy()
        HealBeamVisual = nil
    end
    return HealBeamEnabled 
end)

DeathBeamAllEnabled = false

DeathBeamContainer = Instance.new("Frame")
DeathBeamContainer.Name = "DeathBeamContainer"
DeathBeamContainer.Size = THEME.Controls.RowSize
DeathBeamContainer.BackgroundTransparency = 1
DeathBeamContainer.Parent = tabFrames["General"]

DeathBeamRow = createToggleRow(tabFrames["General"], "DeathBeam", "death beam", DeathBeamEnabled, function()
    DeathBeamEnabled = not DeathBeamEnabled
    if not DeathBeamEnabled and BeamVisual then
        BeamVisual:Destroy()
        BeamVisual = nil
    end
    return DeathBeamEnabled
end)

DeathBeamRow.Parent = DeathBeamContainer
DeathBeamRow.Size = THEME.Controls.RowWithSideButtonSize

DeathBeamAllBtn = Instance.new("TextButton")
DeathBeamAllBtn.Name = "DeathBeamAllBtn"
DeathBeamAllBtn.Size = THEME.Controls.SideButtonSize
DeathBeamAllBtn.Position = THEME.Controls.SideButtonPosition
DeathBeamAllBtn.BackgroundColor3 = (DeathBeamAllEnabled and COLORS.White or COLORS.Black)
DeathBeamAllBtn.BorderSizePixel = 0
DeathBeamAllBtn.Text = "All"
DeathBeamAllBtn.TextColor3 = (DeathBeamAllEnabled and COLORS.Black or COLORS.Text)
DeathBeamAllBtn.FontFace = THEME.Typography.ButtonFontFace
DeathBeamAllBtn.TextSize = THEME.Typography.ButtonTextSize
DeathBeamAllBtn.Parent = DeathBeamContainer

applyThemeStyle(DeathBeamAllBtn, "Active")
DeathBeamAllCorner = Instance.new("UICorner")
DeathBeamAllCorner.CornerRadius = UDim.new(0, THEME.Controls.SideButtonCornerRadius)
DeathBeamAllCorner.Parent = DeathBeamAllBtn

DeathBeamAllStroke = Instance.new("UIStroke")
DeathBeamAllStroke.Color = COLORS.ActiveOutline
DeathBeamAllStroke.Thickness = THEME.Controls.StrokeThickness
DeathBeamAllStroke.Parent = DeathBeamAllBtn

DeathBeamAllBtn.MouseButton1Click:Connect(function()
    DeathBeamAllEnabled = not DeathBeamAllEnabled
    DeathBeamAllBtn.BackgroundColor3 = DeathBeamAllEnabled and COLORS.White or COLORS.Black
    DeathBeamAllBtn.TextColor3 = DeathBeamAllEnabled and COLORS.Black or COLORS.Text
end)

createToggleRow(tabFrames["General"], "AutoQTE", "auto QTE", AutoQTEEnabled, function()
    AutoQTEEnabled = not AutoQTEEnabled
    return AutoQTEEnabled
end)

createToggleRow(tabFrames["General"], "WeaponMod", "weapons [ x ]", WeaponModEnabled, function() WeaponModEnabled = not WeaponModEnabled return WeaponModEnabled end)

BolterCoinsContainer = Instance.new("Frame")
BolterCoinsContainer.Name = "BolterCoinsContainer"
BolterCoinsContainer.Size = THEME.Controls.RowSize
BolterCoinsContainer.BackgroundColor3 = COLORS.RowBackground
BolterCoinsContainer.BorderSizePixel = 0
BolterCoinsContainer.Parent = tabFrames["General"]
applyThemeStyle(BolterCoinsContainer, "Row")

BolterCoinsCorner = Instance.new("UICorner")
BolterCoinsCorner.CornerRadius = UDim.new(0, THEME.Controls.RowCornerRadius)
BolterCoinsCorner.Parent = BolterCoinsContainer

BolterCoinsStroke = Instance.new("UIStroke")
BolterCoinsStroke.Color = COLORS.ActiveOutline
BolterCoinsStroke.Thickness = THEME.Controls.StrokeThickness
BolterCoinsStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BolterCoinsStroke.Parent = BolterCoinsContainer

BolterCoinsPadding = Instance.new("UIPadding")
BolterCoinsPadding.PaddingLeft = UDim.new(0, THEME.Controls.HorizontalPadding)
BolterCoinsPadding.PaddingRight = UDim.new(0, THEME.Controls.HorizontalPadding)
BolterCoinsPadding.Parent = BolterCoinsContainer

BolterCoinsToggle = Instance.new("TextButton")
BolterCoinsToggle.Name = "BolterCoinsToggle"
BolterCoinsToggle.Size = UDim2.new(1, -112, 1, 0)
BolterCoinsToggle.BackgroundTransparency = 1
BolterCoinsToggle.BorderSizePixel = 0
BolterCoinsToggle.AutoButtonColor = false
BolterCoinsToggle.Text = "Coins"
BolterCoinsToggle.TextColor3 = COLORS.Text
BolterCoinsToggle.TextSize = THEME.Typography.BodyTextSize
BolterCoinsToggle.FontFace = THEME.Typography.BodyFontFace
BolterCoinsToggle.TextXAlignment = Enum.TextXAlignment.Left
BolterCoinsToggle.Parent = BolterCoinsContainer
applyThemeText(BolterCoinsToggle)

BolterCoinsStatus = Instance.new("Frame")
BolterCoinsStatus.Name = "BolterCoinsStatus"
BolterCoinsStatus.Size = UDim2.new(0, 34, 0, 16)
BolterCoinsStatus.Position = UDim2.new(1, -105, 0.5, -8)
BolterCoinsStatus.BackgroundColor3 = BolterCoinsEnabled and COLORS.ToggleOn or COLORS.ToggleOff
BolterCoinsStatus.BorderSizePixel = 0
BolterCoinsStatus.Parent = BolterCoinsContainer
applyThemeStyle(BolterCoinsStatus, BolterCoinsEnabled and "Active" or "Tab")

BolterCoinsStatusCorner = Instance.new("UICorner")
BolterCoinsStatusCorner.CornerRadius = UDim.new(0, THEME.Controls.StatusCornerRadius)
BolterCoinsStatusCorner.Parent = BolterCoinsStatus

BolterCoinMultiplierBox = Instance.new("TextBox")
BolterCoinMultiplierBox.Name = "BolterCoinMultiplierBox"
BolterCoinMultiplierBox.Size = UDim2.new(0, 52, 0, 24)
BolterCoinMultiplierBox.Position = UDim2.new(1, -60, 0.5, -12)
BolterCoinMultiplierBox.BackgroundColor3 = COLORS.TabButton
BolterCoinMultiplierBox.BorderSizePixel = 0
BolterCoinMultiplierBox.ClearTextOnFocus = true
BolterCoinMultiplierBox.Text = tostring(BolterCoinMultiplier)
BolterCoinMultiplierBox.TextColor3 = COLORS.Text
BolterCoinMultiplierBox.TextSize = THEME.Typography.ButtonTextSize
BolterCoinMultiplierBox.FontFace = THEME.Typography.ButtonFontFace
BolterCoinMultiplierBox.TextXAlignment = Enum.TextXAlignment.Center
BolterCoinMultiplierBox.Parent = BolterCoinsContainer
applyThemeText(BolterCoinMultiplierBox)
applyThemeStyle(BolterCoinMultiplierBox, "Tab")

BolterCoinMultiplierCorner = Instance.new("UICorner")
BolterCoinMultiplierCorner.CornerRadius = UDim.new(0, 4)
BolterCoinMultiplierCorner.Parent = BolterCoinMultiplierBox

BolterCoinMultiplierStroke = Instance.new("UIStroke")
BolterCoinMultiplierStroke.Color = COLORS.ActiveOutline
BolterCoinMultiplierStroke.Thickness = 1
BolterCoinMultiplierStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BolterCoinMultiplierStroke.Parent = BolterCoinMultiplierBox

BolterCoinsToggle.MouseButton1Click:Connect(function()
    BolterCoinsEnabled = not BolterCoinsEnabled
    BolterCoinsStatus.BackgroundColor3 = BolterCoinsEnabled and COLORS.ToggleOn or COLORS.ToggleOff
    applyThemeStyle(BolterCoinsStatus, BolterCoinsEnabled and "Active" or "Tab")
end)

BolterCoinMultiplierBox.FocusLost:Connect(function()
    local enteredValue = BolterCoinMultiplierBox.Text:match("^%s*%[?(%d+)%]?%s*$")
    local multiplier = tonumber(enteredValue)
    if multiplier then
        BolterCoinMultiplier = math.clamp(math.floor(multiplier), 1, 100)
    end
    BolterCoinMultiplierBox.Text = tostring(BolterCoinMultiplier)
end)

createToggleRow(tabFrames["General"], "AutoParry", "auto parry", AutoParryEnabled, function()
    AutoParryEnabled = not AutoParryEnabled
    if not AutoParryEnabled then
        for enemy, data in pairs(trackedEnemies) do
            if data.animConn then
                data.animConn:Disconnect()
                data.animConn = nil
            end
            if data.pendingThread then
                pcall(task.cancel, data.pendingThread)
                data.pendingThread = nil
            end
            if data.assignedSound then
                assignedSoundOwners[data.assignedSound] = nil
                data.assignedSound = nil
            end
        end
    end

    if setMagneticGrenadeTracking then
        setMagneticGrenadeTracking(AutoParryEnabled)
    end

    return AutoParryEnabled
end)

createToggleRow(tabFrames["General"], "Kaboom", "kaboom", KaboomEnabled, function()
    KaboomEnabled = not KaboomEnabled
    return KaboomEnabled
end)

createToggleRow(tabFrames["General"], "AutoPlace", "auto place [ P ]", AutoPlaceEnabled, function()
    AutoPlaceEnabled = not AutoPlaceEnabled
    return AutoPlaceEnabled
end)


AuraContainer = Instance.new("Frame")
AuraContainer.Name, AuraContainer.Size, AuraContainer.BackgroundColor3, AuraContainer.BorderSizePixel, AuraContainer.LayoutOrder, AuraContainer.Parent = "AuraContainer", THEME.Controls.RowSize, COLORS.RowBackground, 0, 1, tabFrames["General"]

applyThemeStyle(AuraContainer, "Row")
AuraContainerCorner = Instance.new("UICorner")
AuraContainerCorner.CornerRadius, AuraContainerCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), AuraContainer
AuraContainerStroke = Instance.new("UIStroke")
AuraContainerStroke.Color, AuraContainerStroke.Thickness, AuraContainerStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, AuraContainer

AuraRow = Instance.new("TextButton")
AuraRow.Name, AuraRow.Size, AuraRow.BackgroundTransparency, AuraRow.BorderSizePixel, AuraRow.AutoButtonColor, AuraRow.Text, AuraRow.Parent = "KillAuraToggleRow", THEME.Controls.RowWithSideButtonSize, 1, 0, false, "", AuraContainer

AuraPadding = Instance.new("UIPadding")
AuraPadding.PaddingLeft, AuraPadding.PaddingRight, AuraPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), AuraRow

AuraLabel = Instance.new("TextLabel")
AuraLabel.Size, AuraLabel.BackgroundTransparency, AuraLabel.Text, AuraLabel.TextColor3, AuraLabel.FontFace, AuraLabel.TextSize, AuraLabel.TextXAlignment, AuraLabel.Parent = THEME.Controls.LabelSize, 1, "KillAura", COLORS.Text, THEME.Typography.BodyFontFace, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, AuraRow

AuraStatusBox = Instance.new("Frame")
AuraStatusBox.Size, AuraStatusBox.Position, AuraStatusBox.BackgroundColor3, AuraStatusBox.BorderSizePixel, AuraStatusBox.Parent = THEME.Controls.StatusSize, THEME.Controls.StatusPosition, (KillAuraEnabled and COLORS.ToggleOn or COLORS.ToggleOff), 0, AuraRow

AuraBoxCorner = Instance.new("UICorner")
AuraBoxCorner.CornerRadius, AuraBoxCorner.Parent = UDim.new(0, THEME.Controls.StatusCornerRadius), AuraStatusBox

AuraRow.MouseButton1Click:Connect(function()
    KillAuraEnabled = not KillAuraEnabled
    AuraStatusBox.BackgroundColor3 = KillAuraEnabled and COLORS.ToggleOn or COLORS.ToggleOff
    if not KillAuraEnabled then destroyVisualizer() end
end)


RadiusBtn = Instance.new("TextButton")
RadiusBtn.Name, RadiusBtn.Size, RadiusBtn.Position, RadiusBtn.BackgroundColor3, RadiusBtn.BorderSizePixel, RadiusBtn.Text, RadiusBtn.TextColor3, RadiusBtn.FontFace, RadiusBtn.TextSize, RadiusBtn.Parent = "MaxRadiusBtn", THEME.Controls.SideButtonSize, THEME.Controls.SideButtonPosition, (MaxRadiusEnabled and COLORS.White or COLORS.Black), 0, "5K", (MaxRadiusEnabled and COLORS.Black or COLORS.Text), THEME.Typography.ButtonFontFace, THEME.Typography.ButtonTextSize, AuraContainer

applyThemeStyle(RadiusBtn, "Active")
RadiusCorner = Instance.new("UICorner")
RadiusCorner.CornerRadius, RadiusCorner.Parent = UDim.new(0, THEME.Controls.SideButtonCornerRadius), RadiusBtn
RadiusStroke = Instance.new("UIStroke")
RadiusStroke.Color, RadiusStroke.Thickness, RadiusStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, RadiusBtn

RadiusBtn.MouseButton1Click:Connect(function()
    MaxRadiusEnabled = not MaxRadiusEnabled
    RadiusBtn.BackgroundColor3 = MaxRadiusEnabled and COLORS.White or COLORS.Black
    RadiusBtn.TextColor3 = MaxRadiusEnabled and COLORS.Black or COLORS.Text
    if MaxRadiusEnabled then destroyVisualizer() end
end)

SliderRow = Instance.new("Frame")
SliderRow.Name, SliderRow.Size, SliderRow.BackgroundColor3, SliderRow.BorderSizePixel, SliderRow.LayoutOrder, SliderRow.Parent = "RangeSliderRow", THEME.Controls.RowSize, COLORS.RowBackground, 0, 2, tabFrames["General"]

SliderRowCorner = Instance.new("UICorner")
SliderRowCorner.CornerRadius, SliderRowCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), SliderRow
SliderStroke = Instance.new("UIStroke")
SliderStroke.Color, SliderStroke.Thickness, SliderStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, SliderRow

SliderRowPadding = Instance.new("UIPadding")
SliderRowPadding.PaddingLeft, SliderRowPadding.PaddingRight, SliderRowPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), SliderRow

SliderLabel = Instance.new("TextLabel")
SliderLabel.Size, SliderLabel.BackgroundTransparency, SliderLabel.Text, SliderLabel.TextColor3, SliderLabel.FontFace, SliderLabel.TextSize, SliderLabel.TextXAlignment, SliderLabel.Parent = THEME.Slider.LabelSize, 1, "Range: " .. tostring(KillAuraRange), COLORS.Text, THEME.Typography.BodyFontFace, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, SliderRow

SliderTrack = Instance.new("TextButton")
SliderTrack.Name, SliderTrack.Size, SliderTrack.Position, SliderTrack.BackgroundColor3, SliderTrack.BorderSizePixel, SliderTrack.Text, SliderTrack.Parent = "Track", THEME.Slider.TrackSize, THEME.Slider.TrackPosition, COLORS.SliderBar, 0, "", SliderRow

applyThemeStyle(SliderTrack, "SliderTrack")
TrackCorner = Instance.new("UICorner")
TrackCorner.CornerRadius, TrackCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), SliderTrack

minRange, maxRange, isSliding = 5, 100, false
initialRatio = math.clamp((KillAuraRange - minRange) / (maxRange - minRange), 0, 1)

SliderFill = Instance.new("Frame")
SliderFill.Name, SliderFill.Size, SliderFill.BackgroundColor3, SliderFill.BorderSizePixel, SliderFill.Parent = "Fill", UDim2.new(initialRatio, 0, 1, 0), COLORS.SliderFill, 0, SliderTrack

applyThemeStyle(SliderFill, "Slider")
FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius, FillCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), SliderFill


function updateSlider(input)
    local trackSize = SliderTrack.AbsoluteSize.X
    if trackSize > 0 then
        local relativeX = math.clamp((input.Position.X - SliderTrack.AbsolutePosition.X) / trackSize, 0, 1)
        SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
        local value = math.floor(minRange + (relativeX * (maxRange - minRange)))
        KillAuraRange = value
        SliderLabel.Text = "Range: " .. tostring(value)
        if updateVisualizerDimensions then updateVisualizerDimensions() end
    end
end

SliderTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isSliding = true
        updateSlider(input)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSlider(input)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isSliding = false
    end
end)


AngleSliderRow = Instance.new("Frame")
AngleSliderRow.Name, AngleSliderRow.Size, AngleSliderRow.BackgroundColor3, AngleSliderRow.BorderSizePixel, AngleSliderRow.LayoutOrder, AngleSliderRow.Parent = "AngleSliderRow", THEME.Controls.RowSize, COLORS.RowBackground, 0, 3, tabFrames["General"]

AngleRowCorner = Instance.new("UICorner")
AngleRowCorner.CornerRadius, AngleRowCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), AngleSliderRow
AngleStroke = Instance.new("UIStroke")
AngleStroke.Color, AngleStroke.Thickness, AngleStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, AngleSliderRow

AngleRowPadding = Instance.new("UIPadding")
AngleRowPadding.PaddingLeft, AngleRowPadding.PaddingRight, AngleRowPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), AngleSliderRow

AngleLabel = Instance.new("TextLabel")
AngleLabel.Size, AngleLabel.BackgroundTransparency, AngleLabel.Text, AngleLabel.TextColor3, AngleLabel.FontFace, AngleLabel.TextSize, AngleLabel.TextXAlignment, AngleLabel.Parent = THEME.Slider.LabelSize, 1, "Angle: " .. tostring(KillAuraAngle) .. "°", COLORS.Text, THEME.Typography.BodyFontFace, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, AngleSliderRow

AngleTrack = Instance.new("TextButton")
AngleTrack.Name, AngleTrack.Size, AngleTrack.Position, AngleTrack.BackgroundColor3, AngleTrack.BorderSizePixel, AngleTrack.Text, AngleTrack.Parent = "Track", THEME.Slider.TrackSize, THEME.Slider.TrackPosition, COLORS.SliderBar, 0, "", AngleSliderRow

applyThemeStyle(AngleTrack, "SliderTrack")
AngleTrackCorner = Instance.new("UICorner")
AngleTrackCorner.CornerRadius, AngleTrackCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), AngleTrack

minAngle, maxAngle, isAngleSliding = 1, 360, false
initialAngleRatio = math.clamp((KillAuraAngle - minAngle) / (maxAngle - minAngle), 0, 1)

AngleFill = Instance.new("Frame")
AngleFill.Name, AngleFill.Size, AngleFill.BackgroundColor3, AngleFill.BorderSizePixel, AngleFill.Parent = "Fill", UDim2.new(initialAngleRatio, 0, 1, 0), COLORS.SliderFill, 0, AngleTrack

applyThemeStyle(AngleFill, "Slider")
AngleFillCorner = Instance.new("UICorner")
AngleFillCorner.CornerRadius, AngleFillCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), AngleFill

function updateAngleSlider(input)
    local trackSize = AngleTrack.AbsoluteSize.X
    if trackSize > 0 then
        local relativeX = math.clamp((input.Position.X - AngleTrack.AbsolutePosition.X) / trackSize, 0, 1)
        AngleFill.Size = UDim2.new(relativeX, 0, 1, 0)
        local value = math.floor(minAngle + (relativeX * (maxAngle - minAngle)))
        KillAuraAngle = value
        AngleLabel.Text = "Angle: " .. tostring(value) .. "°"
        if updateVisualizerDimensions then updateVisualizerDimensions() end
    end
end

AngleTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isAngleSliding = true
        updateAngleSlider(input)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isAngleSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateAngleSlider(input)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isAngleSliding = false
    end
end)


MercyContainer = Instance.new("Frame")
MercyContainer.Name, MercyContainer.Size, MercyContainer.BackgroundColor3, MercyContainer.BorderSizePixel, MercyContainer.LayoutOrder, MercyContainer.Parent = "MercyContainer", THEME.Controls.RowSize, COLORS.RowBackground, 0, 4, tabFrames["General"]

applyThemeStyle(MercyContainer, "Row")
MercyContainerCorner = Instance.new("UICorner")
MercyContainerCorner.CornerRadius, MercyContainerCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), MercyContainer
MercyContainerStroke = Instance.new("UIStroke")
MercyContainerStroke.Color, MercyContainerStroke.Thickness, MercyContainerStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, MercyContainer

MercyRow = Instance.new("TextButton")
MercyRow.Name, MercyRow.Size, MercyRow.BackgroundTransparency, MercyRow.BorderSizePixel, MercyRow.AutoButtonColor, MercyRow.Text, MercyRow.Parent = "MercyYourselfToggleRow", THEME.Controls.FullRowSize, 1, 0, false, "", MercyContainer

MercyPadding = Instance.new("UIPadding")
MercyPadding.PaddingLeft, MercyPadding.PaddingRight, MercyPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), MercyRow

MercyLabel = Instance.new("TextLabel")
MercyLabel.Size, MercyLabel.BackgroundTransparency, MercyLabel.Text, MercyLabel.TextColor3, MercyLabel.FontFace, MercyLabel.TextSize, MercyLabel.TextXAlignment, MercyLabel.Parent = THEME.Controls.LabelSize, 1, "Mercy Yourself", COLORS.Text, THEME.Typography.BodyFontFace, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, MercyRow

MercyStatusBox = Instance.new("Frame")
MercyStatusBox.Size, MercyStatusBox.Position, MercyStatusBox.BackgroundColor3, MercyStatusBox.BorderSizePixel, MercyStatusBox.Parent = THEME.Controls.StatusSize, THEME.Controls.StatusPosition, (MercyYourselfEnabled and COLORS.ToggleOn or COLORS.ToggleOff), 0, MercyRow

MercyBoxCorner = Instance.new("UICorner")
MercyBoxCorner.CornerRadius, MercyBoxCorner.Parent = UDim.new(0, THEME.Controls.StatusCornerRadius), MercyStatusBox

MercyRow.MouseButton1Click:Connect(function()
    MercyYourselfEnabled = not MercyYourselfEnabled
    MercyStatusBox.BackgroundColor3 = MercyYourselfEnabled and COLORS.ToggleOn or COLORS.ToggleOff
    if MercyYourselfEnabled then
        fireMercyRemoteEvent()
        if LocalPlayer.Character then
            setupMercyAttributeListener(LocalPlayer.Character)
        end
    else
        resetMercySequence()
    end
end)

LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    if MercyYourselfEnabled then
        resetMercySequence()
        setupMercyAttributeListener(newCharacter)
    end
end)

if MercyYourselfEnabled and LocalPlayer.Character then
    task.spawn(setupMercyAttributeListener, LocalPlayer.Character)
end


UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed then
        if input.KeyCode == Enum.KeyCode.Equals then
            MainFrame.Visible = not MainFrame.Visible
        elseif input.KeyCode == Enum.KeyCode.K then
            SelfHealEnabled = not SelfHealEnabled
            if updateSelfHealUI then updateSelfHealUI() end
        elseif input.KeyCode == Enum.KeyCode.H then
            isHoldingH = true
        elseif input.KeyCode == Enum.KeyCode.J then
            isHoldingJ = true
        elseif input.KeyCode == Enum.KeyCode.P then
            if AutoPlaceEnabled then
                processTool("ExplosiveBag", "PreviewPlacements", "BagPlacementPreview")
                processTool("Keycard", "TeleporterRoom", "KeycardSlot")
                processTool("BombCharge", "BombPlacements", "ChargePlacementPreview")
                processTool("FuelCan", "", "FuelCanPlacement")
            end
        elseif input.KeyCode == Enum.KeyCode.M then
            runKaboom()

        end
    end
end)

dragging = false
dragInput = nil
dragStart = nil
startPos = nil

function updateDrag(input)
    local delta = input.Position - dragStart

    MainFrame.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + delta.X,
        startPos.Y.Scale,
        startPos.Y.Offset + delta.Y
    )
end

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        updateDrag(input)
    end
end)

local generalPage = tabFrames["General"]
local generalOrder = 0

local function addGeneralSection(title, childNames)
    local header = createSectionHeader(generalPage, title)
    generalOrder += 1
    header.LayoutOrder = generalOrder

    for _, childName in ipairs(childNames) do
        local child = generalPage:FindFirstChild(childName)
        if child and child:IsA("GuiObject") then
            generalOrder += 1
            child.LayoutOrder = generalOrder
        end
    end
end

addGeneralSection("Visuals", {
    "RegularVisualsToggleRow",
    "MechanicalVisualsToggleRow",
})

addGeneralSection("Healing", {
    "SelfHealContainer",
    "HealBeamToggleRow",
})

addGeneralSection("Combat", {
    "DeathBeamContainer",
    "AutoParryToggleRow",
    "KaboomToggleRow",
    "AuraContainer",
    "RangeSliderRow",
    "AngleSliderRow",
})

addGeneralSection("Automation", {
    "AutoQTEToggleRow",
    "AutoPlaceToggleRow",
})

addGeneralSection("Weapon Mods", {
    "WeaponModToggleRow",
})

addGeneralSection("Bolter", {
    "BolterCoinsContainer",
})

addGeneralSection("Player", {
    "MercyContainer",
})

local function normalizePage(page)
    local order = 0
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("GuiObject") then
            order += 1
            child.LayoutOrder = order
        end
    end
end

normalizePage(tabFrames["Utilities"])
normalizePage(tabFrames["Fixes"])

applyThemeText(DeathBeamAllBtn)

applyThemeText(AuraLabel)

applyThemeText(RadiusBtn)

applyThemeText(SliderLabel)

applyThemeText(SliderTrack)

applyThemeText(AngleLabel)

applyThemeText(AngleTrack)

applyThemeText(MercyLabel)

applyThemeText(MercyRow)

AuraContainerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

SliderStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

AngleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

MercyContainerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

SelfHealAllStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

DeathBeamAllStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

RadiusStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
