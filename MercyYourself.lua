function findMercyKillTool()
    local myCharacter = LocalPlayer.Character
    local myTool = (myCharacter and myCharacter:FindFirstChild("Mercy Kill")) 
        or (LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild("Mercy Kill"))
        
    if myTool and myTool:FindFirstChild("VerifyHit") then
        return myTool
    end
    
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= LocalPlayer then
            local char = otherPlayer.Character
            local otherTool = (char and char:FindFirstChild("Mercy Kill")) 
                or (otherPlayer:FindFirstChild("Backpack") and otherPlayer.Backpack:FindFirstChild("Mercy Kill"))
                
            if otherTool and otherTool:FindFirstChild("VerifyHit") then
                return otherTool
            end
        end
    end
    
    return nil
end

function fireMercyRemoteEvent()
    local character = LocalPlayer.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local targetTool = findMercyKillTool()
    
    if targetTool then
        local args = {
            [1] = 200,
            [2] = hrp.Position
        }
        targetTool.VerifyHit:FireServer(unpack(args))
    end
end

function resetMercySequence()
    isMercyProcessing = false
    if mercyAttributeConnection then
        mercyAttributeConnection:Disconnect()
        mercyAttributeConnection = nil
    end
end

function setupMercyAttributeListener(character)
    if mercyAttributeConnection then mercyAttributeConnection:Disconnect() end
    
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return end

    local isNilLoopRunning = false

    local function checkNilMultiplier()
        if humanoid:GetAttribute("MercyKill_DamageMultiplier") == nil then
            if isNilLoopRunning then return end
            isNilLoopRunning = true

            task.spawn(function()
                task.wait(0.5) 
                
                while MercyYourselfEnabled and character:IsDescendantOf(game) and humanoid:GetAttribute("MercyKill_DamageMultiplier") == nil do
                    local myHumanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if not myHumanoid or myHumanoid.Health <= 0 then
                        break
                    end

                    fireMercyRemoteEvent()
                    task.wait(3) 
                end
                isNilLoopRunning = false
            end)
        end
    end

    checkNilMultiplier()

    mercyAttributeConnection = humanoid:GetAttributeChangedSignal("MercyKill_DamageMultiplier"):Connect(function()
        if not MercyYourselfEnabled or not character:IsDescendantOf(game) then 
            resetMercySequence()
            return 
        end

        local myHumanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if not myHumanoid or myHumanoid.Health <= 0 then
            return
        end

        local currentMultiplier = humanoid:GetAttribute("MercyKill_DamageMultiplier")
        
        if currentMultiplier == nil then
            checkNilMultiplier()
        elseif currentMultiplier > 0.999 and not isMercyProcessing then
            isMercyProcessing = true
            
            task.wait(0.5)
            
            local recheckMultiplier = humanoid:GetAttribute("MercyKill_DamageMultiplier")
            if recheckMultiplier ~= nil and recheckMultiplier > 0.999 then
                if MercyYourselfEnabled and character:IsDescendantOf(game) then
                    if myHumanoid and myHumanoid.Health > 0 then
                        fireMercyRemoteEvent()
                    end
                end
            end
            
            isMercyProcessing = false
        end
    end)
end
