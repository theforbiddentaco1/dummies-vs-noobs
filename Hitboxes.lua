resizeButterzone = function(character)
    local function apply()
        if not HitboxesEnabled or not character or not character.Parent then return end
        if character.Name == "Hermes" or character:IsDescendantOf(workspace:FindFirstChild("Hermes") or character) then return end

        local butterzone = character:FindFirstChild("Butterzone")
        if butterzone and butterzone:IsA("BasePart") then
            butterzone.Size, butterzone.Shape, butterzone.Transparency, butterzone.CanCollide = Vector3.new(9, 10.5, 9), Enum.PartType.Block, 0.95, false
        end
    end
    task.wait(0.05)
    apply()
end

function monitorTools()
    while true do
        task.wait(0.2)
        if HitboxesEnabled and LocalPlayer.Character then
            local equippedTool = LocalPlayer.Character:FindFirstChildOfClass("Tool")

            if equippedTool and table.find(HEAL_TOOLS, equippedTool.Name) then
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then 
                        task.spawn(resizeButterzone, player.Character) 
                    end
                end
            end
        end
    end
end

adjustHitboxesAndHead = function(instance)
    local function apply()
        if not HitboxesEnabled or not instance or not instance.Parent then return end

        -- Never resize or rename any player's character parts.
        if not instance:IsA("Model") then return end
        if Players:GetPlayerFromCharacter(instance) then return end

        if instance.Name == "Hermes" or instance:IsDescendantOf(workspace:FindFirstChild("Hermes") or instance) then return end

        local targetFilterStorage = workspace:FindFirstChild("MouseTargetFilterStorage")

        if instance:FindFirstChildOfClass("Humanoid") then
            local isLandmine = (instance.Name == "Landmine")

            for _, descendant in ipairs(instance:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    if descendant.Name == "Head" then
                        if targetFilterStorage and (descendant:IsDescendantOf(targetFilterStorage) or instance:IsDescendantOf(targetFilterStorage)) then
                            descendant.Size = Vector3.new(2, 1, 1)
                            descendant.CanCollide = false
                            descendant.Transparency = 0.91
                        else
                            local parent = descendant.Parent
                            if parent ~= LocalPlayer.Character and parent and parent.Name ~= "APU" then
                                if Players:GetPlayerFromCharacter(parent) then
                                elseif parent.Parent and parent.Parent.Name == "APU" and parent.Name == "Pilot" then
                                    descendant.Transparency = 0.75
                                    descendant.Size = Vector3.new(5, 5, 5)
                                    descendant.CanCollide = false
                                else
                                    descendant.Transparency = 0.91
                                    descendant.Size = Vector3.new(4.5, 4.5, 4.5)
                                    descendant.CanCollide = false
                                end
                            end
                        end

                    elseif descendant.Name == "Hitbox" then
                        if descendant.Parent and descendant.Parent.Name ~= "APU" and descendant.Parent.Name ~= "Shield" then
                            if isLandmine then
                                descendant.Size = Vector3.new(1, 1, 1)
                                descendant.Transparency = 0.8
                                descendant.Color = Color3.fromRGB(255, 0, 0)
                                descendant.Material = Enum.Material.Neon
                                descendant.CanCollide = false
                            else
                                descendant.Size = Vector3.new(6, 7, 6)
                                descendant.Transparency = 0.75
                                descendant.CanCollide = false
                            end
                        end

                    elseif descendant.Name:match("^GunBase%d$") then
                        descendant.Size = Vector3.new(9, 9, 9)
                        descendant.Transparency = 0.5
                        descendant.CanCollide = false
                    end

                    -- Keep renamed and previously renamed hitbox parts transparent and collisionless.
                    if descendant.Name == "Head"
                        or descendant.Name == "Hitbox"
                        or descendant.Name == "4xDamageHeadshot" then

                        descendant.Transparency = math.max(descendant.Transparency, 0.75)
                        descendant.CanCollide = false
                    end
                end

                if descendant:IsA("BasePart") and descendant.Name == "Shield" and instance.Name == "Shielder" then
                    descendant.CanQuery = false
                end

                if descendant:IsA("BasePart") and (descendant.Name == "kneeguard2s" or descendant.Name == "Hitbox") then
                    descendant.Name = "4xDamageHeadshot"
                end
            end
        end
    end
    apply()
end

workspace.ChildAdded:Connect(function(instance)
    if instance:IsA("Model") then 
        task.wait(0.4) 
        adjustHitboxesAndHead(instance) 
    end
end)

function setupStorageListener()
    local storage = workspace:FindFirstChild("MouseTargetFilterStorage")
    if storage then
        storage.ChildAdded:Connect(function(instance)
            if instance:IsA("Model") then
                adjustHitboxesAndHead(instance)
            end
        end)
    end
end

setupStorageListener()
workspace.ChildAdded:Connect(function(child)
    if child.Name == "MouseTargetFilterStorage" then
        setupStorageListener()
    end
end)

task.spawn(function()
    while true do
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
        end
        task.wait(3)
    end
end)

function monitorOtherPlayers()
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(character) resizeButterzone(character) end)
    end)
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then resizeButterzone(player.Character) end
    end
end

task.spawn(monitorTools)
task.spawn(monitorOtherPlayers)
