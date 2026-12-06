--// Auto Refill: PROXY charge selling + automatic weapon reloads
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

AutoRefillEnabled = AutoRefillEnabled ~= false

local AMMO_LIMIT = 98.8
local CHECK_INTERVAL = 0.05
local PROXY_FIRE_COOLDOWN = 0.3
local RELOAD_FIRE_INTERVAL = 0.4

local lastProxyFire = 0
local lastReloadFire = {}

-- If this module is loaded again, the previous worker exits on its next check.
AutoRefillWorkerId = (tonumber(AutoRefillWorkerId) or 0) + 1
local workerId = AutoRefillWorkerId

local RELOAD_TOOL_NAMES = {
    "Parabolic Hydra",
    "Intraplanar Device",
}

local function getChargeCount(tool)
    local value = tool:FindFirstChild("ChargesToSell")
    if value and value:IsA("ValueBase") then
        return tonumber(value.Value) or 0
    end

    return tonumber(tool:GetAttribute("ChargesToSell")) or 0
end

local function findTool(toolName)
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    local tool = character and character:FindFirstChild(toolName)
    if tool and tool:IsA("Tool") then
        return tool
    end

    tool = backpack and backpack:FindFirstChild(toolName)
    if tool and tool:IsA("Tool") then
        return tool
    end

    return nil
end

local function findProxy()
    return findTool("PROXY")
end

local function getReloadTools()
    local found = {}

    for _, toolName in ipairs(RELOAD_TOOL_NAMES) do
        local tool = findTool(toolName)
        if tool then
            found[#found + 1] = tool
        end
    end

    return found
end

local function tryReload(tool, now)
    local ammo = tonumber(tool:GetAttribute("Ammo"))
    local clipSize = tonumber(tool:GetAttribute("ClipSize"))

    if not ammo or not clipSize or ammo >= clipSize then
        lastReloadFire[tool] = nil
        return
    end

    local previousFire = lastReloadFire[tool] or 0
    if now - previousFire < RELOAD_FIRE_INTERVAL then
        return
    end

    local remote = tool:FindFirstChild("VerifyReload")
    if not (remote and remote:IsA("RemoteEvent")) then
        return
    end

    -- Recheck that the tool is still held or in the Backpack before firing.
    if tool.Parent ~= LocalPlayer.Character
        and tool.Parent ~= LocalPlayer:FindFirstChildOfClass("Backpack") then
        lastReloadFire[tool] = nil
        return
    end

    lastReloadFire[tool] = now
    remote:FireServer()
end

task.spawn(function()
    while AutoRefillWorkerId == workerId do
        if AutoRefillEnabled then
            pcall(function()
                local now = os.clock()

                -- Existing PROXY charge-selling behavior.
                local stats = LocalPlayer:FindFirstChild("leaderstats")
                local ammo = stats and stats:FindFirstChild("Ammo")
                local proxy = findProxy()
                local ammoValue = ammo and tonumber(ammo.Value)

                if proxy and ammoValue and ammoValue <= AMMO_LIMIT
                    and getChargeCount(proxy) > 0
                    and now - lastProxyFire >= PROXY_FIRE_COOLDOWN then

                    local remote = proxy:FindFirstChild("SellCharges")
                    if remote and remote:IsA("RemoteEvent") then
                        lastProxyFire = now
                        remote:FireServer()
                    end
                end

                -- Reload either supported weapon, whether equipped or in Backpack.
                local activeTools = {}
                for _, tool in ipairs(getReloadTools()) do
                    activeTools[tool] = true
                    tryReload(tool, now)
                end

                -- Drop references to tools that are no longer present.
                for tool in pairs(lastReloadFire) do
                    if not activeTools[tool] then
                        lastReloadFire[tool] = nil
                    end
                end
            end)
        else
            table.clear(lastReloadFire)
        end

        task.wait(CHECK_INTERVAL)
    end

    -- Release retained tool references when this worker is superseded.
    table.clear(lastReloadFire)
end)
