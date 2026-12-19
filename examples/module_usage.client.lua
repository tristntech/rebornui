--[[
	Minimal RebornUI example using a ModuleScript.

	Setup:
	  1. ReplicatedStorage > ModuleScript named "RebornUI"  (paste src/RebornUI.lua)
	  2. StarterPlayer > StarterPlayerScripts > LocalScript (paste this file)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RebornUI = require(ReplicatedStorage:WaitForChild("RebornUI"))

-- Optional: use your own upload of assets/icons.png instead of the built-in one
-- RebornUI.IconSheet = "rbxassetid://YOUR_IMAGE_ID"

local Window = RebornUI:CreateWindow({
	Title = "reborn",
	TitleAccent = "cheats",
	Subtitle = "My Game",
	ToggleKey = Enum.KeyCode.RightShift,
})

-- A tab without sub-tabs: sections go straight onto the tab
local Main = Window:AddTab({ Name = "Main", Icon = "user" })

local General = Main:AddSection({ Name = "General", Side = "Left" })

local enabled = General:AddToggle({
	Name = "Enabled",
	Flag = "Main_Enabled",
	Default = false,
	Tooltip = "Turns the feature on or off",
	Callback = function(value)
		print("Enabled ->", value)
	end,
})
enabled:AddKeybind({ Default = Enum.KeyCode.E, Mode = "Toggle", Flag = "Main_EnabledKey" })
enabled:AddColorPicker({ Default = Color3.fromRGB(59, 130, 246), Flag = "Main_Color" })

General:AddSlider({
	Name = "Amount",
	Flag = "Main_Amount",
	Min = 0,
	Max = 10,
	Increment = 0.5,
	Default = 5,
	Callback = function(value)
		print("Amount ->", value)
	end,
})

General:AddDropdown({
	Name = "Mode",
	Flag = "Main_Mode",
	Options = { "Easy", "Normal", "Hard" },
	Default = "Normal",
	Callback = function(value)
		print("Mode ->", value)
	end,
})

local Actions = Main:AddSection({ Name = "Actions", Side = "Right" })
Actions:AddButton({
	Name = "Say hello",
	Style = "Primary",
	Callback = function()
		Window:Notify({ Title = "Hello!", Content = "Buttons work.", Type = "Success" })
	end,
})
Actions:AddInput({
	Name = "Nickname",
	Placeholder = "Type and press Enter",
	Flag = "Main_Nickname",
	Finished = true, -- only fire the callback when Enter is pressed
	Callback = function(text)
		print("Nickname ->", text)
	end,
})

-- A tab with sub-tabs
local Visuals = Window:AddTab({ Name = "Visuals", Icon = "eye" })
local Players = Visuals:AddSubTab({ Name = "Players" })
local World = Visuals:AddSubTab({ Name = "World" })

Players:AddSection({ Name = "Preview" }):AddViewport({ Height = 260 })
World:AddSection({ Name = "Lighting" }):AddToggle({ Name = "Fullbright", Flag = "World_Fullbright" })

-- Read values at any time
task.delay(5, function()
	print("Amount is", RebornUI.Flags.Main_Amount)
end)
