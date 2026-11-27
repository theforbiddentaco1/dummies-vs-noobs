-- Roblox modular loader
-- Put the files from /src into one public GitHub repository, preserving filenames.
-- Replace the two placeholders below with your GitHub username and repository.

local BASE_URL = "https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPOSITORY/main/src"

-- All split files share this environment. That preserves cross-file references
-- from the original script without putting every feature back in one giant file.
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

-- Order matters: Core creates shared services/state/UI containers first.
-- Feature modules load next; UI.lua is last so every existing button callback
-- can see its feature functions as soon as the interface appears.
local files = {
    "Core.lua",
    "Visuals.lua",
    "AntiBlind.lua",
    "MercyYourself.lua",
    "AutoPlace.lua",
    "BeamAndHealing.lua",
    "WeaponMods.lua",
    "Hitboxes.lua",
    "KillAura.lua",
    "AutoQTE.lua",
    "Kaboom.lua",
    "AutoParry.lua",
    "UI.lua",
}

for _, fileName in ipairs(files) do
    fetchAndRun(fileName)
end

print("[ModularLoader] All modules loaded.")
