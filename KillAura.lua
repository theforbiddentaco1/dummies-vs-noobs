visSegments, visThickness = 64, 0.175
visColor, visTransparency, visHeightOffset = Color3.fromHex("#FFFFFF"), 0.15, -1.5
VisFolder, VisAnchor = nil, nil

destroyVisualizer = function()
    if VisFolder then pcall(function() VisFolder:Destroy() end) end
    VisFolder, VisAnchor = nil, nil
end

createVisualizer = function()
    destroyVisualizer()
    if not KillAuraEnabled or MaxRadiusEnabled then return end

    VisFolder = Instance.new("Folder")
    VisFolder.Name, VisFolder.Parent = "AuraRangeVisualizer", workspace

    VisAnchor = Instance.new("Part")
    VisAnchor.Name, VisAnchor.Anchored, VisAnchor.CanCollide, VisAnchor.CanQuery, VisAnchor.CanTouch, VisAnchor.Transparency, VisAnchor.Size, VisAnchor.Parent = "Anchor", true, false, false, false, 1, Vector3.new(1, 1, 1), VisFolder

    local halfSpan = math.rad(KillAuraAngle / 2)
    local isFullCircle = (KillAuraAngle >= 360)
    local segments = isFullCircle and visSegments or math.max(1, math.floor(visSegments * (KillAuraAngle / 360)))

    local prevAttachment = nil

    for i = 0, segments do
        local theta = isFullCircle and ((i / segments) * math.pi * 2) or (-halfSpan + (i / segments) * (2 * halfSpan))
        local pos = Vector3.new(math.sin(theta) * KillAuraRange, 0, -math.cos(theta) * KillAuraRange)

        local att = Instance.new("Attachment")
        att.Position = pos
        att.Parent = VisAnchor

        if i == 0 and not isFullCircle then
            local centerAtt = Instance.new("Attachment")
            centerAtt.Position = Vector3.zero
            centerAtt.Parent = VisAnchor

            local radialBeam = Instance.new("Beam")
            radialBeam.Attachment0, radialBeam.Attachment1, radialBeam.FaceCamera, radialBeam.Width0, radialBeam.Width1, radialBeam.Color, radialBeam.Transparency, radialBeam.LightInfluence, radialBeam.Parent = centerAtt, att, true, visThickness, visThickness, ColorSequence.new(visColor), NumberSequence.new(visTransparency), 0, VisFolder
        end

        if prevAttachment then
            local beam = Instance.new("Beam")
            beam.Attachment0, beam.Attachment1, beam.FaceCamera, beam.Width0, beam.Width1, beam.Color, beam.Transparency, beam.LightInfluence, beam.Parent = prevAttachment, att, true, visThickness, visThickness, ColorSequence.new(visColor), NumberSequence.new(visTransparency), 0, VisFolder
        end

        prevAttachment = att

        if i == segments and not isFullCircle then
            local centerAtt2 = Instance.new("Attachment")
            centerAtt2.Position = Vector3.zero
            centerAtt2.Parent = VisAnchor

            local radialBeam2 = Instance.new("Beam")
            radialBeam2.Attachment0, radialBeam2.Attachment1, radialBeam2.FaceCamera, radialBeam2.Width0, radialBeam2.Width1, radialBeam2.Color, radialBeam2.Transparency, radialBeam2.LightInfluence, radialBeam2.Parent = centerAtt2, att, true, visThickness, visThickness, ColorSequence.new(visColor), NumberSequence.new(visTransparency), 0, VisFolder
        end
    end
end

updateVisualizerDimensions = function()
    if KillAuraEnabled and not MaxRadiusEnabled then
        createVisualizer()
    end
end

RunService.RenderStepped:Connect(function()
    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if KillAuraEnabled and not MaxRadiusEnabled and rootPart then
        if not VisFolder then createVisualizer() end
        if VisAnchor then 
            local look = rootPart.CFrame.LookVector
            local flatLook = Vector3.new(look.X, 0, look.Z)
            if flatLook.Magnitude > 0 then
                VisAnchor.CFrame = CFrame.new(rootPart.Position + Vector3.new(0, visHeightOffset, 0), rootPart.Position + Vector3.new(0, visHeightOffset, 0) + flatLook)
            else
                VisAnchor.CFrame = CFrame.new(rootPart.Position + Vector3.new(0, visHeightOffset, 0))
            end
        end
    else
        if VisFolder then destroyVisualizer() end
    end
end)

auraTools = { "Shovel", "Overcharger", "Rallying Cry", "Machete", "Torqueblade", "Handaxes", "Stealth Knife", "Aerorig" }

task.spawn(function()
    while true do
        task.wait(0.2)
        if KillAuraEnabled and LocalPlayer.Character then
            local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot then
                local availableAuraTools = {}
                for _, toolName in ipairs(auraTools) do
                    local tool = LocalPlayer.Character:FindFirstChild(toolName)
                    if tool then table.insert(availableAuraTools, tool) end
                end
                
                if #availableAuraTools > 0 then
                    local tickRandomNumber = math.random(1, 75000)
                    local targetsInTickRange = {}
                    local baseRange = MaxRadiusEnabled and 5000 or KillAuraRange
                    
                    for _, object in ipairs(workspace:GetChildren()) do
                        if object:IsA("Model") and not Players:GetPlayerFromCharacter(object) then
                            for _, descendant in ipairs(object:GetDescendants()) do
                                if descendant:IsA("Humanoid") and descendant.Health > 0 then
                                    local parentModel = descendant.Parent
                                    local enemyRoot = parentModel and (parentModel:FindFirstChild("HumanoidRootPart") or parentModel.PrimaryPart) 
                                        or object.PrimaryPart 
                                        or object:FindFirstChild("HumanoidRootPart")
                                    
                                    if enemyRoot then
                                        local distance = (myRoot.Position - enemyRoot.Position).Magnitude
                                        local dirToEnemy = Vector3.new(enemyRoot.Position.X - myRoot.Position.X, 0, enemyRoot.Position.Z - myRoot.Position.Z)
                                        local inAngle = true
                                        if KillAuraAngle < 360 and dirToEnemy.Magnitude > 0 then
                                            local lookVector = Vector3.new(myRoot.CFrame.LookVector.X, 0, myRoot.CFrame.LookVector.Z)
                                            if lookVector.Magnitude > 0 then
                                                lookVector = lookVector.Unit
                                                dirToEnemy = dirToEnemy.Unit
                                                local dot = math.clamp(lookVector:Dot(dirToEnemy), -1, 1)
                                                local angle = math.deg(math.acos(dot))
                                                if angle > KillAuraAngle / 2 then
                                                    inAngle = false
                                                end
                                            end
                                        end

                                        local isTargetValidForAnyEquippedTool = false
                                        for _, tool in ipairs(availableAuraTools) do
                                            local targetRange = (tool.Name == "Aerorig") and 25 or baseRange
                                            if distance <= targetRange and inAngle then
                                                isTargetValidForAnyEquippedTool = true
                                                break
                                            end 
                                        end
                                        if isTargetValidForAnyEquippedTool then
                                            table.insert(targetsInTickRange, descendant)
                                        end
                                    end
                                end
                            end
                        end
                    end
                     
                    if #targetsInTickRange > 0 then
                        for _, enemyHumanoid in ipairs(targetsInTickRange) do
                            for _, tool in ipairs(availableAuraTools) do
                                local enemyRoot = enemyHumanoid.Parent and (enemyHumanoid.Parent:FindFirstChild("HumanoidRootPart") or enemyHumanoid.Parent.PrimaryPart)
                                if enemyRoot then
                                    local distance = (myRoot.Position - enemyRoot.Position).Magnitude
                                    local dirToEnemy = Vector3.new(enemyRoot.Position.X - myRoot.Position.X, 0, enemyRoot.Position.Z - myRoot.Position.Z)
                                    local inAngle = true
                                    if KillAuraAngle < 360 and dirToEnemy.Magnitude > 0 then
                                        local lookVector = Vector3.new(myRoot.CFrame.LookVector.X, 0, myRoot.CFrame.LookVector.Z)
                                        if lookVector.Magnitude > 0 then
                                            lookVector = lookVector.Unit
                                            dirToEnemy = dirToEnemy.Unit
                                            local dot = math.clamp(lookVector:Dot(dirToEnemy), -1, 1)
                                            local angle = math.deg(math.acos(dot))
                                            if angle > KillAuraAngle / 2 then
                                                inAngle = false
                                            end
                                        end
                                    end

                                    local maxToolRange = (tool.Name == "Aerorig") and 25 or baseRange
                                    
                                    if distance <= maxToolRange and inAngle then
                                        local verifyHit = tool:FindFirstChild("VerifyHit")
                                        if verifyHit and verifyHit:IsA("RemoteEvent") then
                                            if tool.Name == "Aerorig" then
                                                verifyHit:FireServer(enemyHumanoid)
                                            elseif tool.Name == "Stealth Knife" then
                                                verifyHit:FireServer(enemyHumanoid, tickRandomNumber, true)
                                            else
                                                verifyHit:FireServer(enemyHumanoid, tickRandomNumber)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)
