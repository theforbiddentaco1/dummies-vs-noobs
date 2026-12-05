--// Auto Refill: respawn-safe PROXY charge selling watcher
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
AutoRefillEnabled = AutoRefillEnabled ~= false

local AMMO_LIMIT = 98.8
local CHECK_INTERVAL = 0.12
local FIRE_COOLDOWN = 0.3
local lastFire = 0

local function getChargeCount(tool)
    local value = tool:FindFirstChild("ChargesToSell")
    if value and value:IsA("ValueBase") then
        return tonumber(value.Value) or 0
    end
    return tonumber(tool:GetAttribute("ChargesToSell")) or 0
end

local function findProxy()
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local tool = character and character:FindFirstChild("PROXY")
    if not (tool and tool:IsA("Tool")) then
        tool = backpack and backpack:FindFirstChild("PROXY")
    end
    return tool and tool:IsA("Tool") and tool or nil
end

task.spawn(function()
    while true do
        if AutoRefillEnabled then
            pcall(function()
                local stats = LocalPlayer:FindFirstChild("leaderstats")
                local ammo = stats and stats:FindFirstChild("Ammo")
                local proxy = findProxy()
                local ammoValue = ammo and tonumber(ammo.Value)
                if proxy and ammoValue and ammoValue <= AMMO_LIMIT
                    and getChargeCount(proxy) > 0
                    and os.clock() - lastFire >= FIRE_COOLDOWN then
                    local remote = proxy:FindFirstChild("SellCharges")
                    if remote and remote:IsA("RemoteEvent") then
                        remote:FireServer()
                        lastFire = os.clock()
                    end
                end
            end)
        end
        task.wait(CHECK_INTERVAL)
    end
end)
