--// Event-driven AntiBlind: scan existing instances once, then react to additions.
task.spawn(function()
    local Lighting = game:GetService("Lighting")
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

    local connections = {}
    local antiBlindRunning = false

    local function hasAncestorNamed(instance, ancestorName)
        local current = instance.Parent

        while current and current ~= game do
            if current.Name == ancestorName then
                return true
            end
            current = current.Parent
        end

        return false
    end

    local function cleanWorkspaceInstance(instance)
        if not AntiBlindEnabled then
            return
        end

        if not instance:IsA("ParticleEmitter") then
            return
        end

        if hasAncestorNamed(instance, "GasGrenade")
            or (instance.Name == "Smoke" and hasAncestorNamed(instance, "SmokeLayers")) then
            instance:Destroy()
        end
    end

    local function cleanGuiInstance(instance)
        if not AntiBlindEnabled then
            return
        end

        if instance.Name == "FlashScreen"
            or instance.Name == "GasScreen"
            or instance.Name == "SmokeScreen" then
            instance:Destroy()
        end
    end

    local function disconnectAll()
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        table.clear(connections)
    end

    setAntiBlind = function(enabled)
        if enabled then
            if antiBlindRunning then
                return
            end
            antiBlindRunning = true

            -- New particle emitters are checked only when they are added.
            table.insert(connections, workspace.DescendantAdded:Connect(cleanWorkspaceInstance))

            -- Lighting blindness effect.
            table.insert(connections, Lighting.ChildAdded:Connect(function(child)
                if AntiBlindEnabled and child.Name == "Blind" then
                    child:Destroy()
                end
            end))

            -- New screen effects.
            table.insert(connections, PlayerGui.DescendantAdded:Connect(cleanGuiInstance))

            -- One-time cleanup of instances that already exist.
            for _, child in ipairs(Lighting:GetChildren()) do
                if child.Name == "Blind" then
                    child:Destroy()
                end
            end

            for _, instance in ipairs(workspace:GetDescendants()) do
                cleanWorkspaceInstance(instance)
            end

            for _, instance in ipairs(PlayerGui:GetDescendants()) do
                cleanGuiInstance(instance)
            end
        else
            antiBlindRunning = false
            disconnectAll()
        end
    end

    setAntiBlind(AntiBlindEnabled)
end)
