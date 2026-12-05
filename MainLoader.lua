-- Modular loader for the GitHub repository root.
-- Keep MainLoader.lua and all module .lua files in the repository's main directory.

local BASE_URL = "https://raw.githubusercontent.com/theforbiddentaco1/dummies-vs-noobs/main"

-- All split files share this environment so existing cross-file references remain available.
local baseEnvironment = getfenv()
local sharedEnvironment = setmetatable({}, {
    __index = baseEnvironment
})

local function fetchAndRun(fileName)
    local url = BASE_URL .. "/" .. fileName

    local requestOk, source = pcall(function()
        return game:HttpGet(url)
    end)

    if not requestOk or type(source) ~= "string" or source == "" then
        error("[ModularLoader] Could not download " .. fileName .. ": " .. tostring(source))
    end

    local chunk, compileError = loadstring(source, "@" .. fileName)
    if not chunk then
        error("[ModularLoader] Compile error in " .. fileName .. ": " .. tostring(compileError))
    end

    if type(setfenv) ~= "function" then
        error("[ModularLoader] This environment does not expose setfenv; shared modules cannot be loaded.")
    end

    setfenv(chunk, sharedEnvironment)

    local runOk, runError = pcall(chunk)
    if not runOk then
        error("[ModularLoader] Runtime error in " .. fileName .. ": " .. tostring(runError))
    end

    print("[ModularLoader] Loaded " .. fileName)
end

-- Theme must load first because Core.lua and UI.lua read THEME values.
-- Core creates shared state and the main GUI; feature modules load before UI.lua.
local files = {
    "Theme.lua",
    "Core.lua",
    "Visuals.lua",
    "AntiBlind.lua",
    "MercyYourself.lua",
    "AutoPlace.lua",
    "BeamAndHealing.lua",
    "WeaponMods.lua",
    "BolterCoins.lua",
    "AutoRefill.lua",
    "Hitboxes.lua",
    "KillAura.lua",
    "AutoQTE.lua",
    "Kaboom.lua",
    "AutoParry.lua",
    "UI.lua",
    "Shop.lua",
}

for _, fileName in ipairs(files) do
    fetchAndRun(fileName)
end

print("[ModularLoader] All modules loaded.")
