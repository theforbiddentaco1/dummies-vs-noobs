local RETRY_INTERVAL = 0.1
local MAX_RETRIES = 30

local TrackedCoins = {}
local WatchedParts = {}
local PendingRemovals = {}
local Connections = {}

local function disconnectConnections(connectionList)
    for _, connection in ipairs(connectionList) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(connectionList)
end

local function findRemoteIn(container)
    if not container then
        return nil
    end

    for _, instance in ipairs(container:GetDescendants()) do
        if instance:IsA("Tool") and instance.Name == "Bolter" then
            for _, descendant in ipairs(instance:GetDescendants()) do
                if descendant.Name == "VerifyCoinHit" and descendant:IsA("RemoteEvent") then
                    if instance:IsDescendantOf(container) and descendant:IsDescendantOf(instance) then
                        return descendant
                    end
                end
            end
        end
    end

    return nil
end

local function findRemote()
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    return findRemoteIn(character) or findRemoteIn(backpack)
end

local function isQualifyingCoin(part)
    return part.Name == "Coin"
        and part:GetAttribute("Owner") == LocalPlayer.UserId
        and part:IsDescendantOf(workspace)
end

local function updateCoin(part)
    if isQualifyingCoin(part) then
        if not TrackedCoins[part] then
            TrackedCoins[part] = {
                lastPosition = part.Position
            }
        end
    else
        TrackedCoins[part] = nil
    end
end

local function watchPart(part)
    if WatchedParts[part] then
        return
    end

    local connections = {}
    WatchedParts[part] = connections

    table.insert(connections, part:GetPropertyChangedSignal("Name"):Connect(function()
        updateCoin(part)
    end))

    table.insert(connections, part:GetAttributeChangedSignal("Owner"):Connect(function()
        updateCoin(part)
    end))

    updateCoin(part)
end

local function unwatchPart(part)
    local connections = WatchedParts[part]
    if connections then
        disconnectConnections(connections)
        WatchedParts[part] = nil
    end
    TrackedCoins[part] = nil
end

local function onCoinRemoving(part)
    if not BolterCoinsEnabled then
        return
    end

    local coinData = TrackedCoins[part]
    if not coinData then
        return
    end

    TrackedCoins[part] = nil
    table.insert(PendingRemovals, {
        position = coinData.lastPosition,
        attempts = 0,
        nextAttempt = 0
    })
end

local function processPendingRemovals()
    if not BolterCoinsEnabled then
        table.clear(PendingRemovals)
        return
    end

    if #PendingRemovals == 0 then
        return
    end

    local currentTime = os.clock()

    for index = #PendingRemovals, 1, -1 do
        local removal = PendingRemovals[index]

        if currentTime >= removal.nextAttempt then
            removal.attempts += 1
            local remote = findRemote()

            if remote then
                local multiplier = math.clamp(math.floor(tonumber(BolterCoinMultiplier) or 2), 1, 100)
                local fired = pcall(function()
                    for _ = 1, multiplier do
                        remote:FireServer(removal.position)
                    end
                end)

                if fired or removal.attempts >= MAX_RETRIES then
                    table.remove(PendingRemovals, index)
                else
                    removal.nextAttempt = currentTime + RETRY_INTERVAL
                end
            elseif removal.attempts >= MAX_RETRIES then
                table.remove(PendingRemovals, index)
            else
                removal.nextAttempt = currentTime + RETRY_INTERVAL
            end
        end
    end
end

table.insert(Connections, RunService.Heartbeat:Connect(function()
    for part, coinData in pairs(TrackedCoins) do
        if part.Parent then
            coinData.lastPosition = part.Position
        else
            TrackedCoins[part] = nil
        end
    end

    processPendingRemovals()
end))

table.insert(Connections, workspace.DescendantAdded:Connect(function(instance)
    if instance:IsA("BasePart") then
        watchPart(instance)
    end
end))

table.insert(Connections, workspace.DescendantRemoving:Connect(function(instance)
    if instance:IsA("BasePart") then
        onCoinRemoving(instance)
        unwatchPart(instance)
    end
end))

for _, instance in ipairs(workspace:GetDescendants()) do
    if instance:IsA("BasePart") then
        watchPart(instance)
    end
end
