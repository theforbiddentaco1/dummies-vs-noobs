function createToggleRow(parentPage, name, labelText, initialState, onClickCallback)
    local ToggleRow = Instance.new("TextButton")
    ToggleRow.Name, ToggleRow.Size, ToggleRow.BackgroundColor3, ToggleRow.BorderSizePixel, ToggleRow.AutoButtonColor, ToggleRow.Text, ToggleRow.Parent = name .. "ToggleRow", UDim2.new(1, -6, 0, 35), COLORS.RowBackground, 0, false, "", parentPage

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius, RowCorner.Parent = UDim.new(0, 6), ToggleRow
    
    local RowStroke = Instance.new("UIStroke")
    RowStroke.Color, RowStroke.Thickness, RowStroke.Parent = COLORS.ActiveOutline, 1, ToggleRow

    local RowPadding = Instance.new("UIPadding")
    RowPadding.PaddingLeft, RowPadding.PaddingRight, RowPadding.Parent = UDim.new(0, 10), UDim.new(0, 10), ToggleRow

    local ToggleLabel = Instance.new("TextLabel")
    ToggleLabel.Size, ToggleLabel.BackgroundTransparency, ToggleLabel.Text, ToggleLabel.TextColor3, ToggleLabel.Font, ToggleLabel.TextSize, ToggleLabel.TextXAlignment, ToggleLabel.Parent = UDim2.new(0.7, 0, 1, 0), 1, labelText, COLORS.Text, Enum.Font.GothamMedium, 14, Enum.TextXAlignment.Left, ToggleRow

    local StatusBox = Instance.new("Frame")
    StatusBox.Size, StatusBox.Position, StatusBox.BackgroundColor3, StatusBox.BorderSizePixel, StatusBox.Parent = UDim2.new(0, 16, 0, 16), UDim2.new(1, -16, 0.5, -8), (initialState and COLORS.ToggleOn or COLORS.ToggleOff), 0, ToggleRow

    local BoxCorner = Instance.new("UICorner")
    BoxCorner.CornerRadius, BoxCorner.Parent = UDim.new(0, 4), StatusBox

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
SelfHealContainer.Size = UDim2.new(1, -6, 0, 35)
SelfHealContainer.BackgroundTransparency = 1
SelfHealContainer.Parent = tabFrames["toggles"]

SelfHealRow = createToggleRow(tabFrames["toggles"], "SelfHeal", "self heal", SelfHealEnabled, function() 
    SelfHealEnabled = not SelfHealEnabled 
    return SelfHealEnabled 
end)
SelfHealRow.Parent = SelfHealContainer
SelfHealRow.Size = UDim2.new(1, -50, 1, 0)

SelfHealAllBtn = Instance.new("TextButton")
SelfHealAllBtn.Name = "SelfHealAllBtn"
SelfHealAllBtn.Size = UDim2.new(0, 44, 1, 0)
SelfHealAllBtn.Position = UDim2.new(1, -44, 0, 0)
SelfHealAllBtn.BackgroundColor3 = (SelfHealAllEnabled and COLORS.White or COLORS.Black)
SelfHealAllBtn.BorderSizePixel = 0
SelfHealAllBtn.Text = "all"
SelfHealAllBtn.TextColor3 = (SelfHealAllEnabled and COLORS.Black or COLORS.Text)
SelfHealAllBtn.Font = Enum.Font.GothamBold
SelfHealAllBtn.TextSize = 12
SelfHealAllBtn.Parent = SelfHealContainer

SelfHealAllCorner = Instance.new("UICorner")
SelfHealAllCorner.CornerRadius = UDim.new(0, 4)
SelfHealAllCorner.Parent = SelfHealAllBtn

SelfHealAllStroke = Instance.new("UIStroke")
SelfHealAllStroke.Color = COLORS.ActiveOutline
SelfHealAllStroke.Thickness = 1
SelfHealAllStroke.Parent = SelfHealAllBtn

SelfHealAllBtn.MouseButton1Click:Connect(function()
    SelfHealAllEnabled = not SelfHealAllEnabled
    SelfHealAllBtn.BackgroundColor3 = SelfHealAllEnabled and COLORS.White or COLORS.Black
    SelfHealAllBtn.TextColor3 = SelfHealAllEnabled and COLORS.Black or COLORS.Text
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
DeathBeamContainer.Size = UDim2.new(1, -6, 0, 35)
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
DeathBeamRow.Size = UDim2.new(1, -50, 1, 0)

DeathBeamAllBtn = Instance.new("TextButton")
DeathBeamAllBtn.Name = "DeathBeamAllBtn"
DeathBeamAllBtn.Size = UDim2.new(0, 44, 1, 0)
DeathBeamAllBtn.Position = UDim2.new(1, -44, 0, 0)
DeathBeamAllBtn.BackgroundColor3 = (DeathBeamAllEnabled and COLORS.White or COLORS.Black)
DeathBeamAllBtn.BorderSizePixel = 0
DeathBeamAllBtn.Text = "all"
DeathBeamAllBtn.TextColor3 = (DeathBeamAllEnabled and COLORS.Black or COLORS.Text)
DeathBeamAllBtn.Font = Enum.Font.GothamBold
DeathBeamAllBtn.TextSize = 12
DeathBeamAllBtn.Parent = DeathBeamContainer

DeathBeamAllCorner = Instance.new("UICorner")
DeathBeamAllCorner.CornerRadius = UDim.new(0, 4)
DeathBeamAllCorner.Parent = DeathBeamAllBtn

DeathBeamAllStroke = Instance.new("UIStroke")
DeathBeamAllStroke.Color = COLORS.ActiveOutline
DeathBeamAllStroke.Thickness = 1
DeathBeamAllStroke.Parent = DeathBeamAllBtn

DeathBeamAllBtn.MouseButton1Click:Connect(function()
    DeathBeamAllEnabled = not DeathBeamAllEnabled
    DeathBeamAllBtn.BackgroundColor3 = DeathBeamAllEnabled and COLORS.White or COLORS.Black
    DeathBeamAllBtn.TextColor3 = DeathBeamAllEnabled and COLORS.Black or COLORS.Text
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
AuraContainer.Name, AuraContainer.Size, AuraContainer.BackgroundColor3, AuraContainer.BorderSizePixel, AuraContainer.LayoutOrder, AuraContainer.Parent = "AuraContainer", UDim2.new(1, -6, 0, 35), COLORS.RowBackground, 0, 1, tabFrames["[ + ]"]

AuraContainerCorner = Instance.new("UICorner")
AuraContainerCorner.CornerRadius, AuraContainerCorner.Parent = UDim.new(0, 6), AuraContainer
AuraContainerStroke = Instance.new("UIStroke")
AuraContainerStroke.Color, AuraContainerStroke.Thickness, AuraContainerStroke.Parent = COLORS.ActiveOutline, 1, AuraContainer

AuraRow = Instance.new("TextButton")
AuraRow.Name, AuraRow.Size, AuraRow.BackgroundTransparency, AuraRow.BorderSizePixel, AuraRow.AutoButtonColor, AuraRow.Text, AuraRow.Parent = "KillAuraToggleRow", UDim2.new(1, -50, 1, 0), 1, 0, false, "", AuraContainer

AuraPadding = Instance.new("UIPadding")
AuraPadding.PaddingLeft, AuraPadding.PaddingRight, AuraPadding.Parent = UDim.new(0, 10), UDim.new(0, 10), AuraRow

AuraLabel = Instance.new("TextLabel")
AuraLabel.Size, AuraLabel.BackgroundTransparency, AuraLabel.Text, AuraLabel.TextColor3, AuraLabel.Font, AuraLabel.TextSize, AuraLabel.TextXAlignment, AuraLabel.Parent = UDim2.new(0.7, 0, 1, 0), 1, "killaura", COLORS.Text, Enum.Font.GothamMedium, 14, Enum.TextXAlignment.Left, AuraRow

AuraStatusBox = Instance.new("Frame")
AuraStatusBox.Size, AuraStatusBox.Position, AuraStatusBox.BackgroundColor3, AuraStatusBox.BorderSizePixel, AuraStatusBox.Parent = UDim2.new(0, 16, 0, 16), UDim2.new(1, -16, 0.5, -8), (KillAuraEnabled and COLORS.ToggleOn or COLORS.ToggleOff), 0, AuraRow

AuraBoxCorner = Instance.new("UICorner")
AuraBoxCorner.CornerRadius, AuraBoxCorner.Parent = UDim.new(0, 4), AuraStatusBox

AuraRow.MouseButton1Click:Connect(function()
    KillAuraEnabled = not KillAuraEnabled
    AuraStatusBox.BackgroundColor3 = KillAuraEnabled and COLORS.ToggleOn or COLORS.ToggleOff
    if not KillAuraEnabled then destroyVisualizer() end
end)


RadiusBtn = Instance.new("TextButton")
RadiusBtn.Name, RadiusBtn.Size, RadiusBtn.Position, RadiusBtn.BackgroundColor3, RadiusBtn.BorderSizePixel, RadiusBtn.Text, RadiusBtn.TextColor3, RadiusBtn.Font, RadiusBtn.TextSize, RadiusBtn.Parent = "MaxRadiusBtn", UDim2.new(0, 44, 1, 0), UDim2.new(1, -44, 0, 0), (MaxRadiusEnabled and COLORS.White or COLORS.Black), 0, "5K", (MaxRadiusEnabled and COLORS.Black or COLORS.Text), Enum.Font.GothamBold, 12, AuraContainer

RadiusCorner = Instance.new("UICorner")
RadiusCorner.CornerRadius, RadiusCorner.Parent = UDim.new(0, 4), RadiusBtn
RadiusStroke = Instance.new("UIStroke")
RadiusStroke.Color, RadiusStroke.Thickness, RadiusStroke.Parent = COLORS.ActiveOutline, 1, RadiusBtn

RadiusBtn.MouseButton1Click:Connect(function()
    MaxRadiusEnabled = not MaxRadiusEnabled
    RadiusBtn.BackgroundColor3 = MaxRadiusEnabled and COLORS.White or COLORS.Black
    RadiusBtn.TextColor3 = MaxRadiusEnabled and COLORS.Black or COLORS.Text
    if MaxRadiusEnabled then destroyVisualizer() end
end)

SliderRow = Instance.new("Frame")
SliderRow.Name, SliderRow.Size, SliderRow.BackgroundColor3, SliderRow.BorderSizePixel, SliderRow.LayoutOrder, SliderRow.Parent = "RangeSliderRow", UDim2.new(1, -6, 0, 35), COLORS.RowBackground, 0, 2, tabFrames["[ + ]"]

SliderRowCorner = Instance.new("UICorner")
SliderRowCorner.CornerRadius, SliderRowCorner.Parent = UDim.new(0, 6), SliderRow
SliderStroke = Instance.new("UIStroke")
SliderStroke.Color, SliderStroke.Thickness, SliderStroke.Parent = COLORS.ActiveOutline, 1, SliderRow

SliderRowPadding = Instance.new("UIPadding")
SliderRowPadding.PaddingLeft, SliderRowPadding.PaddingRight, SliderRowPadding.Parent = UDim.new(0, 10), UDim.new(0, 10), SliderRow

SliderLabel = Instance.new("TextLabel")
SliderLabel.Size, SliderLabel.BackgroundTransparency, SliderLabel.Text, SliderLabel.TextColor3, SliderLabel.Font, SliderLabel.TextSize, SliderLabel.TextXAlignment, SliderLabel.Parent = UDim2.new(0.3, 0, 1, 0), 1, "range: " .. tostring(KillAuraRange), COLORS.Text, Enum.Font.GothamMedium, 14, Enum.TextXAlignment.Left, SliderRow

SliderTrack = Instance.new("TextButton")
SliderTrack.Name, SliderTrack.Size, SliderTrack.Position, SliderTrack.BackgroundColor3, SliderTrack.BorderSizePixel, SliderTrack.Text, SliderTrack.Parent = "Track", UDim2.new(0.7, 0, 0, 11), UDim2.new(0.3, 0, 0.5, -5), COLORS.SliderBar, 0, "", SliderRow

TrackCorner = Instance.new("UICorner")
TrackCorner.CornerRadius, TrackCorner.Parent = UDim.new(0, 4), SliderTrack

minRange, maxRange, isSliding = 5, 100, false
initialRatio = math.clamp((KillAuraRange - minRange) / (maxRange - minRange), 0, 1)

SliderFill = Instance.new("Frame")
SliderFill.Name, SliderFill.Size, SliderFill.BackgroundColor3, SliderFill.BorderSizePixel, SliderFill.Parent = "Fill", UDim2.new(initialRatio, 0, 1, 0), COLORS.SliderFill, 0, SliderTrack

FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius, FillCorner.Parent = UDim.new(0, 4), SliderFill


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
AngleSliderRow.Name, AngleSliderRow.Size, AngleSliderRow.BackgroundColor3, AngleSliderRow.BorderSizePixel, AngleSliderRow.LayoutOrder, AngleSliderRow.Parent = "AngleSliderRow", UDim2.new(1, -6, 0, 35), COLORS.RowBackground, 0, 3, tabFrames["[ + ]"]

AngleRowCorner = Instance.new("UICorner")
AngleRowCorner.CornerRadius, AngleRowCorner.Parent = UDim.new(0, 6), AngleSliderRow
AngleStroke = Instance.new("UIStroke")
AngleStroke.Color, AngleStroke.Thickness, AngleStroke.Parent = COLORS.ActiveOutline, 1, AngleSliderRow

AngleRowPadding = Instance.new("UIPadding")
AngleRowPadding.PaddingLeft, AngleRowPadding.PaddingRight, AngleRowPadding.Parent = UDim.new(0, 10), UDim.new(0, 10), AngleSliderRow

AngleLabel = Instance.new("TextLabel")
AngleLabel.Size, AngleLabel.BackgroundTransparency, AngleLabel.Text, AngleLabel.TextColor3, AngleLabel.Font, AngleLabel.TextSize, AngleLabel.TextXAlignment, AngleLabel.Parent = UDim2.new(0.3, 0, 1, 0), 1, "angle: " .. tostring(KillAuraAngle) .. "°", COLORS.Text, Enum.Font.GothamMedium, 14, Enum.TextXAlignment.Left, AngleSliderRow

AngleTrack = Instance.new("TextButton")
AngleTrack.Name, AngleTrack.Size, AngleTrack.Position, AngleTrack.BackgroundColor3, AngleTrack.BorderSizePixel, AngleTrack.Text, AngleTrack.Parent = "Track", UDim2.new(0.7, 0, 0, 11), UDim2.new(0.3, 0, 0.5, -5), COLORS.SliderBar, 0, "", AngleSliderRow

AngleTrackCorner = Instance.new("UICorner")
AngleTrackCorner.CornerRadius, AngleTrackCorner.Parent = UDim.new(0, 4), AngleTrack

minAngle, maxAngle, isAngleSliding = 1, 360, false
initialAngleRatio = math.clamp((KillAuraAngle - minAngle) / (maxAngle - minAngle), 0, 1)

AngleFill = Instance.new("Frame")
AngleFill.Name, AngleFill.Size, AngleFill.BackgroundColor3, AngleFill.BorderSizePixel, AngleFill.Parent = "Fill", UDim2.new(initialAngleRatio, 0, 1, 0), COLORS.SliderFill, 0, AngleTrack

AngleFillCorner = Instance.new("UICorner")
AngleFillCorner.CornerRadius, AngleFillCorner.Parent = UDim.new(0, 4), AngleFill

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
MercyContainer.Name, MercyContainer.Size, MercyContainer.BackgroundColor3, MercyContainer.BorderSizePixel, MercyContainer.LayoutOrder, MercyContainer.Parent = "MercyContainer", UDim2.new(1, -6, 0, 35), COLORS.RowBackground, 0, 4, tabFrames["[ + ]"]

MercyContainerCorner = Instance.new("UICorner")
MercyContainerCorner.CornerRadius, MercyContainerCorner.Parent = UDim.new(0, 6), MercyContainer
MercyContainerStroke = Instance.new("UIStroke")
MercyContainerStroke.Color, MercyContainerStroke.Thickness, MercyContainerStroke.Parent = COLORS.ActiveOutline, 1, MercyContainer

MercyRow = Instance.new("TextButton")
MercyRow.Name, MercyRow.Size, MercyRow.BackgroundTransparency, MercyRow.BorderSizePixel, MercyRow.AutoButtonColor, MercyRow.Text, MercyRow.Parent = "MercyYourselfToggleRow", UDim2.new(1, 0, 1, 0), 1, 0, false, "", MercyContainer

MercyPadding = Instance.new("UIPadding")
MercyPadding.PaddingLeft, MercyPadding.PaddingRight, MercyPadding.Parent = UDim.new(0, 10), UDim.new(0, 10), MercyRow

MercyLabel = Instance.new("TextLabel")
MercyLabel.Size, MercyLabel.BackgroundTransparency, MercyLabel.Text, MercyLabel.TextColor3, MercyLabel.Font, MercyLabel.TextSize, MercyLabel.TextXAlignment, MercyLabel.Parent = UDim2.new(0.7, 0, 1, 0), 1, "mercy yourself", COLORS.Text, Enum.Font.GothamMedium, 14, Enum.TextXAlignment.Left, MercyRow

MercyStatusBox = Instance.new("Frame")
MercyStatusBox.Size, MercyStatusBox.Position, MercyStatusBox.BackgroundColor3, MercyStatusBox.BorderSizePixel, MercyStatusBox.Parent = UDim2.new(0, 16, 0, 16), UDim2.new(1, -16, 0.5, -8), (MercyYourselfEnabled and COLORS.ToggleOn or COLORS.ToggleOff), 0, MercyRow

MercyBoxCorner = Instance.new("UICorner")
MercyBoxCorner.CornerRadius, MercyBoxCorner.Parent = UDim.new(0, 4), MercyStatusBox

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
