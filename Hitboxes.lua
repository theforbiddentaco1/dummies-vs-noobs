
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

-- Check whether an instance or any of its ancestors has Chassis in its name.
local function isChassisExcluded(instance)
    local current = instance

    while current and current ~= workspace do
        if string.find(current.Name:lower(), "chassis", 1, true) then
            return true
        end

        current = current.Parent
    end

    return false
end

-- Remove any 4xDamageHeadshot parts entering MouseTargetFilterStorage.
local function removeStorageHeadshots(storage)
    if not storage then return end

    for _, descendant in ipairs(storage:GetDescendants()) do
        if descendant.Name == "4xDamageHeadshot" then
            descendant:Destroy()
        end
    end
end

local function setupStorageListener()
    local storage = workspace:FindFirstChild("MouseTargetFilterStorage")
    if not storage then return end

    removeStorageHeadshots(storage)

    storage.DescendantAdded:Connect(function(descendant)
        if descendant.Name == "4xDamageHeadshot" then
            descendant:Destroy()
        end
    end)
end

adjustHitboxesAndHead = function(instance)
    local function apply()
        if not HitboxesEnabled or not instance or not instance.Parent then return end

        if not instance:IsA("Model") then return end
        if Players:GetPlayerFromCharacter(instance) then return end
        if isChassisExcluded(instance) then return end

        local targetFilterStorage = workspace:FindFirstChild("MouseTargetFilterStorage")

        -- Completely exclude models inside MouseTargetFilterStorage.
        if targetFilterStorage and (instance == targetFilterStorage or instance:IsDescendantOf(targetFilterStorage)) then
            return
        end

        if instance.Name == "Hermes" or instance:IsDescendantOf(workspace:FindFirstChild("Hermes") or instance) then return end

        if instance:FindFirstChildOfClass("Humanoid") then
            local isLandmine = (instance.Name == "Landmine")

            for _, descendant in ipairs(instance:GetDescendants()) do

                -- Never modify anything inside MouseTargetFilterStorage or Chassis.
                if targetFilterStorage and descendant:IsDescendantOf(targetFilterStorage) then
                    continue
                end

                if isChassisExcluded(descendant) then
                    continue
                end

                if descendant:IsA("BasePart") then

                    if descendant.Name == "Head" then
                        local head = descendant
                        local parentModel = head:FindFirstAncestorOfClass("Model")

                        if parentModel then
                            local existingHitbox

                            for _, child in ipairs(parentModel:GetChildren()) do
                                if child:IsA("BasePart") and child.Name == "4xDamageHeadshot" then
                                    local existingWeld = child:FindFirstChildOfClass("Weld")

                                    if existingWeld and existingWeld.Part0 == child and existingWeld.Part1 == head then
                                        existingHitbox = child
                                        break
                                    end
                                end
                            end

                            if not existingHitbox then
                                local hitbox = Instance.new("Part")
                                hitbox.Name = "4xDamageHeadshot"
                                hitbox.Size = Vector3.new(6, 6, 6)
                                hitbox.Shape = Enum.PartType.Ball
                                hitbox.Material = Enum.Material.Neon
                                hitbox.Color = Color3.fromRGB(255, 170, 255)
                                hitbox.Transparency = 0.9
                                hitbox.Anchored = false
                                hitbox.CanCollide = false
                                hitbox.CanQuery = true
                                hitbox.Massless = true
                                hitbox.CFrame = head.CFrame
                                hitbox.Parent = parentModel

                                local weld = Instance.new("Weld")
                                weld.Part0 = hitbox
                                weld.Part1 = head
                                weld.Parent = hitbox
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

                    if descendant.Name == "Hitbox"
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

-- Set up the storage exclusion and deletion listener.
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
        end

        task.wait(3)
    end
end)

function monitorOtherPlayers()
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(character)
            resizeButterzone(character)
        end)
    end)

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            resizeButterzone(player.Character)
        end
    end
end

task.spawn(monitorTools)
task.spawn(monitorOtherPlayers)
