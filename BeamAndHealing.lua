UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.H then
        isHoldingH = false
        if HealBeamVisual then
            HealBeamVisual:Destroy()
            HealBeamVisual = nil
        end
    elseif input.KeyCode == Enum.KeyCode.J then
        isHoldingJ = false
        if BeamVisual then
            BeamVisual:Destroy()
            BeamVisual = nil
        end
    end
end)


--// Heal Beam and Death Beam systems
function getMouse3DPosition()
    local mouseLocation = UserInputService:GetMouseLocation()
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    
    local ray = camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, HealBeamVisual, BeamVisual}
    
    local result = workspace:Raycast(ray.Origin, ray.Direction * 2048, raycastParams)
    if result then
        return result.Position
    else
        return ray.Origin + (ray.Direction * 2048)
    end
end

RunService.RenderStepped:Connect(function()
    if SelfHealEnabled then
        local mousePos = UserInputService:GetMouseLocation()
        Dot.Position = UDim2.new(0, mousePos.X, 0, mousePos.Y)
        Dot.Visible = true
    else
        Dot.Visible = false
    end
    
    if HealBeamEnabled and isHoldingH then
        local targetWorldPos = getMouse3DPosition()
        if targetWorldPos then
            if not HealBeamVisual then
                HealBeamVisual = Instance.new("Part")
                HealBeamVisual.Name = "HealBeamVisual"
                HealBeamVisual.Shape = Enum.PartType.Cylinder
                HealBeamVisual.Size = Vector3.new(2048, 50, 50)
                HealBeamVisual.Material = Enum.Material.Neon
                HealBeamVisual.Color = Color3.fromRGB(0, 170, 255)
                HealBeamVisual.Transparency = 0.8
                HealBeamVisual.Anchored = true
                HealBeamVisual.CanCollide = false
                HealBeamVisual.CanTouch = false
                HealBeamVisual.CanQuery = false
                HealBeamVisual.Parent = workspace
            end
            HealBeamVisual.CFrame = CFrame.new(targetWorldPos) * CFrame.Angles(0, 0, math.rad(90))
        end
    else
        if HealBeamVisual then
            HealBeamVisual:Destroy()
            HealBeamVisual = nil
        end
    end
    
    if DeathBeamEnabled and isHoldingJ then
        local targetWorldPos = getMouse3DPosition()
        if targetWorldPos then
            if not BeamVisual then
                BeamVisual = Instance.new("Part")
                BeamVisual.Name = "AuraBeamVisual"
                BeamVisual.Shape = Enum.PartType.Ball
                BeamVisual.Material = Enum.Material.Neon
                BeamVisual.Color = Color3.fromRGB(200, 0, 0)
                BeamVisual.Transparency = 0.85
                BeamVisual.Anchored = true
                BeamVisual.CanCollide = false
                BeamVisual.CanTouch = false
                BeamVisual.CanQuery = false
                BeamVisual.Parent = workspace
            end
            BeamVisual.Size = Vector3.new(DeathBeamRange * 2, DeathBeamRange * 2, DeathBeamRange * 2)
            BeamVisual.CFrame = CFrame.new(targetWorldPos) * CFrame.Angles(0, 0, math.rad(90))
        end
    else
        if BeamVisual then
            BeamVisual:Destroy()
            BeamVisual = nil
        end
    end
end)

--// Healing systems
HEAL_TOOLS = { "Medical Bow", "Recurve", "Vitabow" }

-- Shared rate limit and alternating mode for Self Heal and Heal Beam.
-- The first accepted healing event uses Regen.
HEAL_EVENT_INTERVAL = 0.32
lastHealingEventTime = -math.huge
lastHealingMode = nil

function fireHealingEvent(verifyHit, targetHumanoid)
    if not verifyHit or not verifyHit:IsA("RemoteEvent") or not verifyHit:IsDescendantOf(game) then
        return false
    end

    local tool = verifyHit.Parent
    local verifyFire = tool and tool:FindFirstChild("VerifyFire")

    if not verifyFire or not verifyFire:IsA("RemoteEvent") then
        return false
    end

    local now = os.clock()
    if now - lastHealingEventTime < HEAL_EVENT_INTERVAL then
        return false
    end

    local healingMode = (lastHealingMode == "Regen") and "Revival" or "Regen"

    local fired = pcall(function()
        verifyFire:FireServer(healingMode)

        task.wait(0.1)

        verifyHit:FireServer(
            targetHumanoid,
            vector.create(0, 0, 0),
            vector.create(0, 500, 0),
            healingMode
        )
    end)

    if fired then
        lastHealingEventTime = os.clock()
        lastHealingMode = healingMode
        return true
    end

    return false
end

task.spawn(function()
    while true do
        task.wait(0.05)
        if HealBeamEnabled and isHoldingH then
            local mouseWorldPos = getMouse3DPosition()
            if mouseWorldPos then
                local lowestHealthPlayer = nil
                local minHealth = math.huge
                
                for _, player in ipairs(Players:GetPlayers()) do
                    local char = player.Character
                    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    
                    if humanoid and hrp then
                        local distance = (hrp.Position - mouseWorldPos).Magnitude
                        if distance <= 25 then
                            if humanoid.Health < minHealth then
                                minHealth = humanoid.Health
                                lowestHealthPlayer = player
                            end
                        end
                    end
                end
                
                if lowestHealthPlayer and lowestHealthPlayer.Character then
                    local targetHumanoid = lowestHealthPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if targetHumanoid then
                        for _, player in ipairs(Players:GetPlayers()) do
                            local char = player.Character
                            local backpack = player:FindFirstChildOfClass("Backpack")
                            
                            for _, toolName in ipairs(HEAL_TOOLS) do
                                local tool = (char and char:FindFirstChild(toolName)) or (backpack and backpack:FindFirstChild(toolName))
                                local verifyHit = tool and tool:FindFirstChild("VerifyHit")
                                fireHealingEvent(verifyHit, targetHumanoid)
                            end
                        end
                    end
                end
            end
        end
    end
end)

function getDeathBeamTools()
    local availableTools = {}
    
    if DeathBeamAllEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            local char = player.Character
            if char then
                for _, toolName in ipairs(deathAuraTools) do
                    local tool = char:FindFirstChild(toolName)
                    if tool and tool:IsA("Tool") and tool:FindFirstChild("VerifyHit") then
                        table.insert(availableTools, tool)
                    end
                end
            end
        end
    else
        local char = LocalPlayer.Character
        if char then
            for _, toolName in ipairs(deathAuraTools) do
                local tool = char:FindFirstChild(toolName)
                if tool and tool:IsA("Tool") and tool:FindFirstChild("VerifyHit") then
                    table.insert(availableTools, tool)
                end
            end
        end
    end
    
    return availableTools
end

task.spawn(function()
    while true do
        task.wait(DEATH_TICK_RATE)
        
        if DeathBeamEnabled and isHoldingJ then
            local cursorPosition = getMouse3DPosition()
            local availableTools = getDeathBeamTools()
            
            if cursorPosition and #availableTools > 0 then
                local targetsInTickRange = {}
                
                for _, object in ipairs(workspace:GetChildren()) do
                    if object:IsA("Model") and not Players:GetPlayerFromCharacter(object) then
                        for _, descendant in ipairs(object:GetDescendants()) do
                            if descendant:IsA("Humanoid") and descendant.Health > 0 then
                                local parentModel = descendant.Parent
                                local enemyRoot = parentModel and (parentModel:FindFirstChild("HumanoidRootPart") or parentModel.PrimaryPart) 
                                    or object.PrimaryPart 
                                    or object:FindFirstChild("HumanoidRootPart")
                                
                                if enemyRoot then
                                    local distance = (cursorPosition - enemyRoot.Position).Magnitude
                                    if distance <= DeathBeamRange then
                                        table.insert(targetsInTickRange, descendant)
                                    end
                                end
                            end
                        end
                    end
                end
                 
                if #targetsInTickRange > 0 then
                    local spreadDuration = DEATH_TICK_RATE * 0.85
                    local spacingDelay = spreadDuration / #availableTools

                    for i, tool in ipairs(availableTools) do
                        task.spawn(function()
                            if i > 1 then
                                task.wait((i - 1) * spacingDelay)
                            end
                            
                            if not DeathBeamEnabled or not isHoldingJ then return end
                            
                            local verifyHit = tool:FindFirstChild("VerifyHit")
                            if verifyHit and verifyHit:IsA("RemoteEvent") then
                                local tickRandomNumber = math.random(1, 75000)
                                for _, enemyHumanoid in ipairs(targetsInTickRange) do
                                    if enemyHumanoid and enemyHumanoid.Parent and enemyHumanoid.Health > 0 then
                                        if tool.Name == "Stealth Knife" then
                                            verifyHit:FireServer(enemyHumanoid, tickRandomNumber, true)
                                        else
                                            verifyHit:FireServer(enemyHumanoid, tickRandomNumber)
                                        end
                                    end
                                end
                            end
                        end)
                    end
                end
            end
        end
    end
end)


task.spawn(function()
    while true do
        task.wait(0.05)
        if SelfHealEnabled and LocalPlayer.Character then
            local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                if SelfHealAllEnabled then
                    for _, player in ipairs(Players:GetPlayers()) do
                        local char = player.Character
                        local playerBackpack = player:FindFirstChildOfClass("Backpack")
                        
                        for _, toolName in ipairs(HEAL_TOOLS) do
                            local tool = (char and char:FindFirstChild(toolName)) or (playerBackpack and playerBackpack:FindFirstChild(toolName))
                            local verifyHit = tool and tool:FindFirstChild("VerifyHit")
                            if tool and (tool.Name == "Vitabow" or humanoid.Health < humanoid.MaxHealth) then
                                fireHealingEvent(verifyHit, humanoid)
                            end
                        end
                    end
                else
                    local backpack = LocalPlayer:FindFirstChild("Backpack")
                    if backpack then
                        for _, toolName in ipairs(HEAL_TOOLS) do
                            local tool = LocalPlayer.Character:FindFirstChild(toolName) or backpack:FindFirstChild(toolName)
                            local verifyHit = tool and tool:FindFirstChild("VerifyHit")
                            if tool and (tool.Name == "Vitabow" or humanoid.Health < humanoid.MaxHealth) then
                                fireHealingEvent(verifyHit, humanoid)
                            end
                        end
                    end
                end
            end
        end
    end
end)
