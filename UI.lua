function createToggleRow(parentPage, name, labelText, initialState, onClickCallback)
    local ToggleRow = Instance.new("TextButton")
    ToggleRow.Name, ToggleRow.Size, ToggleRow.BackgroundColor3, ToggleRow.BackgroundTransparency, ToggleRow.BorderSizePixel, ToggleRow.AutoButtonColor, ToggleRow.Text, ToggleRow.Parent = name .. "ToggleRow", THEME.Controls.RowSize, COLORS.RowBackground, THEME.Transparency.Row, 0, false, "", parentPage

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius, RowCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), ToggleRow
    
    local RowStroke = Instance.new("UIStroke")
    RowStroke.Color, RowStroke.Thickness, RowStroke.Transparency, RowStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, THEME.Transparency.Stroke, ToggleRow

    local RowPadding = Instance.new("UIPadding")
    RowPadding.PaddingLeft, RowPadding.PaddingRight, RowPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), ToggleRow

    local ToggleLabel = Instance.new("TextLabel")
    ToggleLabel.Size, ToggleLabel.BackgroundTransparency, ToggleLabel.Text, ToggleLabel.TextColor3, ToggleLabel.FontFace, ToggleLabel.TextSize, ToggleLabel.TextXAlignment, ToggleLabel.Parent = THEME.Controls.LabelSize, 1, labelText, COLORS.White, THEME.Typography.BodyFont, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, ToggleRow

    local StatusBox = Instance.new("Frame")
    StatusBox.Size, StatusBox.Position, StatusBox.BackgroundColor3, StatusBox.BackgroundTransparency, StatusBox.BorderSizePixel, StatusBox.Parent = THEME.Controls.StatusSize, THEME.Controls.StatusPosition, (initialState and COLORS.Purple or COLORS.Black), (initialState and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff), 0, ToggleRow

    local BoxCorner = Instance.new("UICorner")
    BoxCorner.CornerRadius, BoxCorner.Parent = UDim.new(0, THEME.Controls.StatusCornerRadius), StatusBox

    ToggleRow.MouseButton1Click:Connect(function()
        local newState = onClickCallback()
        StatusBox.BackgroundColor3 = newState and COLORS.Purple or COLORS.Black
        StatusBox.BackgroundTransparency = newState and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
    end)
    
    if name == "SelfHeal" then
        updateSelfHealUI = function()
            StatusBox.BackgroundColor3 = SelfHealEnabled and COLORS.Purple or COLORS.Black
            StatusBox.BackgroundTransparency = SelfHealEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
            Dot.Visible = SelfHealEnabled
        end
        Dot.Visible = initialState
    end
    
    return ToggleRow
end

createToggleRow(tabFrames["visual"], "RegularVisuals", "regular units", RegularVisualsEnabled, function()
    RegularVisualsEnabled = not RegularVisualsEnabled
    updateVisuals()
    return RegularVisualsEnabled
end)

createToggleRow(tabFrames["visual"], "MechanicalVisuals", "mechanical units", MechanicalVisualsEnabled, function()
    MechanicalVisualsEnabled = not MechanicalVisualsEnabled
    updateVisuals()
    return MechanicalVisualsEnabled
end)

createToggleRow(tabFrames["visual"], "Hitboxes", "hitboxes", HitboxesEnabled, function() 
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


createToggleRow(tabFrames["visual"], "AntiBlind", "anti blind", AntiBlindEnabled, function()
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
SelfHealContainer.Parent = tabFrames["toggles"]

SelfHealRow = createToggleRow(tabFrames["toggles"], "SelfHeal", "self heal", SelfHealEnabled, function() 
    SelfHealEnabled = not SelfHealEnabled 
    return SelfHealEnabled 
end)
SelfHealRow.Parent = SelfHealContainer
SelfHealRow.Size = THEME.Controls.RowWithSideButtonSize

SelfHealAllBtn = Instance.new("TextButton")
SelfHealAllBtn.Name = "SelfHealAllBtn"
SelfHealAllBtn.Size = THEME.Controls.SideButtonSize
SelfHealAllBtn.Position = THEME.Controls.SideButtonPosition
SelfHealAllBtn.BackgroundColor3 = (SelfHealAllEnabled and COLORS.Purple or COLORS.Black)
SelfHealAllBtn.BackgroundTransparency = SelfHealAllEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
SelfHealAllBtn.BorderSizePixel = 0
SelfHealAllBtn.Text = "all"
SelfHealAllBtn.TextColor3 = COLORS.White
SelfHealAllBtn.FontFace = THEME.Typography.ButtonFont
SelfHealAllBtn.TextSize = THEME.Typography.ButtonTextSize
SelfHealAllBtn.Parent = SelfHealContainer

SelfHealAllCorner = Instance.new("UICorner")
SelfHealAllCorner.CornerRadius = UDim.new(0, THEME.Controls.SideButtonCornerRadius)
SelfHealAllCorner.Parent = SelfHealAllBtn

SelfHealAllStroke = Instance.new("UIStroke")
SelfHealAllStroke.Color = COLORS.ActiveOutline
SelfHealAllStroke.Thickness = THEME.Controls.StrokeThickness
SelfHealAllStroke.Parent = SelfHealAllBtn

SelfHealAllBtn.MouseButton1Click:Connect(function()
    SelfHealAllEnabled = not SelfHealAllEnabled
    SelfHealAllBtn.BackgroundColor3 = SelfHealAllEnabled and COLORS.Purple or COLORS.Black
    SelfHealAllBtn.BackgroundTransparency = SelfHealAllEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
    SelfHealAllBtn.TextColor3 = COLORS.White
end)

createToggleRow(tabFrames["toggles"], "HealBeam", "heal beam", HealBeamEnabled, function() 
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
DeathBeamContainer.Parent = tabFrames["toggles"]

DeathBeamRow = createToggleRow(tabFrames["toggles"], "DeathBeam", "death beam", DeathBeamEnabled, function()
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
DeathBeamAllBtn.BackgroundColor3 = (DeathBeamAllEnabled and COLORS.Purple or COLORS.Black)
DeathBeamAllBtn.BackgroundTransparency = DeathBeamAllEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
DeathBeamAllBtn.BorderSizePixel = 0
DeathBeamAllBtn.Text = "all"
DeathBeamAllBtn.TextColor3 = COLORS.White
DeathBeamAllBtn.FontFace = THEME.Typography.ButtonFont
DeathBeamAllBtn.TextSize = THEME.Typography.ButtonTextSize
DeathBeamAllBtn.Parent = DeathBeamContainer

DeathBeamAllCorner = Instance.new("UICorner")
DeathBeamAllCorner.CornerRadius = UDim.new(0, THEME.Controls.SideButtonCornerRadius)
DeathBeamAllCorner.Parent = DeathBeamAllBtn

DeathBeamAllStroke = Instance.new("UIStroke")
DeathBeamAllStroke.Color = COLORS.ActiveOutline
DeathBeamAllStroke.Thickness = THEME.Controls.StrokeThickness
DeathBeamAllStroke.Parent = DeathBeamAllBtn

DeathBeamAllBtn.MouseButton1Click:Connect(function()
    DeathBeamAllEnabled = not DeathBeamAllEnabled
    DeathBeamAllBtn.BackgroundColor3 = DeathBeamAllEnabled and COLORS.Purple or COLORS.Black
    DeathBeamAllBtn.BackgroundTransparency = DeathBeamAllEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
    DeathBeamAllBtn.TextColor3 = COLORS.White
end)

createToggleRow(tabFrames["toggles"], "AutoQTE", "auto QTE", AutoQTEEnabled, function()
    AutoQTEEnabled = not AutoQTEEnabled
    return AutoQTEEnabled
end)

createToggleRow(tabFrames["mods"], "WeaponMod", "weapons [ x ]", WeaponModEnabled, function() WeaponModEnabled = not WeaponModEnabled return WeaponModEnabled end)

createToggleRow(tabFrames["mods"], "AutoParry", "auto parry", AutoParryEnabled, function()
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

createToggleRow(tabFrames["mods"], "Kaboom", "kaboom", KaboomEnabled, function()
    KaboomEnabled = not KaboomEnabled
    return KaboomEnabled
end)

createToggleRow(tabFrames["mods"], "AutoPlace", "auto place [ P ]", AutoPlaceEnabled, function()
    AutoPlaceEnabled = not AutoPlaceEnabled
    return AutoPlaceEnabled
end)


AuraContainer = Instance.new("Frame")
AuraContainer.Name, AuraContainer.Size, AuraContainer.BackgroundColor3, AuraContainer.BorderSizePixel, AuraContainer.LayoutOrder, AuraContainer.Parent = "AuraContainer", THEME.Controls.RowSize, COLORS.RowBackground, 0, 1, tabFrames["[ + ]"]
AuraContainer.BackgroundTransparency = THEME.Transparency.Row

AuraContainerCorner = Instance.new("UICorner")
AuraContainerCorner.CornerRadius, AuraContainerCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), AuraContainer
AuraContainerStroke = Instance.new("UIStroke")
AuraContainerStroke.Color, AuraContainerStroke.Thickness, AuraContainerStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, AuraContainer
AuraContainerStroke.Transparency = THEME.Transparency.Stroke

AuraRow = Instance.new("TextButton")
AuraRow.Name, AuraRow.Size, AuraRow.BackgroundTransparency, AuraRow.BorderSizePixel, AuraRow.AutoButtonColor, AuraRow.Text, AuraRow.Parent = "KillAuraToggleRow", THEME.Controls.RowWithSideButtonSize, 1, 0, false, "", AuraContainer

AuraPadding = Instance.new("UIPadding")
AuraPadding.PaddingLeft, AuraPadding.PaddingRight, AuraPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), AuraRow

AuraLabel = Instance.new("TextLabel")
AuraLabel.Size, AuraLabel.BackgroundTransparency, AuraLabel.Text, AuraLabel.TextColor3, AuraLabel.FontFace, AuraLabel.TextSize, AuraLabel.TextXAlignment, AuraLabel.Parent = THEME.Controls.LabelSize, 1, "killaura", COLORS.White, THEME.Typography.BodyFont, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, AuraRow

AuraStatusBox = Instance.new("Frame")
AuraStatusBox.Size, AuraStatusBox.Position, AuraStatusBox.BackgroundColor3, AuraStatusBox.BackgroundTransparency, AuraStatusBox.BorderSizePixel, AuraStatusBox.Parent = THEME.Controls.StatusSize, THEME.Controls.StatusPosition, (KillAuraEnabled and COLORS.Purple or COLORS.Black), (KillAuraEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff), 0, AuraRow

AuraBoxCorner = Instance.new("UICorner")
AuraBoxCorner.CornerRadius, AuraBoxCorner.Parent = UDim.new(0, THEME.Controls.StatusCornerRadius), AuraStatusBox

AuraRow.MouseButton1Click:Connect(function()
    KillAuraEnabled = not KillAuraEnabled
    AuraStatusBox.BackgroundColor3 = KillAuraEnabled and COLORS.Purple or COLORS.Black
    AuraStatusBox.BackgroundTransparency = KillAuraEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
    if not KillAuraEnabled then destroyVisualizer() end
end)


RadiusBtn = Instance.new("TextButton")
RadiusBtn.Name, RadiusBtn.Size, RadiusBtn.Position, RadiusBtn.BackgroundColor3, RadiusBtn.BackgroundTransparency, RadiusBtn.BorderSizePixel, RadiusBtn.Text, RadiusBtn.TextColor3, RadiusBtn.FontFace, RadiusBtn.TextSize, RadiusBtn.Parent = "MaxRadiusBtn", THEME.Controls.SideButtonSize, THEME.Controls.SideButtonPosition, (MaxRadiusEnabled and COLORS.Purple or COLORS.Black), (MaxRadiusEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff), 0, "5K", COLORS.White, THEME.Typography.ButtonFont, THEME.Typography.ButtonTextSize, AuraContainer

RadiusCorner = Instance.new("UICorner")
RadiusCorner.CornerRadius, RadiusCorner.Parent = UDim.new(0, THEME.Controls.SideButtonCornerRadius), RadiusBtn
RadiusStroke = Instance.new("UIStroke")
RadiusStroke.Color, RadiusStroke.Thickness, RadiusStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, RadiusBtn
RadiusStroke.Transparency = THEME.Transparency.Stroke

RadiusBtn.MouseButton1Click:Connect(function()
    MaxRadiusEnabled = not MaxRadiusEnabled
    RadiusBtn.BackgroundColor3 = MaxRadiusEnabled and COLORS.Purple or COLORS.Black
    RadiusBtn.BackgroundTransparency = MaxRadiusEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
    RadiusBtn.TextColor3 = COLORS.White
    if MaxRadiusEnabled then destroyVisualizer() end
end)

SliderRow = Instance.new("Frame")
SliderRow.Name, SliderRow.Size, SliderRow.BackgroundColor3, SliderRow.BorderSizePixel, SliderRow.LayoutOrder, SliderRow.Parent = "RangeSliderRow", THEME.Controls.RowSize, COLORS.RowBackground, 0, 2, tabFrames["[ + ]"]
SliderRow.BackgroundTransparency = THEME.Transparency.Row

SliderRowCorner = Instance.new("UICorner")
SliderRowCorner.CornerRadius, SliderRowCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), SliderRow
SliderStroke = Instance.new("UIStroke")
SliderStroke.Color, SliderStroke.Thickness, SliderStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, SliderRow
SliderStroke.Transparency = THEME.Transparency.Stroke

SliderRowPadding = Instance.new("UIPadding")
SliderRowPadding.PaddingLeft, SliderRowPadding.PaddingRight, SliderRowPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), SliderRow

SliderLabel = Instance.new("TextLabel")
SliderLabel.Size, SliderLabel.BackgroundTransparency, SliderLabel.Text, SliderLabel.TextColor3, SliderLabel.FontFace, SliderLabel.TextSize, SliderLabel.TextXAlignment, SliderLabel.Parent = THEME.Slider.LabelSize, 1, "range: " .. tostring(KillAuraRange), COLORS.White, THEME.Typography.BodyFont, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, SliderRow

SliderTrack = Instance.new("TextButton")
SliderTrack.Name, SliderTrack.Size, SliderTrack.Position, SliderTrack.BackgroundColor3, SliderTrack.BorderSizePixel, SliderTrack.Text, SliderTrack.Parent = "Track", THEME.Slider.TrackSize, THEME.Slider.TrackPosition, COLORS.SliderBar, 0, "", SliderRow

TrackCorner = Instance.new("UICorner")
TrackCorner.CornerRadius, TrackCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), SliderTrack

minRange, maxRange, isSliding = 5, 100, false
initialRatio = math.clamp((KillAuraRange - minRange) / (maxRange - minRange), 0, 1)

SliderFill = Instance.new("Frame")
SliderFill.Name, SliderFill.Size, SliderFill.BackgroundColor3, SliderFill.BorderSizePixel, SliderFill.Parent = "Fill", UDim2.new(initialRatio, 0, 1, 0), COLORS.SliderFill, 0, SliderTrack

FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius, FillCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), SliderFill


function updateSlider(input)
    local trackSize = SliderTrack.AbsoluteSize.X
    if trackSize > 0 then
        local relativeX = math.clamp((input.Position.X - SliderTrack.AbsolutePosition.X) / trackSize, 0, 1)
        SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
        local value = math.floor(minRange + (relativeX * (maxRange - minRange)))
        KillAuraRange = value
        SliderLabel.Text = "range: " .. tostring(value)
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
AngleSliderRow.Name, AngleSliderRow.Size, AngleSliderRow.BackgroundColor3, AngleSliderRow.BorderSizePixel, AngleSliderRow.LayoutOrder, AngleSliderRow.Parent = "AngleSliderRow", THEME.Controls.RowSize, COLORS.RowBackground, 0, 3, tabFrames["[ + ]"]
AngleSliderRow.BackgroundTransparency = THEME.Transparency.Row

AngleRowCorner = Instance.new("UICorner")
AngleRowCorner.CornerRadius, AngleRowCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), AngleSliderRow
AngleStroke = Instance.new("UIStroke")
AngleStroke.Color, AngleStroke.Thickness, AngleStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, AngleSliderRow
AngleStroke.Transparency = THEME.Transparency.Stroke

AngleRowPadding = Instance.new("UIPadding")
AngleRowPadding.PaddingLeft, AngleRowPadding.PaddingRight, AngleRowPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), AngleSliderRow

AngleLabel = Instance.new("TextLabel")
AngleLabel.Size, AngleLabel.BackgroundTransparency, AngleLabel.Text, AngleLabel.TextColor3, AngleLabel.FontFace, AngleLabel.TextSize, AngleLabel.TextXAlignment, AngleLabel.Parent = THEME.Slider.LabelSize, 1, "angle: " .. tostring(KillAuraAngle) .. "°", COLORS.White, THEME.Typography.BodyFont, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, AngleSliderRow

AngleTrack = Instance.new("TextButton")
AngleTrack.Name, AngleTrack.Size, AngleTrack.Position, AngleTrack.BackgroundColor3, AngleTrack.BorderSizePixel, AngleTrack.Text, AngleTrack.Parent = "Track", THEME.Slider.TrackSize, THEME.Slider.TrackPosition, COLORS.SliderBar, 0, "", AngleSliderRow

AngleTrackCorner = Instance.new("UICorner")
AngleTrackCorner.CornerRadius, AngleTrackCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), AngleTrack

minAngle, maxAngle, isAngleSliding = 1, 360, false
initialAngleRatio = math.clamp((KillAuraAngle - minAngle) / (maxAngle - minAngle), 0, 1)

AngleFill = Instance.new("Frame")
AngleFill.Name, AngleFill.Size, AngleFill.BackgroundColor3, AngleFill.BorderSizePixel, AngleFill.Parent = "Fill", UDim2.new(initialAngleRatio, 0, 1, 0), COLORS.SliderFill, 0, AngleTrack

AngleFillCorner = Instance.new("UICorner")
AngleFillCorner.CornerRadius, AngleFillCorner.Parent = UDim.new(0, THEME.Slider.CornerRadius), AngleFill

function updateAngleSlider(input)
    local trackSize = AngleTrack.AbsoluteSize.X
    if trackSize > 0 then
        local relativeX = math.clamp((input.Position.X - AngleTrack.AbsolutePosition.X) / trackSize, 0, 1)
        AngleFill.Size = UDim2.new(relativeX, 0, 1, 0)
        local value = math.floor(minAngle + (relativeX * (maxAngle - minAngle)))
        KillAuraAngle = value
        AngleLabel.Text = "angle: " .. tostring(value) .. "°"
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
MercyContainer.Name, MercyContainer.Size, MercyContainer.BackgroundColor3, MercyContainer.BorderSizePixel, MercyContainer.LayoutOrder, MercyContainer.Parent = "MercyContainer", THEME.Controls.RowSize, COLORS.RowBackground, 0, 4, tabFrames["[ + ]"]
MercyContainer.BackgroundTransparency = THEME.Transparency.Row

MercyContainerCorner = Instance.new("UICorner")
MercyContainerCorner.CornerRadius, MercyContainerCorner.Parent = UDim.new(0, THEME.Controls.RowCornerRadius), MercyContainer
MercyContainerStroke = Instance.new("UIStroke")
MercyContainerStroke.Color, MercyContainerStroke.Thickness, MercyContainerStroke.Parent = COLORS.ActiveOutline, THEME.Controls.StrokeThickness, MercyContainer
MercyContainerStroke.Transparency = THEME.Transparency.Stroke

MercyRow = Instance.new("TextButton")
MercyRow.Name, MercyRow.Size, MercyRow.BackgroundTransparency, MercyRow.BorderSizePixel, MercyRow.AutoButtonColor, MercyRow.Text, MercyRow.Parent = "MercyYourselfToggleRow", THEME.Controls.FullRowSize, 1, 0, false, "", MercyContainer

MercyPadding = Instance.new("UIPadding")
MercyPadding.PaddingLeft, MercyPadding.PaddingRight, MercyPadding.Parent = UDim.new(0, THEME.Controls.HorizontalPadding), UDim.new(0, THEME.Controls.HorizontalPadding), MercyRow

MercyLabel = Instance.new("TextLabel")
MercyLabel.Size, MercyLabel.BackgroundTransparency, MercyLabel.Text, MercyLabel.TextColor3, MercyLabel.FontFace, MercyLabel.TextSize, MercyLabel.TextXAlignment, MercyLabel.Parent = THEME.Controls.LabelSize, 1, "mercy yourself", COLORS.White, THEME.Typography.BodyFont, THEME.Typography.BodyTextSize, Enum.TextXAlignment.Left, MercyRow

MercyStatusBox = Instance.new("Frame")
MercyStatusBox.Size, MercyStatusBox.Position, MercyStatusBox.BackgroundColor3, MercyStatusBox.BackgroundTransparency, MercyStatusBox.BorderSizePixel, MercyStatusBox.Parent = THEME.Controls.StatusSize, THEME.Controls.StatusPosition, (MercyYourselfEnabled and COLORS.Purple or COLORS.Black), (MercyYourselfEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff), 0, MercyRow

MercyBoxCorner = Instance.new("UICorner")
MercyBoxCorner.CornerRadius, MercyBoxCorner.Parent = UDim.new(0, THEME.Controls.StatusCornerRadius), MercyStatusBox

MercyRow.MouseButton1Click:Connect(function()
    MercyYourselfEnabled = not MercyYourselfEnabled
    MercyStatusBox.BackgroundColor3 = MercyYourselfEnabled and COLORS.Purple or COLORS.Black
    MercyStatusBox.BackgroundTransparency = MercyYourselfEnabled and THEME.Transparency.ToggleOn or THEME.Transparency.ToggleOff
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
