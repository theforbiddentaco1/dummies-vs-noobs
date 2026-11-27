task.spawn(function()
    while true do
        task.wait(0.2)
        if AutoQTEEnabled then
            local character = LocalPlayer.Character
            if character then
                local foundTrident = character:FindFirstChild("TridentGrapple", true)
                if foundTrident and foundTrident:IsA("AlignPosition") then
                    task.wait(1.6)
                    local successRemote = ReplicatedStorage:WaitForChild("Remotes", 5) and ReplicatedStorage.Remotes:WaitForChild("Replication", 5) and ReplicatedStorage.Remotes.Replication:WaitForChild("Trident_QTE_Success", 5)
                    if successRemote and successRemote:IsA("RemoteEvent") then
                        successRemote:FireServer()
                    end
                end
            end
        end
    end
end)
