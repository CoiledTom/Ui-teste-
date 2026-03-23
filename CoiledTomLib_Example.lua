--[[
    CoiledTomLib — Usage Example
    Load this AFTER CoiledTomLib.lua (or inline require)
]]

local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/CoiledTom/ShadowOpsHub/refs/heads/main/CoiledTomLib.lua"))()
-- Or if local: local Lib = require(path.to.CoiledTomLib)

local Win = Lib:CreateWindow({
    Title      = "CoiledTom Hub",
    Subtitle   = "v1.0",
    Size       = UDim2.new(0, 480, 0, 420),
    ToggleKey  = Enum.KeyCode.RightShift,
})

-- ── Combat Tab ──────────────────────────────────────────────────────────────

local Combat = Win:AddTab({ Name = "Combat", Icon = "⚔" })

local AimSection = Combat:AddSection("Aimbot")

AimSection:AddToggle({
    Name     = "Aimbot",
    Key      = "aimbot_enabled",
    Default  = false,
    Callback = function(v) print("Aimbot:", v) end,
})

AimSection:AddSlider({
    Name     = "FOV",
    Key      = "aimbot_fov",
    Min      = 10, Max = 360, Step = 5,
    Default  = 90,
    Suffix   = "°",
    Callback = function(v) print("FOV:", v) end,
})

AimSection:AddSlider({
    Name     = "Smoothness",
    Key      = "aimbot_smooth",
    Min      = 1, Max = 20, Step = 1,
    Default  = 8,
    Callback = function(v) print("Smooth:", v) end,
})

AimSection:AddDropdown({
    Name     = "Target Part",
    Key      = "aimbot_part",
    Items    = { "Head", "Torso", "HumanoidRootPart" },
    Default  = "Head",
    Callback = function(v) print("Part:", v) end,
})

AimSection:AddKeybind({
    Name     = "Aimbot Key",
    Key      = "aimbot_key",
    Default  = Enum.KeyCode.Q,
    Callback = function(k) print("Keybind:", k) end,
})

local ESPSection = Combat:AddSection("ESP")

ESPSection:AddToggle({ Name="ESP Boxes",    Key="esp_boxes",    Default=false })
ESPSection:AddToggle({ Name="ESP Names",    Key="esp_names",    Default=false })
ESPSection:AddToggle({ Name="ESP Health",   Key="esp_health",   Default=false })
ESPSection:AddToggle({ Name="ESP Tracers",  Key="esp_tracers",  Default=false })
ESPSection:AddSlider({ Name="Max Distance", Key="esp_dist", Min=50, Max=2000, Step=50, Default=500, Suffix="st" })

-- ── Player Tab ───────────────────────────────────────────────────────────────

local Player = Win:AddTab({ Name = "Player", Icon = "👤" })

local MovSection = Player:AddSection("Movement")

MovSection:AddToggle({ Name="God Mode",     Key="godmode",    Default=false })
MovSection:AddToggle({ Name="Noclip",       Key="noclip",     Default=false })
MovSection:AddToggle({ Name="Fly",          Key="fly",        Default=false })
MovSection:AddSlider({ Name="WalkSpeed",    Key="walkspeed",  Min=16, Max=200, Step=2, Default=16 })
MovSection:AddSlider({ Name="JumpPower",    Key="jumppower",  Min=50, Max=500, Step=10, Default=50 })

local MiscSection = Player:AddSection("Misc")

MiscSection:AddToggle({ Name="Infinite Jump", Key="infjump",  Default=false })
MiscSection:AddToggle({ Name="Anti-AFK",      Key="antiafk",  Default=true  })
MiscSection:AddToggle({ Name="Hitbox Expander",Key="hitbox",  Default=false })
MiscSection:AddSlider({ Name="Hitbox Size",   Key="hitbox_sz",Min=1, Max=30, Step=1, Default=5 })

-- ── Visuals Tab ───────────────────────────────────────────────────────────────

local Visuals = Win:AddTab({ Name = "Visuals", Icon = "👁" })

local EnvSection = Visuals:AddSection("Environment")

EnvSection:AddToggle({ Name="Fullbright",   Key="fullbright", Default=false })
EnvSection:AddSlider({ Name="FOV",          Key="cam_fov",    Min=70, Max=120, Step=1, Default=70, Suffix="°" })
EnvSection:AddDropdown({
    Name  = "Sky Theme",
    Key   = "sky_theme",
    Items = { "Default", "Night", "Sunset", "Neon" },
})

-- ── Settings Tab ─────────────────────────────────────────────────────────────

local Settings = Win:AddTab({ Name = "Settings", Icon = "⚙" })

local CfgSection = Settings:AddSection("Configuration")

CfgSection:AddButton({
    Name     = "Save Config",
    Callback = function() Lib:Notify({ Title="Config Saved", Desc="Your settings have been saved.", Type="success" }) end,
})

CfgSection:AddButton({
    Name     = "Reset Config",
    Callback = function() Lib:Notify({ Title="Config Reset", Desc="All settings reset to default.", Type="warning" }) end,
})

CfgSection:AddSeparator()

CfgSection:AddLabel({ Text = "CoiledTom Hub v1.0 · discord.gg/xzHe9QeqVv", Color = Color3.fromRGB(80,80,100) })

-- ── Test Notifications ────────────────────────────────────────────────────────

task.delay(1.5, function()
    Lib:Notify({ Title="Welcome", Desc="CoiledTom Hub loaded successfully.", Type="success", Duration=4 })
end)
