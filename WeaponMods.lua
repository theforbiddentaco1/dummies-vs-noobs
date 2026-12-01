--// Weapon profiles and modifications
activeConnections = {}

weaponProfiles = {
    ["SMG"] = { Spread = 0.22, Ammo = 5, BulletSpeed = 4250, HasAmmoLoop = true  },
    ["Twinface"] = { Spread = 0, BulletSpeed = 4250 },
    ["Loose Trigger"] = { Spread = 0.22, Ammo = 5, Firerate = 850, BulletSpeed = 4500, HasAmmoLoop = true  },

    ["Rifle"] = { Spread = 0, Ammo = 5, HasAmmoLoop = true },
    ["Bolter"] = { Spread = 0, Ammo = 5, HasAmmoLoop = true },
    ["Harpoon Gun"] = { Spread = 0, Ammo = 5, BulletSpeed = 4250, GrappleCooldown = 0.5, HasAmmoLoop = true },
    
    ["Medical Bow"] = { Spread = 0, BulletSpeed = 1250 },
    ["Recurve"] = { Spread = 0, BulletSpeed = 3500, ClipSize = 4, HasAmmoLoop = true },
    ["Vitabow"] = { Spread = 0, BulletSpeed = 1250},

    ["Akimbo"] = { Spread = 0, Ammo = 5, BulletSpeed = 4250, HasAmmoLoop = true },
    ["Gunslingers"] = { Spread = 0, Ammo = 5, BulletSpeed = 6000, HasAmmoLoop = true },
    ["Voltaic Impact"] = { Spread = 0, Ammo = 5, BulletSpeed = 20000, HasAmmoLoop = true },

    ["DMR"] = { Spread = 0, Ammo = 5, HasAmmoLoop = true },
    ["Gift of Fire"] = { Spread = 0, Ammo = 5, HasAmmoLoop = true },
    ["Grenadier's Choice"] = { Spread = 0, Ammo = 5, HasAmmoLoop = true },
    ["Armour Peeler"] = { Spread = 0, Ammo = 5, Firerate = 135, FullChargeTime = 0.02, BulletSpeed = 45000, HasAmmoLoop = true },
    
    ["Burst Rifle"] = { Spread = 0.22, BurstCount = 5, BulletSpeed = 4250, BurstFirerate = math.huge, Firerate = 775, Ammo = 5, HasAmmoLoop = true },
    ["Steelforge"] = { Spread = 0.22, BurstCount = 5, BulletSpeed = 4250, BurstFirerate = math.huge, Firerate = 775, Ammo = 5, HasAmmoLoop = true },
    ["Stonewall"] = { Spread = 0.3, BurstCount = 5, BulletSpeed = 4250, BurstFirerate = math.huge, Firerate = 775, Ammo = 5, HasAmmoLoop = true },

    ["Shotgun"] = { Spread = 0.4, Ammo = 5, BulletSpeed = 4250, HasAmmoLoop = true },
    ["Hallsweeper"] = { Spread = 0.25, Ammo = 5, BulletSpeed = 4250, HasAmmoLoop = true },
    ["Sprinter's Streak"] = { Spread = 0.4, Ammo = 5, BulletSpeed = 4250, HasAmmoLoop = true },
        
    ["Jetpack"] = { RefillRate = 99999, JetCooldown = 0.3, SlamCooldown = 0, ThrustSpeed = 205 },
    ["Aerorig"] = { AccelerationPerSecond = 7, FuelInSeconds = 10000, GrappleMaxDistance = 100000, GrappleProjectileSpeed = 50000, GravityMultiplier = 10, PlayerControlAcceleration = 6.5, SnapoffDistance = 2, VelocityLimit = 170 },
    ["Terminal Velocity"] = { RefillRate = 99999, JetCooldown = 0.3, SlamCooldown = 0, ThrustSpeed = 275 },
    
    ["Shockwave Device"] = { LaserRange = 5500, ChargeTime = 0.01 },
    ["BRACE"] = { WalkspeedDebuff = -0.135 },
    ["Stealth Knife"] = { BackstabConeDegrees = 360 }
}

function clearConnections()
    for wpn, connection in pairs(activeConnections) do 
        if connection then connection:Disconnect() end 
    end
    table.clear(activeConnections)
end

local trackedBolters = setmetatable({}, { __mode = "k" })
local bolterDescendantConnections = setmetatable({}, { __mode = "k" })
local detonatorValueConnections = setmetatable({}, { __mode = "k" })

local function isDetonatorValue(instance)
    return instance
        and (instance:IsA("NumberValue") or instance:IsA("IntValue"))
        and instance.Name == "Detonators"
end

local function enforceDetonatorValue(valueObject)
    if not WeaponModEnabled or not isDetonatorValue(valueObject) then
        return
    end

    if not valueObject:IsDescendantOf(game) then
        return
    end

    if valueObject.Value ~= 2 then
        pcall(function()
            valueObject.Value = 2
        end)
    end
end

local function watchDetonatorValue(instance)
    if not isDetonatorValue(instance) then
        return
    end

    if not detonatorValueConnections[instance] then
        detonatorValueConnections[instance] = instance:GetPropertyChangedSignal("Value"):Connect(function()
            enforceDetonatorValue(instance)
        end)
    end

    enforceDetonatorValue(instance)
end

local function findBolterAncestor(instance)
    local current = instance

    while current and current ~= game do
        if current:IsA("Tool") and current.Name == "Bolter" then
            return current
        end

        current = current.Parent
    end

    return nil
end

local function trackBolter(tool)
    if not tool or not tool:IsA("Tool") or tool.Name ~= "Bolter" then
        return
    end

    if trackedBolters[tool] then
        return
    end

    trackedBolters[tool] = true

    bolterDescendantConnections[tool] = tool.DescendantAdded:Connect(function(descendant)
        watchDetonatorValue(descendant)
    end)

    for _, descendant in ipairs(tool:GetDescendants()) do
        watchDetonatorValue(descendant)
    end
end

for _, instance in ipairs(game:GetDescendants()) do
    if instance:IsA("Tool") and instance.Name == "Bolter" then
        trackBolter(instance)
    end
end

game.DescendantAdded:Connect(function(instance)
    if instance:IsA("Tool") and instance.Name == "Bolter" then
        trackBolter(instance)
        return
    end

    local bolter = findBolterAncestor(instance)
    if bolter then
        trackBolter(bolter)
        watchDetonatorValue(instance)
    end
end)

-- Keep a small safety scan for renamed/replaced values and tools that are moved around.
task.spawn(function()
    while true do
        task.wait(0.1)

        for bolter in pairs(trackedBolters) do
            if bolter:IsDescendantOf(game) and bolter.Name == "Bolter" then
                for _, descendant in ipairs(bolter:GetDescendants()) do
                    watchDetonatorValue(descendant)
                end
            else
                trackedBolters[bolter] = nil

                local connection = bolterDescendantConnections[bolter]
                if connection then
                    connection:Disconnect()
                    bolterDescendantConnections[bolter] = nil
                end
            end
        end
    end
end)

function applyWeaponMods(Weapon)
    if not WeaponModEnabled then return end
    if activeConnections[Weapon] then return end

    local profile = weaponProfiles[Weapon.Name]
    if not profile then return end

    for attrName, attrValue in pairs(profile) do
        if attrName ~= "HasAmmoLoop" then
            Weapon:SetAttribute(attrName, attrValue)
        end
    end

    if profile.HasAmmoLoop then
        local conn = Weapon:GetAttributeChangedSignal("Ammo"):Connect(function()
            if WeaponModEnabled then 
                Weapon:SetAttribute("Ammo", 2) 
            end
        end)
        activeConnections[Weapon] = conn
    end
end

task.spawn(function()
    while true do
        task.wait(0.25)
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local character = LocalPlayer.Character
        
        if WeaponModEnabled then
            for bolter in pairs(trackedBolters) do
                if bolter.Parent and bolter.Name == "Bolter" then
                    applyBolterDetonators(bolter)
                else
                    trackedBolters[bolter] = nil
                end
            end
        end

        if WeaponModEnabled and backpack then
            for wpn, connection in pairs(activeConnections) do
                if wpn.Parent ~= backpack and (not character or wpn.Parent ~= character) then
                    if connection then connection:Disconnect() end
                    activeConnections[wpn] = nil
                end
            end
            
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    applyWeaponMods(tool)
                end
            end
            
            if character then
                for _, tool in ipairs(character:GetChildren()) do
                    if tool:IsA("Tool") then
                        applyWeaponMods(tool)
                    end
                end
            end
        else
            clearConnections()
        end
    end
end)
