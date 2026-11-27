--// Automatic placement helpers
function getTargets(folderName, itemName)
    local targets = {}
    local map = workspace:FindFirstChild("Map")
    if not map then return targets end

    if folderName == "" then
        for _, child in ipairs(map:GetChildren()) do
            if child and child.Name == itemName then
                table.insert(targets, child)
            end
        end
    else
        local parentFolder = map:FindFirstChild(folderName)
        if parentFolder then
            for _, child in ipairs(parentFolder:GetChildren()) do
                if child and child.Name == itemName then
                    table.insert(targets, child)
                end
            end
        end
    end

    return targets
end

function findRemotes(toolName, container, remoteList)
    if not container or not container:IsDescendantOf(game) then return end
    
    pcall(function()
        for _, item in ipairs(container:GetChildren()) do
            if item and item.Name == toolName then
                local placeRemote = item:FindFirstChild("Place")
                if placeRemote and placeRemote:IsA("RemoteEvent") then
                    table.insert(remoteList, placeRemote)
                end
            end
        end
    end)
end

function processTool(toolName, folderName, itemName)
    local targets = getTargets(folderName, itemName)
    if #targets == 0 then return end

    local remotes = {}
    
    pcall(function()
        for _, player in ipairs(Players:GetPlayers()) do
            if player and player:IsDescendantOf(game) then
                local char = player.Character
                if char and char:IsDescendantOf(game) then
                    findRemotes(toolName, char, remotes)
                end
                
                local backpack = player:FindFirstChild("Backpack")
                if backpack and backpack:IsDescendantOf(game) then
                    findRemotes(toolName, backpack, remotes)
                end
            end
        end
    end)

    if #remotes == 0 then return end

    for _, remote in ipairs(remotes) do
        for _, target in ipairs(targets) do
            task.spawn(function()
                pcall(function()
                    if remote and remote:IsDescendantOf(game) and target and target:IsDescendantOf(game) then
                        remote:FireServer(target)
                    end
                end)
            end)
        end
    end
end
