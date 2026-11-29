function updateVisuals()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") then
            local name = obj.Name
            local shouldBeHighlighted = false
            local highlightColor = Color3.fromRGB(255, 255, 255)

            if RegularVisualsEnabled then
                if name == "Sniper" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(200, 0, 0)
                elseif name == "Jetpacker" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(255, 225, 0)
                elseif name == "Gunner" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(85, 200, 140)
                elseif name == "Engineer" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(170, 255, 255)
                elseif name == "Confidant" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(255, 255, 200)
                elseif name == "Sergeant" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(255, 170, 255)
                elseif name == "Tranquilizer" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(255, 120, 0)
                elseif name == "Medic" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(170, 85, 255)
                end
            end

            if MechanicalVisualsEnabled then
                if name == "Tank" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(255, 255, 255)
                elseif name == "Platform" then
                    shouldBeHighlighted = true
                    highlightColor = Color3.fromRGB(255, 255, 255)
                end
            end

            local hl = obj:FindFirstChild("ESPHighlight")
            if shouldBeHighlighted then
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "ESPHighlight"
                    hl.FillTransparency = 1
                    hl.OutlineTransparency = 0.4
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = obj
                end
                hl.OutlineColor = highlightColor
            else
                if hl then
                    hl:Destroy()
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.5)
        updateVisuals()
    end
end)
