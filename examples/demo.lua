--==============================================================================
-- RebornUI demo
-- Expects a local `RebornUI` (the library) to exist above this code.
-- example.lua in the repo root is this file with the library bundled in.
--==============================================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local function getHumanoid()
	local character = LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local CloudTab -- assigned below, used by the folder button

local Window = RebornUI:CreateWindow({
	Title = "reborn",
	TitleAccent = "cheats",
	Subtitle = "Guild Wars",
	LogoText = "RC",
	UserTitle = "Lifetime",
	UserSubtitle = "Premium: Yes",
	ToggleKey = Enum.KeyCode.RightShift,
	Size = Vector2.new(720, 500),
	FolderCallback = function()
		if CloudTab then
			CloudTab:Select()
		end
	end,
})

--==============================================================================
-- Combat
--==============================================================================
local Combat = Window:AddTab({ Name = "Combat" })
local CombatMain = Combat:AddSubTab("Combat")
local AimAssist = Combat:AddSubTab("Aim Assist")
local Autofarm = Combat:AddSubTab("Autofarm")

local Silent = CombatMain:AddSection({ Name = "Silent Aim", Side = "Left" })
local SilentEnabled = Silent:AddToggle({
	Name = "Enabled",
	Flag = "SilentAim_Enabled",
	Tooltip = "Master switch for this section",
	Callback = function(value)
		print("[demo] Silent Aim enabled:", value)
	end,
})
SilentEnabled:AddKeybind({ Flag = "SilentAim_Key", Mode = "Toggle" })
Silent:AddToggle({ Name = "Auto Shoot", Flag = "SilentAim_AutoShoot" })
Silent:AddToggle({ Name = "Use FOV", Flag = "SilentAim_UseFOV", Default = true })
Silent:AddDropdown({
	Name = "Aim Part",
	Flag = "SilentAim_Part",
	Options = { "Head", "Torso", "HumanoidRootPart", "Random" },
	Default = "Head",
	Callback = function(value)
		print("[demo] Aim part:", value)
	end,
})
Silent:AddSlider({ Name = "Hit Chance", Flag = "SilentAim_HitChance", Min = 0, Max = 100, Default = 100, Suffix = "%" })
Silent:AddSlider({ Name = "Max Distance", Flag = "SilentAim_Distance", Min = 0, Max = 2500, Default = 1200 })
Silent:AddToggle({ Name = "Wall Check", Flag = "SilentAim_WallCheck", Default = true })
Silent:AddToggle({ Name = "Alive Check", Flag = "SilentAim_AliveCheck", Default = true })
Silent:AddToggle({ Name = "ForceField Check", Flag = "SilentAim_FFCheck", Default = true })
Silent:AddToggle({ Name = "Target Bots / Tutorial", Flag = "SilentAim_Bots", Default = true })

local Aimbot = CombatMain:AddSection({ Name = "Aimbot", Side = "Right" })
Aimbot:AddToggle({ Name = "Enabled", Flag = "Aimbot_Enabled" }):AddKeybind({ Flag = "Aimbot_Key", Mode = "Hold" })
Aimbot:AddToggle({ Name = "Use FOV", Flag = "Aimbot_UseFOV", Default = true })
Aimbot:AddDropdown({ Name = "Aim Part", Flag = "Aimbot_Part", Options = { "Head", "Torso", "HumanoidRootPart" }, Default = "Head" })
Aimbot:AddSlider({ Name = "Strength", Flag = "Aimbot_Strength", Min = 1, Max = 5, Default = 5 })
Aimbot:AddSlider({ Name = "Speed", Flag = "Aimbot_Speed", Min = 1, Max = 10, Default = 2 })
Aimbot:AddSlider({ Name = "Smoothing", Flag = "Aimbot_Smoothing", Min = 0, Max = 1, Increment = 0.05, Default = 0.35 })
Aimbot:AddSlider({ Name = "Max Distance", Flag = "Aimbot_Distance", Min = 0, Max = 2500, Default = 1200 })
Aimbot:AddToggle({ Name = "Wall Check", Flag = "Aimbot_WallCheck", Default = true })
Aimbot:AddToggle({ Name = "Alive Check", Flag = "Aimbot_AliveCheck", Default = true })

local FOV = AimAssist:AddSection({ Name = "FOV Circle" })
FOV:AddToggle({ Name = "Show FOV", Flag = "FOV_Show", Default = true }):AddColorPicker({ Flag = "FOV_Color", Default = Color3.fromRGB(59, 130, 246) })
FOV:AddSlider({ Name = "Radius", Flag = "FOV_Radius", Min = 10, Max = 600, Default = 150, Suffix = "px" })
FOV:AddSlider({ Name = "Thickness", Flag = "FOV_Thickness", Min = 1, Max = 5, Increment = 0.5, Default = 1.5 })

local Prediction = AimAssist:AddSection({ Name = "Prediction" })
Prediction:AddToggle({ Name = "Velocity Prediction", Flag = "Pred_Enabled" })
Prediction:AddSlider({ Name = "Multiplier", Flag = "Pred_Mult", Min = 0, Max = 2, Increment = 0.01, Default = 0.13 })
Prediction:AddParagraph({ Title = "Note", Content = "Everything in this demo only prints to the output. Hook your own logic into the callbacks or read <b>RebornUI.Flags</b>." })

local Farm = Autofarm:AddSection({ Name = "Autofarm" })
Farm:AddToggle({ Name = "Enabled", Flag = "Farm_Enabled" })
Farm:AddDropdown({ Name = "Targets", Flag = "Farm_Targets", Multi = true, Options = { "Coins", "Chests", "Bosses", "Quests", "Ores" }, Default = { "Coins", "Chests" } })
Farm:AddSlider({ Name = "Delay", Flag = "Farm_Delay", Min = 0, Max = 5, Increment = 0.1, Default = 0.5, Suffix = "s" })

--==============================================================================
-- Character (these actually work in your game)
--==============================================================================
local Character = Window:AddTab({ Name = "Character" })

local Movement = Character:AddSection({ Name = "Movement", Side = "Left" })
Movement:AddSlider({
	Name = "WalkSpeed",
	Flag = "Char_WalkSpeed",
	Min = 0,
	Max = 120,
	Default = 16,
	Callback = function(value)
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.WalkSpeed = value
		end
	end,
})
Movement:AddSlider({
	Name = "JumpPower",
	Flag = "Char_JumpPower",
	Min = 0,
	Max = 200,
	Default = 50,
	Callback = function(value)
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.UseJumpPower = true
			humanoid.JumpPower = value
		end
	end,
})
Movement:AddButton({
	Name = "Reset Movement",
	Callback = function()
		RebornUI:SetFlag("Char_WalkSpeed", 16)
		RebornUI:SetFlag("Char_JumpPower", 50)
		Window:Notify({ Title = "Movement", Content = "WalkSpeed and JumpPower reset.", Type = "Success" })
	end,
})

local CameraSection = Character:AddSection({ Name = "Camera", Side = "Right" })
CameraSection:AddSlider({
	Name = "Field of View",
	Flag = "Cam_FOV",
	Min = 50,
	Max = 120,
	Default = 70,
	Callback = function(value)
		workspace.CurrentCamera.FieldOfView = value
	end,
})
CameraSection:AddKeybind({
	Name = "Zoom (hold)",
	Flag = "Cam_ZoomKey",
	Default = Enum.KeyCode.Z,
	Mode = "Hold",
	Callback = function(held)
		workspace.CurrentCamera.FieldOfView = held and 30 or RebornUI.Flags.Cam_FOV
	end,
})

-- keep movement values after respawning
LocalPlayer.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.WalkSpeed = RebornUI.Flags.Char_WalkSpeed or 16
	humanoid.UseJumpPower = true
	humanoid.JumpPower = RebornUI.Flags.Char_JumpPower or 50
end)

--==============================================================================
-- Visuals
--==============================================================================
local Visuals = Window:AddTab({ Name = "Visuals" })
local VisualsMain = Visuals:AddSubTab("Visuals")
local ESP = Visuals:AddSubTab("ESP")
local WorldESP = Visuals:AddSubTab("World ESP")
local HitEffects = Visuals:AddSubTab("Hit Effects")

-- Visuals > Visuals : lighting controls that really work
local World = VisualsMain:AddSection({ Name = "World" })
local original = {
	Ambient = Lighting.Ambient,
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	GlobalShadows = Lighting.GlobalShadows,
}
World:AddToggle({
	Name = "Fullbright",
	Flag = "World_Fullbright",
	Callback = function(on)
		Lighting.Ambient = on and Color3.new(1, 1, 1) or original.Ambient
		Lighting.Brightness = on and 2 or original.Brightness
		Lighting.GlobalShadows = not on and original.GlobalShadows
	end,
})
World:AddSlider({
	Name = "Time of Day",
	Flag = "World_Time",
	Min = 0,
	Max = 24,
	Increment = 0.25,
	Default = math.floor(original.ClockTime * 4 + 0.5) / 4,
	Suffix = "h",
	Callback = function(value)
		Lighting.ClockTime = value
	end,
})
World:AddColorPicker({
	Name = "Ambient",
	Flag = "World_Ambient",
	Default = original.Ambient,
	Callback = function(color)
		Lighting.Ambient = color
	end,
})

local Crosshair = VisualsMain:AddSection({ Name = "Crosshair" })
Crosshair:AddToggle({ Name = "Enabled", Flag = "Cross_Enabled" }):AddColorPicker({ Flag = "Cross_Color", Default = Color3.new(1, 1, 1) })
Crosshair:AddDropdown({ Name = "Style", Flag = "Cross_Style", Options = { "Cross", "Dot", "Circle", "T-Shape" }, Default = "Cross" })
Crosshair:AddSlider({ Name = "Size", Flag = "Cross_Size", Min = 2, Max = 30, Default = 10 })

-- Visuals > ESP : layout from the reference screenshot
local EspSettings = ESP:AddSection({ Name = "Settings", Side = "Left" })
EspSettings:AddToggle({ Name = "Enabled", Flag = "ESP_Enabled" })
EspSettings:AddToggle({ Name = "Bounding Box", Flag = "ESP_Box", Default = true }):AddColorPicker({ Flag = "ESP_BoxColor", Default = Color3.new(1, 1, 1) })
EspSettings:AddToggle({ Name = "Box Fill", Flag = "ESP_BoxFill" }):AddColorPicker({ Flag = "ESP_BoxFillColor", Default = Color3.new(1, 1, 1) })
EspSettings:AddToggle({ Name = "Dynamic", Flag = "ESP_Dynamic" })
EspSettings:AddToggle({ Name = "Box Glow", Flag = "ESP_Glow" }):AddColorPicker({ Flag = "ESP_GlowColor", Default = Color3.new(1, 1, 1) })
local HealthBar = EspSettings:AddToggle({ Name = "Health Bar", Flag = "ESP_HealthBar", Default = true })
HealthBar:AddColorPicker({ Flag = "ESP_HealthHigh", Default = Color3.fromRGB(34, 197, 94) })
HealthBar:AddColorPicker({ Flag = "ESP_HealthMid", Default = Color3.fromRGB(234, 179, 8) })
HealthBar:AddColorPicker({ Flag = "ESP_HealthLow", Default = Color3.fromRGB(239, 68, 68) })
EspSettings:AddToggle({ Name = "Health Text", Flag = "ESP_HealthText" })
EspSettings:AddToggle({ Name = "Name", Flag = "ESP_Name", Default = true }):AddColorPicker({ Flag = "ESP_NameColor", Default = Color3.new(1, 1, 1) })
EspSettings:AddToggle({ Name = "Distance", Flag = "ESP_Distance", Default = true }):AddColorPicker({ Flag = "ESP_DistanceColor", Default = Color3.new(1, 1, 1) })
EspSettings:AddToggle({ Name = "Weapon", Flag = "ESP_Weapon" }):AddColorPicker({ Flag = "ESP_WeaponColor", Default = Color3.new(1, 1, 1) })
EspSettings:AddToggle({ Name = "Team", Flag = "ESP_Team", Default = true }):AddColorPicker({ Flag = "ESP_TeamColor", Default = Color3.new(1, 1, 1) })

local Preview = ESP:AddSection({ Name = "Preview", Side = "Right" })
Preview:AddViewport({ Height = 300, Spin = true })
Preview:AddLabel("Drag the model to rotate it.")

local WorldItems = WorldESP:AddSection({ Name = "Items" })
WorldItems:AddToggle({ Name = "Show Items", Flag = "WESP_Items" }):AddColorPicker({ Flag = "WESP_ItemColor", Default = Color3.fromRGB(250, 204, 21) })
WorldItems:AddSlider({ Name = "Max Distance", Flag = "WESP_Distance", Min = 50, Max = 3000, Default = 800 })

local Hits = HitEffects:AddSection({ Name = "Hit Effects" })
Hits:AddDropdown({ Name = "Effects", Flag = "Hit_Effects", Multi = true, Options = { "Hitmarker", "Sound", "Particles", "Damage Numbers" }, Default = { "Hitmarker" } })
Hits:AddColorPicker({ Name = "Hitmarker Color", Flag = "Hit_Color", Default = Color3.fromRGB(239, 68, 68) })

--==============================================================================
-- Chat
--==============================================================================
local Chat = Window:AddTab({ Name = "Chat" })
local ChatSection = Chat:AddSection({ Name = "Message Preview", Side = "Left" })
local messageInput = ChatSection:AddInput({ Name = "Message", Placeholder = "Type something...", Flag = "Chat_Message" })
ChatSection:AddButton({
	Name = "Show as Notification",
	Style = "Primary",
	Callback = function()
		local text = messageInput:Get()
		Window:Notify({ Title = LocalPlayer.DisplayName, Content = text ~= "" and text or "(empty message)" })
	end,
})
local ChatInfo = Chat:AddSection({ Name = "Info", Side = "Right" })
ChatInfo:AddParagraph({ Title = "Inputs", Content = "Inputs fire their callback when focus is lost. Pass <b>Finished = false</b> to fire on every keystroke." })
ChatInfo:AddDivider("Notification types")
for _, kind in ipairs({ "Info", "Success", "Warning", "Error" }) do
	ChatInfo:AddButton({
		Name = kind,
		Callback = function()
			Window:Notify({ Title = kind, Content = "This is a " .. string.lower(kind) .. " notification.", Type = kind, Duration = 4 })
		end,
	})
end

--==============================================================================
-- Cloud (configs)
--==============================================================================
CloudTab = Window:AddTab({ Name = "Cloud" })
local Configs = CloudTab:AddSection({ Name = "Configs", Side = "Left" })
local configBox = Configs:AddInput({ Name = "Config JSON", Placeholder = "Export or paste a config here" })
local savedConfig
Configs:AddButton({
	Name = "Export Config",
	Style = "Primary",
	Callback = function()
		savedConfig = RebornUI:ExportConfig()
		configBox:Set(savedConfig, true)
		print("[demo] Config JSON:\n" .. savedConfig)
		Window:Notify({ Title = "Configs", Content = "Config exported (also printed to the output).", Type = "Success" })
	end,
})
Configs:AddButton({
	Name = "Load Config",
	Callback = function()
		local json = configBox:Get()
		if json == "" then
			json = savedConfig
		end
		if not json then
			Window:Notify({ Title = "Configs", Content = "Nothing to load yet.", Type = "Warning" })
			return
		end
		local ok, err = RebornUI:LoadConfig(json)
		Window:Notify({
			Title = "Configs",
			Content = ok and "Config loaded." or tostring(err),
			Type = ok and "Success" or "Error",
		})
	end,
})
local CloudInfo = CloudTab:AddSection({ Name = "About", Side = "Right" })
CloudInfo:AddParagraph({
	Title = "How configs work",
	Content = "Every element with a <b>Flag</b> is saved. Configs are JSON strings, so you can store them with a RemoteEvent + DataStore on your server.",
})

--==============================================================================
-- Settings
--==============================================================================
local Settings = Window:AddTab({ Name = "Settings" })
local Menu = Settings:AddSection({ Name = "Menu", Side = "Left" })
Menu:AddKeybind({
	Name = "Menu Key",
	Flag = "Menu_Key",
	Default = Enum.KeyCode.RightShift,
	ChangedCallback = function(key)
		Window:SetToggleKey(key)
	end,
})
Menu:AddSlider({
	Name = "UI Scale",
	Min = 0.6,
	Max = 1.3,
	Increment = 0.05,
	Default = 1,
	Callback = function(value)
		Window:SetScale(value)
	end,
})
Menu:AddButton({
	Name = "Unload UI",
	Callback = function()
		Window:Destroy()
	end,
})

local ThemeSection = Settings:AddSection({ Name = "Theme", Side = "Right" })
local accents = {
	Blue = Color3.fromRGB(59, 130, 246),
	Purple = Color3.fromRGB(139, 92, 246),
	Rose = Color3.fromRGB(244, 63, 94),
	Emerald = Color3.fromRGB(16, 185, 129),
	Amber = Color3.fromRGB(245, 158, 11),
}
local accentPicker
ThemeSection:AddDropdown({
	Name = "Accent Preset",
	Options = { "Blue", "Purple", "Rose", "Emerald", "Amber" },
	Default = "Blue",
	Callback = function(name)
		accentPicker:Set(accents[name])
	end,
})
accentPicker = ThemeSection:AddColorPicker({
	Name = "Accent Color",
	Default = RebornUI.Theme.Accent,
	Callback = function(color)
		RebornUI:SetAccent(color)
	end,
})

Window:Notify({
	Title = "reborncheats loaded",
	Content = "Press <b>RightShift</b> to toggle the menu.",
	Type = "Success",
	Duration = 6,
})
