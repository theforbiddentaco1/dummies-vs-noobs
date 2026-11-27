--// Auto Parry configuration and entity tracking
function getCurrentParryDelay()
    local currentRatio = DifficultyRatioValue.Value
    for _, tier in ipairs(DIFFICULTY_TIERS) do
        if currentRatio >= tier.Min and currentRatio < tier.Max then
            return tier.Delay
        end
    end
    return DEFAULT_DELAY
end

function getParryRemote()
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local brace = (character and character:FindFirstChild("BRACE")) or (backpack and backpack:FindFirstChild("BRACE"))
    if brace then
        local parry = brace:FindFirstChild("Parry")
        if parry and parry:IsA("RemoteEvent") then
            return parry
        end
    end
    return nil
end

-- Unbreakable is only usable when the BRACE meter is full (>= 100).
-- The threshold depends on the attack that is about to be parried.
lastBraceParryAt = 0
braceUnbreakableFired = setmetatable({}, { __mode = "k" })
BRACE_IDLE_DURABILITY_RATIO = 0.15
BRACE_REGULAR_DURABILITY_RATIO = 0.30
BRACE_RANGER_DURABILITY_RATIO = 0.40
BRACE_TANK_DURABILITY_RATIO = 0.80
BRACE_IDLE_QUIET_TIME = 0.25
-- Durability must remain above zero for this long before Unbreakable can fire.
-- This prevents a broken BRACE from being activated during brief replication/lag spikes.
BRACE_DURABILITY_CLEAR_GRACE = 0.12
braceDurabilityHealthySince = setmetatable({}, { __mode = "k" })

function getBraceTools()
    local tools = {}
    local seen = {}
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    local function collect(container)
        if not container then return end
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Tool") and child.Name == "BRACE" and not seen[child] then
                seen[child] = true
                table.insert(tools, child)
            end
        end
    end

    collect(character)
    collect(backpack)
    return tools
end

function getBraceStatus(tool)
    local durability = tool:GetAttribute("Durability")
    local maxDurability = tool:GetAttribute("MaxDurability")
    local ratio = nil

    if typeof(durability) == "number" and typeof(maxDurability) == "number" and maxDurability > 0 then
        ratio = durability / maxDurability
    end

    local braceFolder = tool:FindFirstChild("BRACE")
    local meter = braceFolder and braceFolder:FindFirstChild("Meter", true)
    if not meter then
        meter = tool:FindFirstChild("Meter", true)
    end

    local meterValue = nil
    if meter and (meter:IsA("NumberValue") or meter:IsA("IntValue")) then
        meterValue = meter.Value
    end

    return ratio, meterValue, durability
end

function isBraceDurabilityStable(tool, durability)
    -- Missing, invalid, zero, or negative durability is treated as broken.
    if typeof(durability) ~= "number" or durability ~= durability
        or durability == math.huge or durability == -math.huge or durability <= 0 then
        braceDurabilityHealthySince[tool] = nil
        braceUnbreakableFired[tool] = nil
        return false
    end

    local now = os.clock()
    local healthySince = braceDurabilityHealthySince[tool]
    if not healthySince then
        braceDurabilityHealthySince[tool] = now
        return false
    end

    if now - healthySince < BRACE_DURABILITY_CLEAR_GRACE then
        return false
    end

    -- Read the live attribute again immediately before allowing activation.
    local latestDurability = tool:GetAttribute("Durability")
    if typeof(latestDurability) ~= "number" or latestDurability ~= latestDurability
        or latestDurability == math.huge or latestDurability == -math.huge or latestDurability <= 0 then
        braceDurabilityHealthySince[tool] = nil
        braceUnbreakableFired[tool] = nil
        return false
    end

    return true
end

function fireBraceUnbreakable(parryType)
    local threshold
    if parryType == "Trident" or parryType == "Ares" or parryType == "APU" then
        threshold = 1 -- Trident, Ares, and APU qualify at any positive durability.
    elseif parryType == "Tank" then
        threshold = BRACE_TANK_DURABILITY_RATIO
    elseif parryType == "Ranger" then
        threshold = BRACE_RANGER_DURABILITY_RATIO
    elseif parryType == "Idle" then
        threshold = BRACE_IDLE_DURABILITY_RATIO
    else
        threshold = BRACE_REGULAR_DURABILITY_RATIO
    end

    local latestActivation = nil

    for _, tool in ipairs(getBraceTools()) do
        local ratio, meterValue, durability = getBraceStatus(tool)
        local meterReady = typeof(meterValue) == "number" and meterValue >= 100
        local durabilityStable = isBraceDurabilityStable(tool, durability)
        local durabilityCondition = durabilityStable and (parryType == "Trident" or parryType == "Ares"
            or parryType == "APU" or (typeof(ratio) == "number" and ratio <= threshold))

        if meterReady and durabilityCondition then
            -- Attack-triggered calls (Regular, Tank, Ranger, Trident, Ares)
            -- may fire on every qualifying attack. Only the idle safeguard keeps
            -- a latch so it does not send the remote every Heartbeat.
            local activatedAt = parryType == "Idle" and braceUnbreakableFired[tool] or nil
            if parryType ~= "Idle" or not activatedAt then
                local unbreakable = tool:FindFirstChild("Unbreakable")
                if unbreakable and unbreakable:IsA("RemoteEvent") then
                    -- Final guard against a durability change between the status read and remote call.
                    local finalDurability = tool:GetAttribute("Durability")
                    if typeof(finalDurability) == "number" and finalDurability > 0
                        and finalDurability == finalDurability
                        and finalDurability ~= math.huge and finalDurability ~= -math.huge then
                        unbreakable:FireServer()
                        activatedAt = os.clock()
                        if parryType == "Idle" then
                            braceUnbreakableFired[tool] = activatedAt
                        end
                    else
                        braceDurabilityHealthySince[tool] = nil
                        braceUnbreakableFired[tool] = nil
                    end
                end
            end

            if activatedAt and (not latestActivation or activatedAt > latestActivation) then
                latestActivation = activatedAt
            end
        elseif not meterReady then
            -- Permit a future activation after the meter has been spent and refilled.
            braceUnbreakableFired[tool] = nil
        end
    end

    return latestActivation
end

function checkIdleBraceUnbreakable()
    -- Keep the durability stability timer current even while the idle trigger is quiet.
    for _, tool in ipairs(getBraceTools()) do
        local _, _, durability = getBraceStatus(tool)
        isBraceDurabilityStable(tool, durability)
    end

    -- Do not treat the idle safeguard as an upcoming attack/parry condition.
    if os.clock() - lastBraceParryAt < BRACE_IDLE_QUIET_TIME then
        return
    end

    -- Use the same guarded activation path as every attack-triggered Unbreakable.
    fireBraceUnbreakable("Idle")
end

BRACE_UNBREAKABLE_LEAD_TIME = 0.1
parryDispatchPending = false
parryDispatchToken = 0

function fireParry(parryType, preserveTiming, skipUnbreakable)
    local parryRemote = getParryRemote()
    if not parryRemote then
        return
    end

    -- This records the actual Unbreakable activation time (including an earlier
    -- idle/anticipatory activation), allowing the normal path to enforce 0.1s.
    local unbreakableAt = not skipUnbreakable and fireBraceUnbreakable(parryType or "Regular") or nil
    local remainingLead = unbreakableAt
        and math.max(0, BRACE_UNBREAKABLE_LEAD_TIME - (os.clock() - unbreakableAt))
        or 0

    lastBraceParryAt = os.clock()

    local function dispatchParry(token)
        if token and token ~= parryDispatchToken then
            return
        end
        if not parryRemote or not parryRemote:IsDescendantOf(game) then
            parryDispatchPending = false
            return
        end

        parryRemote:FireServer("start")
        parryRemote:FireServer("blockEnd")
        parryDispatchPending = false
    end

    -- Precision/instant windows are never shifted. A timing-sensitive request
    -- also cancels any not-yet-fired delayed request so it cannot duplicate it.
    if preserveTiming or remainingLead <= 0 then
        parryDispatchToken += 1
        parryDispatchPending = false
        dispatchParry(parryDispatchToken)
    elseif not parryDispatchPending then
        parryDispatchPending = true
        parryDispatchToken += 1
        local thisToken = parryDispatchToken
        task.spawn(function()
            task.wait(remainingLead)
            dispatchParry(thisToken)
        end)
    end
end


--// MagneticGrenade Auto Parry
MAGNETIC_GRENADE_RANGE = 16.5
MAGNETIC_GRENADE_RANGE_SQUARED = MAGNETIC_GRENADE_RANGE * MAGNETIC_GRENADE_RANGE
MAGNETIC_GRENADE_PARRY_OFFSET = 0.15
MAGNETIC_GRENADE_DEFAULT_FUSE = 1.5

trackedMagneticGrenades = {}
magneticGrenadeAddedConnection = nil
magneticGrenadeRemovingConnection = nil

function cancelMagneticGrenadeTask(state)
    if state.pendingThread then
        pcall(task.cancel, state.pendingThread)
        state.pendingThread = nil
    end
end

function disconnectMagneticGrenade(part)
    local state = trackedMagneticGrenades[part]
    if not state then return end

    cancelMagneticGrenadeTask(state)

    if state.soundConnection then
        state.soundConnection:Disconnect()
        state.soundConnection = nil
    end

    for _, connection in ipairs(state.connections) do
        connection:Disconnect()
    end

    trackedMagneticGrenades[part] = nil
end

function getMagneticGrenadeDistanceSquared(part)
    local character = LocalPlayer.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")

    if not hrp or not hrp:IsA("BasePart") then
        return nil
    end

    if not part or not part:IsDescendantOf(workspace) then
        return nil
    end

    local difference = hrp.Position - part.Position
    return difference:Dot(difference)
end

function registerMagneticGrenade(part)
    if not part or not part:IsA("BasePart") or part.Name ~= "MagneticGrenade" then
        return
    end

    if not part:IsDescendantOf(workspace) or trackedMagneticGrenades[part] then
        return
    end

    local state = {
        sound = nil,
        soundConnection = nil,
        connections = {},
        pendingThread = nil,
        playbackHandled = false,
        playbackId = 0
    }

    trackedMagneticGrenades[part] = state

    local function handleGrenadeSound(sound)
        if not sound or not sound:IsA("Sound") or sound.Name ~= "GrenadeHit" then
            return
        end

        if sound.Parent ~= part or state.sound == sound then return end

        if state.soundConnection then
            state.soundConnection:Disconnect()
            state.soundConnection = nil
        end

        cancelMagneticGrenadeTask(state)
        state.sound = sound
        state.playbackHandled = false

        local function handlePlayback()
            if not AutoParryEnabled
                or trackedMagneticGrenades[part] ~= state
                or state.sound ~= sound
                or not sound.IsPlaying
                or state.playbackHandled then
                return
            end

            -- Only schedule once for each distinct IsPlaying transition.
            state.playbackHandled = true
            state.playbackId += 1
            local playbackId = state.playbackId

            -- A restarted sound invalidates and cancels the previous playback timer.
            cancelMagneticGrenadeTask(state)

            -- Ignore the playback if the grenade is not currently in range.
            local distanceSquared = getMagneticGrenadeDistanceSquared(part)
            if not distanceSquared or distanceSquared > MAGNETIC_GRENADE_RANGE_SQUARED then
                return
            end

            local fuseTime = part:GetAttribute("FuseTime")
            if typeof(fuseTime) ~= "number"
                or fuseTime ~= fuseTime
                or fuseTime == math.huge
                or fuseTime == -math.huge
                or fuseTime < 0 then
                fuseTime = MAGNETIC_GRENADE_DEFAULT_FUSE
            end

            local delayTime = math.max(0, fuseTime - MAGNETIC_GRENADE_PARRY_OFFSET)
            local braceLead = math.min(BRACE_UNBREAKABLE_LEAD_TIME, delayTime)
            local prepareDelay = delayTime - braceLead

            local thread
            thread = task.delay(prepareDelay, function()
                local function isStillValid()
                    return AutoParryEnabled
                        and trackedMagneticGrenades[part] == state
                        and state.sound == sound
                        and state.playbackId == playbackId
                        and part:IsDescendantOf(workspace)
                end

                if not isStillValid() then
                    if state.pendingThread == thread then state.pendingThread = nil end
                    return
                end

                -- Prepare Unbreakable 0.1s before the original fuse-based parry
                -- when the fuse leaves enough time. Short fuses keep their timing.
                local prepareDistanceSquared = getMagneticGrenadeDistanceSquared(part)
                if prepareDistanceSquared
                    and prepareDistanceSquared <= MAGNETIC_GRENADE_RANGE_SQUARED then
                    fireBraceUnbreakable("Regular")
                end

                if braceLead > 0 then
                    task.wait(braceLead)
                end

                if state.pendingThread == thread then
                    state.pendingThread = nil
                end

                if not isStillValid() then
                    return
                end

                -- Re-read the grenade's live position immediately before dispatch.
                -- Grenades can roll after GrenadeHit begins, so the sound-start
                -- distance is never treated as proof that the grenade is still close.
                local currentDistanceSquared = getMagneticGrenadeDistanceSquared(part)
                if currentDistanceSquared
                    and currentDistanceSquared <= MAGNETIC_GRENADE_RANGE_SQUARED
                    and isStillValid() then
                    fireParry("Regular", true)
                end
            end)

            state.pendingThread = thread
        end

        state.soundConnection = sound:GetPropertyChangedSignal("IsPlaying"):Connect(function()
            if sound.IsPlaying then
                handlePlayback()
            else
                -- A later false -> true transition is a new playback.
                state.playbackHandled = false
            end
        end)

        if sound.IsPlaying then
            handlePlayback()
        end
    end

    -- GrenadeHit must be a direct child of the MagneticGrenade part.
    handleGrenadeSound(part:FindFirstChild("GrenadeHit"))

    table.insert(state.connections, part.ChildAdded:Connect(function(child)
        if child.Name == "GrenadeHit" and child:IsA("Sound") then
            handleGrenadeSound(child)
        end
    end))

    table.insert(state.connections, part.ChildRemoved:Connect(function(child)
        if child == state.sound then
            if state.soundConnection then
                state.soundConnection:Disconnect()
                state.soundConnection = nil
            end

            cancelMagneticGrenadeTask(state)
            state.sound = nil
            state.playbackHandled = false
        end
    end))
end

setMagneticGrenadeTracking = function(enabled)
    if not enabled then
        if magneticGrenadeAddedConnection then
            magneticGrenadeAddedConnection:Disconnect()
            magneticGrenadeAddedConnection = nil
        end

        if magneticGrenadeRemovingConnection then
            magneticGrenadeRemovingConnection:Disconnect()
            magneticGrenadeRemovingConnection = nil
        end

        for part in pairs(trackedMagneticGrenades) do
            disconnectMagneticGrenade(part)
        end

        return
    end

    -- Avoid duplicate Workspace listeners if tracking is already active.
    if magneticGrenadeAddedConnection then return end

    magneticGrenadeAddedConnection = workspace.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("BasePart") and descendant.Name == "MagneticGrenade" then
            registerMagneticGrenade(descendant)
        end
    end)

    magneticGrenadeRemovingConnection = workspace.DescendantRemoving:Connect(function(descendant)
        if trackedMagneticGrenades[descendant] then
            disconnectMagneticGrenade(descendant)
        end
    end)

    -- Discover grenades that already exist; future changes are event-driven.
    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name == "MagneticGrenade" then
            registerMagneticGrenade(descendant)
        end
    end
end

--// BallisticBlade Beep Auto Parry
BALLISTIC_BLADE_RANGE = 55
BALLISTIC_BLADE_RANGE_SQUARED = BALLISTIC_BLADE_RANGE * BALLISTIC_BLADE_RANGE
BALLISTIC_BLADE_UNBREAKABLE_TIME = 0.45
BALLISTIC_BLADE_PARRY_TIME = 0.6
trackedBallisticBlades = {}
ballisticBladeAddedConnection = nil
ballisticBladeRemovingConnection = nil

-- BallisticBlade may be a BasePart/UnionOperation OR a container such as a Model.
-- For containers, use the closest descendant BasePart so attached/rolling pieces
-- are measured by their live world positions rather than a stale discovery position.
function getBallisticBladeDistanceSquared(blade)
    local character = LocalPlayer.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    if not hrp or not hrp:IsA("BasePart") then return nil end
    if not blade or not blade:IsDescendantOf(workspace) then return nil end

    local closestDistanceSquared = nil
    local function checkPart(candidate)
        if candidate and candidate:IsA("BasePart") then
            local difference = hrp.Position - candidate.Position
            local distanceSquared = difference:Dot(difference)
            if not closestDistanceSquared or distanceSquared < closestDistanceSquared then
                closestDistanceSquared = distanceSquared
            end
        end
    end

    checkPart(blade)
    for _, descendant in ipairs(blade:GetDescendants()) do
        if descendant:IsA("BasePart") then
            checkPart(descendant)
        end
    end
    return closestDistanceSquared
end

function cancelBallisticBladePlayback(state, sound)
    if sound then
        local thread = state.playbackThreads[sound]
        if thread then
            pcall(task.cancel, thread)
            state.playbackThreads[sound] = nil
        end
        return
    end

    for trackedSound, thread in pairs(state.playbackThreads) do
        pcall(task.cancel, thread)
        state.playbackThreads[trackedSound] = nil
    end
end

function disconnectBallisticBlade(blade)
    local state = trackedBallisticBlades[blade]
    if not state then return end

    cancelBallisticBladePlayback(state)
    for _, connection in ipairs(state.connections) do
        connection:Disconnect()
    end
    for sound, connection in pairs(state.soundConnections) do
        connection:Disconnect()
        state.soundConnections[sound] = nil
    end
    trackedBallisticBlades[blade] = nil
end

function registerBallisticBlade(blade)
    -- Track any instance named BallisticBlade. This supports a BasePart/UnionOperation
    -- directly, and also Model/Folder containers such as BallisticBlade.Rear.Beep.
    if not blade or blade.Name ~= "BallisticBlade" then return end
    if not blade:IsDescendantOf(workspace) or trackedBallisticBlades[blade] then return end

    local state = {
        connections = {},
        soundConnections = setmetatable({}, { __mode = "k" }),
        playbackIds = setmetatable({}, { __mode = "k" }),
        playbackThreads = setmetatable({}, { __mode = "k" })
    }
    trackedBallisticBlades[blade] = state

    local function handleBeep(sound)
        -- Accept both names in case the actual Instance is literally named ".Beep".
        if not sound or not sound:IsA("Sound")
            or (sound.Name ~= "Beep" and sound.Name ~= ".Beep") then
            return
        end
        if state.soundConnections[sound] then return end

        local function beginPlayback()
            if not AutoParryEnabled
                or trackedBallisticBlades[blade] ~= state
                or not blade:IsDescendantOf(workspace)
                or not sound:IsDescendantOf(blade)
                or not sound.IsPlaying then
                return
            end

            state.playbackIds[sound] = (state.playbackIds[sound] or 0) + 1
            local playbackId = state.playbackIds[sound]
            cancelBallisticBladePlayback(state, sound)

            local thread
            thread = task.spawn(function()
                local function playbackIsValid()
                    return AutoParryEnabled
                        and trackedBallisticBlades[blade] == state
                        and blade:IsDescendantOf(workspace)
                        and sound:IsDescendantOf(blade)
                        and sound.IsPlaying
                        and state.playbackIds[sound] == playbackId
                end

                local function waitForSoundTime(targetTime)
                    while playbackIsValid() and sound.TimePosition < targetTime do
                        task.wait(0.01)
                    end
                    return playbackIsValid() and sound.TimePosition >= targetTime
                end

                -- Unbreakable at 0.45s, then parry at 0.60s.
                if waitForSoundTime(BALLISTIC_BLADE_UNBREAKABLE_TIME) then
                    local distanceSquared = getBallisticBladeDistanceSquared(blade)
                    if distanceSquared and distanceSquared <= BALLISTIC_BLADE_RANGE_SQUARED then
                        fireBraceUnbreakable("Regular")
                    end
                end

                if waitForSoundTime(BALLISTIC_BLADE_PARRY_TIME) then
                    local distanceSquared = getBallisticBladeDistanceSquared(blade)
                    if distanceSquared and distanceSquared <= BALLISTIC_BLADE_RANGE_SQUARED then
                        fireParry("Regular", true, true)
                    end
                end

                if state.playbackThreads[sound] == thread then
                    state.playbackThreads[sound] = nil
                end
            end)
            state.playbackThreads[sound] = thread
        end

        local connection = sound:GetPropertyChangedSignal("IsPlaying"):Connect(function()
            if sound.IsPlaying then
                beginPlayback()
            else
                state.playbackIds[sound] = (state.playbackIds[sound] or 0) + 1
                cancelBallisticBladePlayback(state, sound)
            end
        end)
        state.soundConnections[sound] = connection

        if sound.IsPlaying then
            beginPlayback()
        end
    end

    -- Search every level under BallisticBlade, including Rear.Beep.
    for _, descendant in ipairs(blade:GetDescendants()) do
        if descendant:IsA("Sound") then
            handleBeep(descendant)
        end
    end

    table.insert(state.connections, blade.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("Sound") then
            handleBeep(descendant)
        end
    end))

    table.insert(state.connections, blade.DescendantRemoving:Connect(function(descendant)
        if descendant:IsA("Sound") and state.soundConnections[descendant] then
            state.soundConnections[descendant]:Disconnect()
            state.soundConnections[descendant] = nil
            state.playbackIds[descendant] = (state.playbackIds[descendant] or 0) + 1
            cancelBallisticBladePlayback(state, descendant)
        end
    end))
end

function setBallisticBladeTracking(enabled)
    if not enabled then
        if ballisticBladeAddedConnection then
            ballisticBladeAddedConnection:Disconnect()
            ballisticBladeAddedConnection = nil
        end
        if ballisticBladeRemovingConnection then
            ballisticBladeRemovingConnection:Disconnect()
            ballisticBladeRemovingConnection = nil
        end
        for blade in pairs(trackedBallisticBlades) do
            disconnectBallisticBlade(blade)
        end
        return
    end

    if ballisticBladeAddedConnection then return end

    -- DescendantAdded catches BallisticBlade parts/containers anywhere in Workspace,
    -- including inside player and enemy character models.
    ballisticBladeAddedConnection = workspace.DescendantAdded:Connect(function(descendant)
        if descendant.Name == "BallisticBlade" then
            registerBallisticBlade(descendant)
        end
    end)
    ballisticBladeRemovingConnection = workspace.DescendantRemoving:Connect(function(descendant)
        if trackedBallisticBlades[descendant] then
            disconnectBallisticBlade(descendant)
        end
    end)

    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant.Name == "BallisticBlade" then
            registerBallisticBlade(descendant)
        end
    end
end

-- Start both trackers immediately if Auto Parry is enabled in the saved config.
setMagneticGrenadeTracking(AutoParryEnabled)
setBallisticBladeTracking(AutoParryEnabled)

activeEnemies = {}
trackedWarnings = {}
trackedLandmines = {}
warningSizeConnections = setmetatable({}, { __mode = "k" })
warningProcessed = setmetatable({}, { __mode = "k" })
enemyNames = {
    Shielder = true,
    Cloaker = true,
    Trident = true,
    Jetpacker = true,
    Ranger = true,
    Fusilier = true,
    APU = true,
    Ares = true,
    Gunner = true
}

JETPACKER_RANGES = {
    { MinDistance = 0, MaxDistance = 50, Threshold = 0.2, DelayBeforeParry = 0, Cooldown = 0.2 },
    { MinDistance = 50, MaxDistance = 100, Threshold = 0.1, DelayBeforeParry = 0.15, Cooldown = 0.2 },
    { MinDistance = 100, MaxDistance = 150, Threshold = 0.1, DelayBeforeParry = 0.3, Cooldown = 0.2 },
    { MinDistance = 150, MaxDistance = 200, Threshold = 0.1, DelayBeforeParry = 0.525, Cooldown = 0.2 },
    { MinDistance = 200, MaxDistance = math.huge, Threshold = 0.1, DelayBeforeParry = 0.65, Cooldown = 0.2 }
}

TRIDENT_ATTACK_IDS = {
    ["131095337951752846"] = true,
    ["95337951752846"] = true,
    ["131038622146422"] = true
}

-- Ares animation-specific timing and validation.
-- Facing cones are measured horizontally (XZ plane); there is no vertical-angle cap.
ARES_ATTACKS = {
    -- Close melees: Unbreakable at +0.1s, parry at +0.3s.
    ["13088116174"] = { Range = 40, Cone = nil, DistanceOnly = true, UnbreakableDelay = 0.1, ParryDelay = 0.3 },
    ["13088221360"] = { Range = 40, Cone = nil, DistanceOnly = true, UnbreakableDelay = 0.1, ParryDelay = 0.3 },

    -- Slam: no facing cone, but requires head-to-head line of sight.
    ["13346901690"] = { Range = 175, Cone = nil, UnbreakableDelay = 0.25, ParryDelay = 0.2 },

    -- Gun dashes.
    ["13144359664"] = { Range = 70, Cone = 120, UnbreakableDelay = 0.1, ParryDelay = 0.3 },
    ["13144604106"] = { Range = 70, Cone = 120, UnbreakableDelay = 0.1, ParryDelay = 0.3 },

    -- Knife dashes.
    ["13088411638"] = { Range = 90, Cone = 120, UnbreakableDelay = 0.1, ParryDelay = 0.3 },
    ["13310059159"] = { Range = 90, Cone = 120, UnbreakableDelay = 0.1, ParryDelay = 0.3 }
}

trackedEnemyConnections = {}
trackedTankConnections = {}
trackedBeaconConnections = {}
trackedLandmineConnections = {}
enemyCharacter = nil
enemyCharacterHead = nil
tankRaycastParams = RaycastParams.new()
tankRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
tankIgnoreList = {}
tankFilterDirty = true
heartbeatBusy = false

function getEnemyRoot(enemy)
    return enemy.PrimaryPart or enemy:FindFirstChild("HumanoidRootPart")
end

function isAresAttackValid(enemy, state, maxDistance, coneAngle, distanceOnly)
    if not enemy or not state then
        return false
    end

    local character = LocalPlayer.Character
    local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
    local enemyRoot = state and (state.root or getEnemyRoot(enemy))

    if not character or not playerRoot or not playerRoot:IsA("BasePart")
        or not enemyRoot or not enemyRoot:IsA("BasePart") then
        return false
    end

    if (playerRoot.Position - enemyRoot.Position).Magnitude > maxDistance then
        return false
    end

    -- Close melee animations intentionally use only root-to-root distance.
    -- They do not require head checks, a facing cone, or a raycast.
    if distanceOnly then
        return true
    end

    local playerHead = character:FindFirstChild("Head")
    local enemyHead = enemy and enemy:FindFirstChild("Head")
    if not playerHead or not playerHead:IsA("BasePart")
        or not enemyHead or not enemyHead:IsA("BasePart") then
        return false
    end

    local enemyToPlayerHead = playerHead.Position - enemyHead.Position
    local horizontalToPlayer = Vector3.new(enemyToPlayerHead.X, 0, enemyToPlayerHead.Z)

    if coneAngle then
        -- The cone is horizontal only. If either horizontal direction is
        -- undefined (for example, the player is directly above/below Ares),
        -- do not reject the attack: vertical alignments must remain eligible.
        local lookVector = enemyHead.CFrame.LookVector
        local horizontalLook = Vector3.new(lookVector.X, 0, lookVector.Z)
        if horizontalLook.Magnitude > 1e-6 and horizontalToPlayer.Magnitude > 1e-6 then
            local facingDot = math.clamp(horizontalLook.Unit:Dot(horizontalToPlayer.Unit), -1, 1)
            local facingAngle = math.deg(math.acos(facingDot))
            if facingAngle > coneAngle then
                return false
            end
        end
    end

    -- Cast from the player's Head directly toward Ares' Head; only the local
    -- character is excluded so intervening geometry can block the parry.
    local rayParams = state.aresRaycastParams
    if not rayParams then
        rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        state.aresRaycastParams = rayParams
    end
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = { character }

    local rayDirection = enemyHead.Position - playerHead.Position
    if rayDirection.Magnitude <= 0 then
        return false
    end

    local rayResult = workspace:Raycast(playerHead.Position, rayDirection, rayParams)
    return not rayResult or rayResult.Instance:IsDescendantOf(enemy)
end

function refreshEnemyCache(enemy, state)
    if not enemy or not state then return end

    local root = getEnemyRoot(enemy)
    if root then
        state.root = root
        activeEnemies[enemy] = root
    elseif activeEnemies[enemy] then
        activeEnemies[enemy] = nil
    end

    local humanoid = enemy:FindFirstChildOfClass("Humanoid")
    if humanoid ~= state.humanoid then
        if state.animConn then
            state.animConn:Disconnect()
            state.animConn = nil
        end
        state.humanoid = humanoid
        state.animator = humanoid and (humanoid:FindFirstChildOfClass("Animator") or humanoid) or nil
    end

    if state.humanoid and (not state.animator or not state.animator.Parent) then
        state.animator = state.humanoid:FindFirstChildOfClass("Animator") or state.humanoid
    end
    state.detonationSound = state.root and state.root:FindFirstChild("Detonation") or nil

    if enemy.Name == "Jetpacker" then
        state.chargeupSounds = state.chargeupSounds or {}
        local soundSet = {}
        for _, sound in ipairs(state.chargeupSounds) do
            if sound and sound.Parent and sound:IsDescendantOf(enemy) then
                soundSet[sound] = true
            end
        end
        state.chargeupSoundSet = soundSet
    end

    if state.raycastParams and enemyCharacter then
        state.raycastParams.FilterDescendantsInstances = { enemyCharacter, enemy }
    end
end

-- Gunner-specific references are refreshed only when its descendants change,
-- not repeatedly searched for during Heartbeat.
function isGunnerFiringSoundName(name)
    -- Match "Fire" or "Fire" followed only by digits (Fire1, Fire10, etc.).
    -- Names such as "Rev" and "Unrev" are intentionally excluded.
    return typeof(name) == "string" and name:match("^[Ff][Ii][Rr][Ee]%d*$") ~= nil
end

function refreshGunnerCache(enemy, state)
    if not enemy or not state then return end

    local gun = enemy:FindFirstChild("Gun")
    local handle = gun and gun:FindFirstChild("Handle")
    local firingPoint = handle and handle:FindFirstChild("FiringPoint")

    state.gun = gun
    state.gunHandle = handle
    state.firingPoint = firingPoint and firingPoint:IsA("Attachment") and firingPoint or nil

    -- Rebuild Played listeners whenever the cached sound descendants change.
    -- This catches even very short sounds that begin and end between Heartbeats.
    if state.gunnerSoundConnections then
        for _, connection in ipairs(state.gunnerSoundConnections) do
            connection:Disconnect()
        end
    end
    state.gunnerSoundConnections = {}

    local sounds = {}
    if handle then
        for _, child in ipairs(handle:GetDescendants()) do
            if child:IsA("Sound") and isGunnerFiringSoundName(child.Name) then
                table.insert(sounds, child)
                if child.IsPlaying then
                    state.gunnerLastFireSoundTime = os.clock()
                end
                table.insert(state.gunnerSoundConnections, child.Played:Connect(function()
                    state.gunnerLastFireSoundTime = os.clock()
                end))
            end
        end
    end
    state.firingSounds = sounds
end

function disconnectEnemy(enemy)
    local state = trackedEnemies[enemy]
    if state then
        if state.gunnerSoundConnections then
            for _, connection in ipairs(state.gunnerSoundConnections) do
                connection:Disconnect()
            end
            state.gunnerSoundConnections = nil
        end
        if state.animConn then
            state.animConn:Disconnect()
            state.animConn = nil
        end
        if state.pendingThread then
            pcall(task.cancel, state.pendingThread)
            state.pendingThread = nil
        end
        if state.assignedSound then
            assignedSoundOwners[state.assignedSound] = nil
            state.assignedSound = nil
        end
    end

    local connections = trackedEnemyConnections[enemy]
    if connections then
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        trackedEnemyConnections[enemy] = nil
    end

    trackedEnemies[enemy] = nil
    activeEnemies[enemy] = nil
end

function registerEnemy(enemy)
    if not enemy or not enemy:IsA("Model") or not enemyNames[enemy.Name] then return end
    if trackedEnemies[enemy] then
        refreshEnemyCache(enemy, trackedEnemies[enemy])
        return
    end

    local state = {
        timeInRange = 0,
        stunCooldown = 0,
        hadStunIcon = false,
        animConn = nil,
        assignedSound = nil,
        cooldownUntil = 0,
        pendingThread = nil,
        chargeupSounds = {},
        chargeupSoundSet = {},
        stunIcon = enemy:FindFirstChild("StunIcon", true) ~= nil,
        gun = nil,
        gunHandle = nil,
        firingPoint = nil,
        firingSounds = {},
        gunnerSoundConnections = {},
        gunnerLastFireSoundTime = 0,
        gunnerLastParryAttempt = 0,
        gunnerParriedWhileFiring = enemy:FindFirstChild("StunIcon", true) ~= nil,
        humanoid = nil,
        animator = nil,
        root = nil,
        headPart = enemy:FindFirstChild("Head") or enemy.PrimaryPart,
        raycastParams = RaycastParams.new(),
        gunnerRaycastParams = RaycastParams.new(),
        aresRaycastParams = RaycastParams.new()
    }
    state.raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    state.raycastParams.FilterDescendantsInstances = { enemyCharacter, enemy }
    state.gunnerRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
    state.gunnerRaycastParams.FilterDescendantsInstances = { enemy }
    trackedEnemies[enemy] = state

    for _, descendant in ipairs(enemy:GetDescendants()) do
        if enemy.Name == "Jetpacker" and descendant:IsA("Sound") and descendant.Name == "Chargeup" then
            table.insert(state.chargeupSounds, descendant)
            state.chargeupSoundSet[descendant] = true
        end
    end

    refreshEnemyCache(enemy, state)
    if enemy.Name == "Gunner" then
        refreshGunnerCache(enemy, state)
    end

    local connections = {}
    trackedEnemyConnections[enemy] = connections

    table.insert(connections, enemy.DescendantAdded:Connect(function(descendant)
        if descendant.Name == "StunIcon" then
            state.stunIcon = true
            if enemy.Name == "Gunner" then
                -- The StunIcon is confirmation that the server registered the parry.
                state.gunnerParriedWhileFiring = true
            end
        end
        if enemy.Name == "Gunner" then
            refreshGunnerCache(enemy, state)
        end
        if enemy.Name == "Jetpacker" and descendant:IsA("Sound") and descendant.Name == "Chargeup" then
            if not state.chargeupSoundSet[descendant] then
                state.chargeupSoundSet[descendant] = true
                table.insert(state.chargeupSounds, descendant)
            end
        end
        if descendant.Name == "Head" or descendant.Name == "HumanoidRootPart"
            or descendant.Name == "Detonation" or descendant:IsA("Humanoid") or descendant:IsA("Animator") then
            if descendant.Name == "Head" then state.headPart = descendant end
            refreshEnemyCache(enemy, state)
            if descendant:IsA("Animator") then
                if state.animConn then state.animConn:Disconnect() state.animConn = nil end
                state.animator = descendant
            end
        end
    end))

    table.insert(connections, enemy.DescendantRemoving:Connect(function(descendant)
        if descendant.Name == "StunIcon" then
            state.stunIcon = enemy:FindFirstChild("StunIcon", true) ~= nil
            if enemy.Name == "Gunner" and not state.stunIcon then
                -- A removed StunIcon means this Gunner can be parried again,
                -- even if its original firing sound is still playing.
                state.gunnerParriedWhileFiring = false
            end
        end
        if enemy.Name == "Gunner" then
            -- Defer the refresh so the removed instance is no longer in the hierarchy.
            task.defer(function()
                if trackedEnemies[enemy] == state then
                    state.stunIcon = enemy:FindFirstChild("StunIcon", true) ~= nil
                    if not state.stunIcon and descendant.Name == "StunIcon" then
                        state.gunnerParriedWhileFiring = false
                    end
                    refreshGunnerCache(enemy, state)
                end
            end)
        end
        if state.assignedSound == descendant then
            assignedSoundOwners[descendant] = nil
            state.assignedSound = nil
        end
        if descendant == state.root or descendant == state.humanoid
            or descendant == state.animator or descendant == state.headPart
            or descendant == state.detonationSound then
            refreshEnemyCache(enemy, state)
            if descendant == state.headPart then
                state.headPart = enemy:FindFirstChild("Head") or enemy.PrimaryPart
            end
        end
    end))

    table.insert(connections, enemy:GetPropertyChangedSignal("PrimaryPart"):Connect(function()
        refreshEnemyCache(enemy, state)
        state.headPart = enemy:FindFirstChild("Head") or enemy.PrimaryPart
    end))
end

function scanForEnemies(character)
    -- The registry is maintained by Workspace.ChildAdded/ChildRemoved.
    -- Returning the same table avoids allocating a new table every Heartbeat.
    return activeEnemies
end

function rebuildTankIgnoreList()
    table.clear(tankIgnoreList)
    if enemyCharacter then
        table.insert(tankIgnoreList, enemyCharacter)
    end
    for tank in pairs(trackedTanks) do
        if tank and tank.Parent == workspace then
            table.insert(tankIgnoreList, tank)
        end
    end
    tankRaycastParams.FilterDescendantsInstances = tankIgnoreList
    tankFilterDirty = false
end

function refreshTankCache(tank, state)
    if not tank or not state then return end
    state.tankXAxis = tank:FindFirstChild("TankXAxis")
    local turretAttachment = state.tankXAxis and state.tankXAxis:FindFirstChild("TurretAttachment")
    state.chargeupSound = turretAttachment and turretAttachment:FindFirstChild("Chargeup")
end

function unregisterTank(tank)
    local connections = trackedTankConnections[tank]
    if connections then
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        trackedTankConnections[tank] = nil
    end
    trackedTanks[tank] = nil
    tankFilterDirty = true
end

function registerTank(tank)
    if not tank or not tank:IsA("Model") or tank.Name ~= "Tank" then return end
    if trackedTanks[tank] then
        refreshTankCache(tank, trackedTanks[tank])
        return
    end

    local state = { lastSeen = 0, lastParriedTick = 0, tankXAxis = nil, chargeupSound = nil }
    trackedTanks[tank] = state
    refreshTankCache(tank, state)
    tankFilterDirty = true

    local connections = {}
    trackedTankConnections[tank] = connections
    table.insert(connections, tank.DescendantAdded:Connect(function(descendant)
        if descendant.Name == "TankXAxis" or descendant.Name == "TurretAttachment"
            or descendant.Name == "Chargeup" then
            refreshTankCache(tank, state)
        end
    end))
    table.insert(connections, tank.DescendantRemoving:Connect(function(descendant)
        if descendant == state.tankXAxis or descendant == state.chargeupSound then
            refreshTankCache(tank, state)
        end
    end))
end

function refreshLandmineCache(mine, state)
    if not mine or not state then return end
    state.minePart = mine.PrimaryPart or mine:FindFirstChild("HumanoidRootPart") or mine:FindFirstChildOfClass("BasePart")
    state.beepSound = mine:FindFirstChild("Beep", true)
end

function unregisterLandmine(mine)
    local connections = trackedLandmineConnections[mine]
    if connections then
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        trackedLandmineConnections[mine] = nil
    end
    trackedLandmines[mine] = nil
end

function registerLandmine(mine)
    if not mine or not mine:IsA("Model") or mine.Name ~= "Landmine" then return end
    if trackedLandmines[mine] then
        refreshLandmineCache(mine, trackedLandmines[mine])
        return
    end

    local state = { minePart = nil, beepSound = nil }
    trackedLandmines[mine] = state
    refreshLandmineCache(mine, state)

    local connections = {}
    trackedLandmineConnections[mine] = connections
    table.insert(connections, mine.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("BasePart") or descendant.Name == "Beep" then
            refreshLandmineCache(mine, state)
        end
    end))
    table.insert(connections, mine.DescendantRemoving:Connect(function(descendant)
        if descendant == state.minePart or descendant == state.beepSound then
            refreshLandmineCache(mine, state)
        end
    end))
    table.insert(connections, mine:GetPropertyChangedSignal("PrimaryPart"):Connect(function()
        refreshLandmineCache(mine, state)
    end))
end

function refreshBeaconCache(beacon, state)
    if not beacon or not state then return end
    local cage = beacon:FindFirstChild("Cage")
    local sound = cage and cage:FindFirstChild("Teleporting")
    state.teleportSound = sound and sound:IsA("Sound") and sound or nil
end

function unregisterBeacon(beacon)
    local connections = trackedBeaconConnections[beacon]
    if connections then
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        trackedBeaconConnections[beacon] = nil
    end
    trackedBeacons[beacon] = nil
end

function registerBeacon(beacon)
    if not beacon or not beacon:IsA("Model") or beacon.Name ~= "AchillesBeacon" then return end
    if trackedBeacons[beacon] then
        refreshBeaconCache(beacon, trackedBeacons[beacon])
        return
    end

    local state = { hasParried = false, teleportSound = nil }
    trackedBeacons[beacon] = state
    refreshBeaconCache(beacon, state)

    local connections = {}
    trackedBeaconConnections[beacon] = connections
    table.insert(connections, beacon.DescendantAdded:Connect(function(descendant)
        if descendant.Name == "Cage" or descendant.Name == "Teleporting" then
            refreshBeaconCache(beacon, state)
        end
    end))
    table.insert(connections, beacon.DescendantRemoving:Connect(function(descendant)
        if state.teleportSound == descendant or descendant.Name == "Cage" then
            refreshBeaconCache(beacon, state)
        end
    end))
end

function registerWorkspaceObject(instance)
    if not instance then return end
    registerEnemy(instance)
    registerTank(instance)
    registerLandmine(instance)
    registerBeacon(instance)
end

function unregisterWorkspaceObject(instance)
    if trackedEnemies[instance] then disconnectEnemy(instance) end
    if trackedTanks[instance] then unregisterTank(instance) end
    if trackedLandmines[instance] then unregisterLandmine(instance) end
    if trackedBeacons[instance] then unregisterBeacon(instance) end
end

function checkLineOfSight(character, tankXAxis, raycastParams)
    local head = character and character:FindFirstChild("Head")
    if not head then return false end

    local rayDirection = tankXAxis.Position - head.Position
    if rayDirection.Magnitude == 0 then return false end

    local raycastResult = workspace:Raycast(head.Position, rayDirection, raycastParams)
    return not raycastResult or raycastResult.Instance:IsDescendantOf(tankXAxis.Parent)
end

function isMoving(character)
    local humanoid = character and character:FindFirstChild("Humanoid")
    if humanoid then
        return humanoid.MoveDirection.Magnitude > 0.05
    end
    return false
end

--// Warning detection and character sound tracking
function trackWarningSound(sound)
    if not AutoParryEnabled or (sound.Name ~= "Warning" and sound.Name ~= "PreFire") then return end

    if sound.Name == "PreFire" then
        if not sound.IsPlaying then
            sound:GetPropertyChangedSignal("IsPlaying"):Wait()
        end
        if AutoParryEnabled and sound.IsPlaying then
            fireBraceUnbreakable("Regular")
            task.wait(0.15)
            if AutoParryEnabled then
                fireParry("Regular", true)
            end
        end
        return
    end

    latestWarningId = latestWarningId + 1
    local myWarningId = latestWarningId

    if not sound.IsPlaying then
        sound:GetPropertyChangedSignal("IsPlaying"):Wait()
    end

    if not AutoParryEnabled or myWarningId ~= latestWarningId then return end

    if sound.IsPlaying and sound.TimeLength > 0 then
        local timeRemaining = sound.TimeLength - sound.TimePosition
        local waitTime = timeRemaining - SNIPER_PARRY_OFFSET

        if waitTime > BRACE_UNBREAKABLE_LEAD_TIME then
            fireBraceUnbreakable("Regular")
        end

        if waitTime > 0 then
            task.wait(waitTime)
        end

        if AutoParryEnabled and myWarningId == latestWarningId then
            fireParry("Regular", true)
        end
    end
end

characterSoundConnection = nil
function setupCharacter(character)
    if characterSoundConnection then
        characterSoundConnection:Disconnect()
        characterSoundConnection = nil
    end

    local rootPart = character:WaitForChild("HumanoidRootPart", 5)
    if not rootPart or character ~= LocalPlayer.Character then return end

    characterSoundConnection = rootPart.ChildAdded:Connect(function(child)
        if child:IsA("Sound") then
            task.spawn(trackWarningSound, child)
        end
    end)
end

if LocalPlayer.Character then
    task.spawn(setupCharacter, LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(setupCharacter)

function handleWarningPart(child)
    if not AutoParryEnabled or not child or child.Name ~= "Warning" or not child:IsA("BasePart") then return end
    if warningProcessed[child] or warningSizeConnections[child] then return end

    local function checkSizeAndParry()
        if not child or not child.Parent then return true end

        local size = child.Size
        local isType1 = math.abs(size.X - 0.1) < 0.05 and math.abs(size.Y - 90) < 0.1 and math.abs(size.Z - 90) < 0.1
        local isType2 = math.abs(size.X - 0.1) < 0.05 and math.abs(size.Y - 60) < 0.1 and math.abs(size.Z - 60) < 0.1
        local isType3 = math.abs(size.X - 10) < 0.1 and math.abs(size.Y - 1) < 0.1 and math.abs(size.Z - 120) < 0.1
        local isType4 = math.abs(size.X - 1) < 0.1 and math.abs(size.Y - 1) < 0.1 and math.abs(size.Z - 240) < 0.1

        if isType1 then
            warningProcessed[child] = true
            local cachedPosition = child.Position
            task.spawn(function()
                task.wait(2.35)
                if not AutoParryEnabled then return end

                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local targetPos = child.Parent and child.Position or cachedPosition
                    local distance = (hrp.Position - targetPos).Magnitude
                    if distance <= 47.5 then
                        fireBraceUnbreakable("Regular")
                    end
                end

                task.wait(BRACE_UNBREAKABLE_LEAD_TIME)
                if not AutoParryEnabled then return end

                char = LocalPlayer.Character
                hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local targetPos = child.Parent and child.Position or cachedPosition
                    local distance = (hrp.Position - targetPos).Magnitude
                    if distance <= 47.5 then
                        fireParry("Regular", true)
                    end
                end
            end)
            return true
        elseif isType2 then
            warningProcessed[child] = true
            local cachedPosition = child.Position
            task.spawn(function()
                task.wait(2.4)
                if not AutoParryEnabled then return end

                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local targetPos = child.Parent and child.Position or cachedPosition
                    local distance = (hrp.Position - targetPos).Magnitude
                    if distance <= 32.5 then
                        fireBraceUnbreakable("Regular")
                    end
                end

                task.wait(BRACE_UNBREAKABLE_LEAD_TIME)
                if not AutoParryEnabled then return end

                char = LocalPlayer.Character
                hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local targetPos = child.Parent and child.Position or cachedPosition
                    local distance = (hrp.Position - targetPos).Magnitude
                    if distance <= 32.5 then
                        fireParry("Regular", true)
                    end
                end
            end)
            return true
        elseif isType3 or isType4 then
            warningProcessed[child] = true
            trackedWarnings[child] = {
                creationTime = tick(),
                wasInRange = false,
                distanceThreshold = isType4 and 25 or 3
            }
            return true
        end
        return false
    end

    if not checkSizeAndParry() then
        local sizeConn
        sizeConn = child:GetPropertyChangedSignal("Size"):Connect(function()
            if checkSizeAndParry() then
                if sizeConn then sizeConn:Disconnect() end
                warningSizeConnections[child] = nil
            end
        end)
        warningSizeConnections[child] = sizeConn
        task.delay(2, function()
            if sizeConn then sizeConn:Disconnect() end
            if warningSizeConnections[child] == sizeConn then
                warningSizeConnections[child] = nil
            end
        end)
    end
end

workspace.DescendantAdded:Connect(function(descendant)
    if descendant.Name == "Warning" and descendant:IsA("BasePart") then
        handleWarningPart(descendant)
    elseif descendant:IsA("Model") and descendant.Name == "AchillesBeacon" then
        registerBeacon(descendant)
    end
end)

workspace.DescendantRemoving:Connect(function(descendant)
    if trackedWarnings[descendant] then
        trackedWarnings[descendant] = nil
    end
    if trackedBeacons[descendant] then
        unregisterBeacon(descendant)
    end
    local warningConn = warningSizeConnections[descendant]
    if warningConn then
        warningConn:Disconnect()
        warningSizeConnections[descendant] = nil
    end
end)

-- One-time startup discovery; all later additions/removals are event-driven.
for _, child in ipairs(workspace:GetChildren()) do
    registerWorkspaceObject(child)
end
for _, descendant in ipairs(workspace:GetDescendants()) do
    if descendant.Name == "Warning" and descendant:IsA("BasePart") then
        handleWarningPart(descendant)
    elseif descendant:IsA("Model") and descendant.Name == "AchillesBeacon" then
        registerBeacon(descendant)
    end
end

workspace.ChildAdded:Connect(function(child)
    registerWorkspaceObject(child)
end)

workspace.ChildRemoved:Connect(function(child)
    unregisterWorkspaceObject(child)
end)

--// Main Auto Parry Heartbeat loop
RunService.Heartbeat:Connect(function(dt)
    if not AutoParryEnabled or heartbeatBusy then return end
    heartbeatBusy = true
    local processingOk, processingError = pcall(function()

    local character = LocalPlayer.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return
    end

    -- Preserve BRACE when durability is critically low even if no parry is currently due.
    checkIdleBraceUnbreakable()

    if enemyCharacter ~= character then
        enemyCharacter = character
        enemyCharacterHead = character:FindFirstChild("Head")
        tankFilterDirty = true
        for enemy, state in pairs(trackedEnemies) do
            if state.raycastParams then
                state.raycastParams.FilterDescendantsInstances = { character, enemy }
            end
        end
    end

    if tankFilterDirty then
        rebuildTankIgnoreList()
    end

    local now = tick()

    -- Cached AchillesBeacon entries replace the former full Workspace descendant scan.
    for beacon, state in pairs(trackedBeacons) do
        local teleportSound = state.teleportSound
        local primaryPart = beacon.PrimaryPart
        if teleportSound and teleportSound.Parent and primaryPart then
            if teleportSound.IsPlaying then
                if teleportSound.TimePosition >= 0.725 and not state.hasParried then
                    fireBraceUnbreakable("Regular")
                end
                if teleportSound.TimePosition >= 0.825 then
                    if not state.hasParried then
                        local distance = (hrp.Position - primaryPart.Position).Magnitude
                        if distance <= 34 then
                            fireParry("Regular", true)
                            state.hasParried = true
                        end
                    end
                else
                    state.hasParried = false
                end
            else
                state.hasParried = false
            end
        end
    end

    for warningPart, data in pairs(trackedWarnings) do
        if not warningPart or not warningPart:IsDescendantOf(workspace) then
            trackedWarnings[warningPart] = nil
        elseif now - data.creationTime >= 0.6 then
            local localPos = warningPart.CFrame:PointToObjectSpace(hrp.Position)
            local halfSize = warningPart.Size / 2
            local closestPoint = Vector3.new(
                math.clamp(localPos.X, -halfSize.X, halfSize.X),
                math.clamp(localPos.Y, -halfSize.Y, halfSize.Y),
                math.clamp(localPos.Z, -halfSize.Z, halfSize.Z)
            )
            local distance = (localPos - closestPoint).Magnitude
            local inRange = distance <= data.distanceThreshold

            if inRange then
                if not data.wasInRange then
                    fireParry("Regular", true)
                end
                data.wasInRange = true
            else
                data.wasInRange = false
            end
        end
    end

    -- Landmines are registered once and their relevant part/sound references are cached.
    for mine, state in pairs(trackedLandmines) do
        local minePart = state.minePart
        local beepSound = state.beepSound
        if minePart and minePart.Parent and beepSound and beepSound:IsA("Sound") then
            local distance = (hrp.Position - minePart.Position).Magnitude
            if distance <= 50 and beepSound.IsPlaying then
                fireParry("Regular", true)
            end
        end
    end

    -- Tank RaycastParams and exclusion list are reused until the character/tank set changes.
    for tank, tankData in pairs(trackedTanks) do
        local tankXAxis = tankData.tankXAxis
        local chargeupSound = tankData.chargeupSound

        if tankXAxis and tankXAxis.Parent and chargeupSound and chargeupSound.Parent then
            local currentLOS = checkLineOfSight(character, tankXAxis, tankRaycastParams)
            if currentLOS then
                tankData.lastSeen = now
            end

            local hasGraceLOS = (now - tankData.lastSeen) <= 0.25
            local direction = hrp.Position - tankXAxis.Position
            local isInCone = false
            if direction.Magnitude > 0 then
                local directionToPlayer = direction.Unit
                local lookVector = tankXAxis.CFrame.LookVector
                local dotProduct = math.clamp(lookVector:Dot(directionToPlayer), -1, 1)
                local angle = math.deg(math.acos(dotProduct))
                if angle <= 15 then
                    isInCone = true
                end
            end

            if chargeupSound.IsPlaying and chargeupSound.TimeLength > 0 then
                local timeRemaining = (chargeupSound.TimeLength - chargeupSound.TimePosition) / math.max(0.01, chargeupSound.PlaybackSpeed)
                if hasGraceLOS and isInCone and timeRemaining <= 0.4 then
                    if AutoParryEnabled then
                        fireBraceUnbreakable("Tank")
                    end
                end

                if hasGraceLOS and isInCone and timeRemaining <= 0.3 then
                    if now - tankData.lastParriedTick > 1 then
                        if AutoParryEnabled then
                            fireParry("Tank", true)
                        end
                        tankData.lastParriedTick = now
                    end
                end
            end
        end
    end

    local currentEnemies = scanForEnemies(character)
    for enemy, enemyRoot in pairs(currentEnemies) do
        local state = trackedEnemies[enemy]
        if state and enemyRoot and enemyRoot.Parent then
            local distance = (hrp.Position - enemyRoot.Position).Magnitude

            if state.stunCooldown > 0 then
                state.stunCooldown = state.stunCooldown - dt
            end

            if enemy.Name == "Gunner" then
                local firingPoint = state.firingPoint
                local handle = state.gunHandle
                local firingSounds = state.firingSounds
                local anySoundPlaying = false

                if firingPoint and firingPoint.Parent and handle and handle.Parent
                    and enemy:IsDescendantOf(workspace) then

                    for _, sound in ipairs(firingSounds) do
                        if sound and sound.Parent and sound:IsDescendantOf(handle) and sound.IsPlaying then
                            anySoundPlaying = true
                            break
                        end
                    end

                    local now = os.clock()
                    if anySoundPlaying then
                        state.gunnerLastFireSoundTime = now
                    end
                    local recentlyFired = anySoundPlaying
                        or (now - (state.gunnerLastFireSoundTime or 0) <= 1)

                    -- A sound counts while playing and for one second after it last
                    -- played, including sounds too brief to overlap a Heartbeat.
                    if not recentlyFired then
                        state.gunnerParriedWhileFiring = false
                    elseif not state.stunIcon then

                        local preferredRange = enemy:GetAttribute("PreferredRange")
                        local rangeMultiplier = enemy:GetAttribute("RangeMultiplier")
                        local maximumDamage = enemy:GetAttribute("MaximumDamage")
                        local minimumDamage = enemy:GetAttribute("MinimumDamage")
                        local damageMultiplier = enemy:GetAttribute("DamageMultiplier")
                        local difficultyRatio = DifficultyRatioValue and DifficultyRatioValue.Value

                        if typeof(preferredRange) == "number"
                            and typeof(rangeMultiplier) == "number"
                            and typeof(maximumDamage) == "number"
                            and typeof(minimumDamage) == "number"
                            and typeof(damageMultiplier) == "number"
                            and typeof(difficultyRatio) == "number" then

                            local effectiveRange = preferredRange * rangeMultiplier
                            if effectiveRange > 0 then
                                -- Gunner targeting is based on the player's Head, not HRP.
                                -- The vector preserves vertical displacement, so the cone is fully 3D.
                                local playerHead = enemyCharacterHead
                                if not playerHead or not playerHead.Parent then
                                    playerHead = character:FindFirstChild("Head")
                                    enemyCharacterHead = playerHead
                                end

                                if playerHead then
                                    local firingPosition = firingPoint.WorldPosition
                                    local toPlayerHead = playerHead.Position - firingPosition
                                    local gunnerDistance = toPlayerHead.Magnitude

                                local baseDamage = math.clamp(
                                    maximumDamage * (1.3 - gunnerDistance / effectiveRange),
                                    minimumDamage,
                                    maximumDamage
                                )
                                local finalDamage = baseDamage * difficultyRatio * damageMultiplier

                                -- Leaving the effective damage range releases the lockout,
                                -- so re-entering range can trigger another parry even if
                                -- the same Fire sound has remained active.
                                if finalDamage < 34 then
                                    state.gunnerParriedWhileFiring = false
                                end

                                local retryDelay = 0.1
                                local canAttemptParry = not state.gunnerParriedWhileFiring
                                    and (now - (state.gunnerLastParryAttempt or 0)) >= retryDelay

                                if finalDamage >= 34 and canAttemptParry and gunnerDistance > 0 then
                                    -- Compare the muzzle's full 3D LookVector with the direction
                                    -- from the muzzle to the player's Head (horizontal + vertical).
                                    local firingDirection = firingPoint.WorldCFrame.LookVector
                                    local directionToHead = toPlayerHead.Unit
                                    local dot = math.clamp(firingDirection:Dot(directionToHead), -1, 1)
                                    local angle = math.deg(math.acos(dot))

                                    if angle <= 12.5 then
                                        -- Keep the player character in the raycast so the ray can
                                        -- confirm that it reaches the player rather than passing
                                        -- through the character as an excluded object.
                                        local rayParams = state.gunnerRaycastParams
                                        if rayParams then
                                            rayParams.FilterType = Enum.RaycastFilterType.Exclude
                                            rayParams.FilterDescendantsInstances = { enemy }

                                            local rayResult = workspace:Raycast(
                                                firingPosition,
                                                toPlayerHead,
                                                rayParams
                                            )

                                            local hasLineOfSight = not rayResult
                                                or rayResult.Instance:IsDescendantOf(character)

                                            if hasLineOfSight then
                                                fireParry("Regular", true)
                                                -- Retry periodically until StunIcon confirms success.
                                                state.gunnerLastParryAttempt = now
                                            end
                                        end
                                    end
                                end
                                end -- playerHead
                            end
                        end
                    end
                else
                    -- Missing/destroyed components must not leave stale debounce state.
                    state.gunnerParriedWhileFiring = false
                end

                continue
            end

            if enemy.Name == "Ranger" then
                if distance <= 75 then
                    local detonationSound = state.detonationSound
                    if detonationSound and detonationSound.Parent and detonationSound.IsPlaying and detonationSound.TimeLength > 0 then
                        local timeLeft = detonationSound.TimeLength - detonationSound.TimePosition
                        if timeLeft <= 0.23 and timeLeft > 0 then
                            fireBraceUnbreakable("Ranger")
                        end
                        if timeLeft <= 0.13 and timeLeft > 0 then
                            fireParry("Ranger", true)
                            -- This wait never influenced detection; keep its original duration off Heartbeat.
                            task.spawn(function()
                                task.wait(0.15)
                            end)
                        end
                    end
                end
                continue
            end

            if enemy.Name == "Jetpacker" then
                local sound = state.assignedSound
                if not sound or not sound.Parent or not sound.IsPlaying then
                    if sound then assignedSoundOwners[sound] = nil end
                    state.assignedSound = nil

                    for _, candidate in ipairs(state.chargeupSounds) do
                        if candidate and candidate.Parent and candidate:IsDescendantOf(enemy)
                            and candidate.IsPlaying then
                            sound = candidate
                            break
                        end
                    end

                    if not sound then
                        for _, candidate in ipairs(hrp:GetChildren()) do
                            if candidate.Name == "Chargeup" and candidate:IsA("Sound") and candidate.IsPlaying
                                and not assignedSoundOwners[candidate] then
                                sound = candidate
                                break
                            end
                        end
                    end

                    state.assignedSound = sound
                    if sound then assignedSoundOwners[sound] = enemy end
                end

                local matchedTier = nil
                for _, tier in ipairs(JETPACKER_RANGES) do
                    if distance >= tier.MinDistance and distance < tier.MaxDistance then
                        matchedTier = tier
                        break
                    end
                end

                if matchedTier and state.assignedSound and state.assignedSound.IsPlaying
                    and state.assignedSound.TimeLength > 0 and now >= state.cooldownUntil
                    and not state.pendingThread then
                    local timeLeft = state.assignedSound.TimeLength - state.assignedSound.TimePosition
                    local isReadyToFire = false

                    if matchedTier.MinDistance == 0 then
                        if timeLeft <= matchedTier.Threshold and timeLeft > (matchedTier.Threshold - 0.05) then
                            isReadyToFire = true
                        end
                    else
                        if timeLeft <= matchedTier.Threshold and timeLeft > 0 then
                            isReadyToFire = true
                        end
                    end

                    if isReadyToFire then
                        local delayBeforeParry = matchedTier.DelayBeforeParry
                        local tierCooldown = matchedTier.Cooldown
                        if delayBeforeParry > 0 then
                            local scheduledState = state
                            if delayBeforeParry >= BRACE_UNBREAKABLE_LEAD_TIME then
                                fireBraceUnbreakable("Regular")
                            end
                            state.pendingThread = task.spawn(function()
                                task.wait(delayBeforeParry)
                                if AutoParryEnabled and trackedEnemies[enemy] == scheduledState then
                                    fireParry("Regular", true)
                                    scheduledState.cooldownUntil = tick() + tierCooldown
                                end
                                if trackedEnemies[enemy] == scheduledState then
                                    scheduledState.pendingThread = nil
                                end
                            end)
                        else
                            fireParry("Regular", true)
                            state.cooldownUntil = tick() + matchedTier.Cooldown
                        end
                    end
                elseif not state.assignedSound or not state.assignedSound.IsPlaying then
                    if state.assignedSound then assignedSoundOwners[state.assignedSound] = nil end
                    state.assignedSound = nil
                end
                continue
            end

            if enemy.Name == "Trident" or enemy.Name == "Fusilier" or enemy.Name == "Cloaker"
                or enemy.Name == "APU" or enemy.Name == "Ares" then
                local animator = state.animator
                if (not state.animConn or not state.animConn.Connected) and animator then
                    state.animConn = animator.AnimationPlayed:Connect(function(track)
                        if track and track.Animation then
                            local animId = track.Animation.AnimationId
                            local extractedId = string.match(animId, "%d+")
                            local distThreshold = (enemy.Name == "Cloaker" or enemy.Name == "APU") and 25 or 33
                            local aresAttack = enemy.Name == "Ares" and ARES_ATTACKS[extractedId] or nil
                            local isAttackAnim = false

                            if enemy.Name == "Trident" and TRIDENT_ATTACK_IDS[extractedId] then
                                isAttackAnim = true
                            elseif enemy.Name == "Fusilier" then
                                local length = track.Length
                                if track.Animation.Name == "Animation" and length >= 1.145 and length <= 1.35 then
                                    isAttackAnim = true
                                end
                            elseif enemy.Name == "Cloaker" and extractedId == "8845733111" then
                                isAttackAnim = true
                            elseif enemy.Name == "APU" and extractedId == "12123986683" then
                                isAttackAnim = true
                            elseif enemy.Name == "Ares" and aresAttack then
                                isAttackAnim = true
                            end

                            if isAttackAnim then
                                if enemy.Name == "Ares" then
                                    local function isStillValidAresAttack()
                                        return AutoParryEnabled
                                            and trackedEnemies[enemy] == state
                                            and enemy:IsDescendantOf(workspace)
                                            and isAresAttackValid(enemy, state, aresAttack.Range, aresAttack.Cone, aresAttack.DistanceOnly)
                                    end

                                    local function executeAresUnbreakable()
                                        if isStillValidAresAttack() then
                                            fireBraceUnbreakable("Ares")
                                        end
                                    end

                                    local function executeAresParry()
                                        if isStillValidAresAttack() then
                                            fireParry("Regular", true)
                                        end
                                    end

                                    if aresAttack.UnbreakableDelay <= 0 then
                                        executeAresUnbreakable()
                                    else
                                        task.delay(aresAttack.UnbreakableDelay, executeAresUnbreakable)
                                    end
                                    task.delay(aresAttack.ParryDelay, executeAresParry)
                                    return
                                end

                                if enemy.Name == "Trident" then
                                    local prepCharacter = LocalPlayer.Character
                                    local prepHrp = prepCharacter and prepCharacter:FindFirstChild("HumanoidRootPart")
                                    local prepRoot = state.root
                                    if prepHrp and prepRoot and prepRoot.Parent
                                        and (prepHrp.Position - prepRoot.Position).Magnitude <= 33 then
                                        fireBraceUnbreakable("Trident")
                                    end
                                end

                                local function executeParry()
                                    local liveChar = LocalPlayer.Character
                                    local liveHrp = liveChar and liveChar:FindFirstChild("HumanoidRootPart")
                                    local liveRoot = state.root
                                    if AutoParryEnabled and trackedEnemies[enemy] == state
                                        and liveHrp and liveRoot and liveRoot.Parent
                                        and enemy:IsDescendantOf(workspace) then
                                        local currentDist = (liveHrp.Position - liveRoot.Position).Magnitude
                                        if currentDist <= distThreshold then
                                            fireParry(enemy.Name == "Trident" and "Trident" or "Regular", true)
                                        end
                                    end
                                end

                                if enemy.Name == "APU" then
                                    local function executeApuUnbreakable()
                                        local liveChar = LocalPlayer.Character
                                        local liveHrp = liveChar and liveChar:FindFirstChild("HumanoidRootPart")
                                        local liveRoot = state.root
                                        if AutoParryEnabled and trackedEnemies[enemy] == state
                                            and liveHrp and liveRoot and liveRoot.Parent
                                            and enemy:IsDescendantOf(workspace)
                                            and (liveHrp.Position - liveRoot.Position).Magnitude <= distThreshold then
                                            fireBraceUnbreakable("APU")
                                        end
                                    end

                                    -- APU: Unbreakable at +0.2s, then parry at +0.3s.
                                    task.delay(0.2, executeApuUnbreakable)
                                    task.delay(0.3, executeParry)
                                elseif enemy.Name == "Cloaker" then
                                    executeParry()
                                else
                                    task.delay(0.3, executeParry)
                                end
                            end
                        end
                    end)
                end
                continue
            elseif state.animConn then
                state.animConn:Disconnect()
                state.animConn = nil
            end

            local maxDistance = 31
            local activationTime = 0.175

            if enemy.Name == "Shielder" then
                maxDistance = isMoving(character) and 36 or 33
            elseif enemy.Name == "Pilot" then
                maxDistance = 11
            end

            if enemy.Name == "Shielder" or enemy.Name == "Cloaker" then
                local headPart = enemyCharacterHead or hrp
                local enemyHeadPart = state.headPart or enemy.PrimaryPart
                if headPart and enemyHeadPart then
                    local rayParams = state.raycastParams
                    local rayResult = workspace:Raycast(
                        headPart.Position,
                        enemyHeadPart.Position - headPart.Position,
                        rayParams
                    )
                    if rayResult then
                        maxDistance = 0
                    end
                end
            end

            if state.stunIcon or enemy.Name == "Pilot" then
                if not state.hadStunIcon then
                    state.stunCooldown = 1.6
                    state.timeInRange = 0
                    state.hadStunIcon = true
                end
            else
                state.hadStunIcon = false
            end

            if state.stunCooldown <= 0 then
                if distance <= maxDistance then
                    state.timeInRange = state.timeInRange + dt
                    if activationTime >= BRACE_UNBREAKABLE_LEAD_TIME
                        and state.timeInRange >= activationTime - BRACE_UNBREAKABLE_LEAD_TIME then
                        fireBraceUnbreakable("Regular")
                    end
                    if state.timeInRange >= activationTime then
                        fireParry("Regular", true)
                        state.timeInRange = 0
                    end
                else
                    state.timeInRange = 0
                end
            else
                state.timeInRange = 0
            end
        end
    end

    end)
    heartbeatBusy = false
    if not processingOk then
        warn("[AutoParry] Heartbeat processing error: " .. tostring(processingError))
    end
end)
