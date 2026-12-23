--==============================================================================
-- RebornUI demo (v2.5)
-- Expects a local `RebornUI` (the library) to exist above this code.
-- example.lua in the repo root is this file with the library bundled in.
--
-- Tab icons use Lucide names ("crosshair", "eye", ...). The icon sheet is
-- built into the library; see README -> Icons to use your own upload.
--==============================================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local Options = RebornUI.Options
local Toggles = RebornUI.Toggles

-- Christmas look: snow, string lights and snow on the window.
-- Set this to false for the normal blue theme.
local CHRISTMAS = true
if CHRISTMAS then
	RebornUI:ApplyTheme("Christmas")
end

local function getHumanoid()
	local character = LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local Window = RebornUI:CreateWindow({
	Title = "reborn",
	TitleAccent = "cheats",
	Footer = "Guild Wars",
	LogoText = "RC",
	UserTitle = "Lifetime",
	UserSubtitle = "Premium: Yes",
	ToggleKey = Enum.KeyCode.RightShift,
	NotifySide = "Right",
	Size = Vector2.new(860, 590),
	Layout = "Columns", -- try "List": one column of full-width rows
	LoadingScreen = { Duration = 1.4 }, -- short animated splash before the menu opens
})

-- The Home page: favourites, what is on, keybinds and saved configs.
-- Right-click any setting -> "Add to favourites" to put it there.
Window:AddHomeTab({
	Favorites = { "SilentAim_Enabled", "SilentAim_HitChance", "Char_WalkSpeed", "Farm_Method" },
})

--==============================================================================
-- Combat  (sub-tabs + two columns, like the reference menu)
--==============================================================================
-- Section = "..." starts a small heading in the sidebar
local Combat = Window:AddTab({ Name = "Combat", Icon = "crosshair", Section = "Main" })
local CombatMain = Combat:AddSubTab("Combat", "swords")
local AimAssist = Combat:AddSubTab("Aim Assist", "target")
local Autofarm = Combat:AddSubTab("Autofarm", "bot")

local Silent = CombatMain:AddLeftGroupbox("Silent Aim", "crosshair")
Silent:AddToggle("SilentAim_Enabled", {
	Text = "Enabled",
	Tooltip = "Main switch for this section",
	Default = true,
	Master = true, -- everything below folds away while this is off
	Callback = function(value)
		print("[demo] Silent Aim enabled:", value)
	end,
}):AddKeybind("SilentAim_Key", { Mode = "Toggle", Text = "Silent Aim" })
Silent:AddToggle("SilentAim_AutoShoot", { Text = "Auto Shoot", Description = "Fires on its own when a target is in range" })
Silent:AddToggle("SilentAim_UseFOV", { Text = "Use FOV", Default = true })
Silent:AddDropdown("SilentAim_Part", {
	Text = "Aim Part",
	Description = "Where shots are aimed",
	Values = { "Head", "Torso", "HumanoidRootPart", "Random" },
	Default = "Head",
	Callback = function(value)
		print("[demo] Aim part:", value)
	end,
})
Silent:AddSlider("SilentAim_HitChance", {
	Text = "Hit Chance",
	Description = "How often a shot is redirected",
	Min = 0,
	Max = 100,
	Default = 100,
	Suffix = "%",
})
Silent:AddSlider("SilentAim_Distance", { Text = "Max Distance", Min = 0, Max = 2500, Default = 1200, Suffix = " studs" })
Silent:AddToggle("SilentAim_WallCheck", { Text = "Wall Check", Default = true })
Silent:AddToggle("SilentAim_AliveCheck", { Text = "Alive Check", Default = true })
Silent:AddToggle("SilentAim_FFCheck", { Text = "ForceField Check", Default = true })

local Aimbot = CombatMain:AddRightGroupbox("Aimbot", "target")
Aimbot:AddToggle("Aimbot_Enabled", { Text = "Enabled", Master = true })
	:AddKeyPicker("Aimbot_Key", { Default = "MB2", Mode = "Hold", SyncToggleState = true, Text = "Aimbot" })
Aimbot:AddToggle("Aimbot_UseFOV", { Text = "Use FOV", Default = true })
Aimbot:AddDropdown("Aimbot_Part", { Text = "Aim Part", Values = { "Head", "Torso", "HumanoidRootPart" }, Default = 1 })
Aimbot:AddSlider("Aimbot_Strength", { Text = "Strength", Min = 1, Max = 5, Default = 5 })
Aimbot:AddSlider("Aimbot_Smoothing", { Text = "Smoothing", Min = 0, Max = 1, Rounding = 2, Default = 0.35 })
Aimbot:AddSlider("Aimbot_Distance", { Text = "Max Distance", Min = 0, Max = 2500, Default = 1200 })
Aimbot:AddToggle("Aimbot_WallCheck", { Text = "Wall Check", Default = true })
Aimbot:AddToggle("Aimbot_Rage", { Text = "Rage Mode", Risky = true, Tooltip = "Risky options are drawn in red" })

local FOV = AimAssist:AddLeftGroupbox("FOV Circle", "circle")
FOV:AddToggle("FOV_Show", { Text = "Show Circle", Default = true, Master = true }):AddColorPicker("FOV_Color", { Default = Color3.fromRGB(59, 130, 246), Title = "Circle colour" })
FOV:AddSlider("FOV_Radius", { Text = "Radius", Min = 10, Max = 600, Default = 120, Suffix = "px" })
FOV:AddSlider("FOV_Thickness", { Text = "Thickness", Min = 1, Max = 5, Rounding = 1, Default = 1.5, Compact = true })

local Prediction = AimAssist:AddRightGroupbox("Prediction", "activity")
Prediction:AddToggle("Pred_Enabled", { Text = "Velocity Prediction" })
	:AddGroup() -- the same for a single toggle
	:AddSlider("Pred_Amount", { Text = "Amount", Min = 0, Max = 1, Rounding = 3, Default = 0.135 })
Prediction:AddParagraph({
	Title = "Note",
	Content = "Everything in this demo only prints to the output. Hook your own logic into the callbacks, or read <b>Toggles.X.Value</b> / <b>Options.X.Value</b>.",
})

local Farm = Autofarm:AddLeftGroupbox("Autofarm", "bot")
-- settings nested under a toggle: they open with it, or with the arrow
local FarmOptions = Farm:AddToggle("Farm_Enabled", {
	Text = "Auto Farm",
	Default = true,
	Help = "Runs the demo stages on the right",
}):AddGroup()
FarmOptions:AddDropdown("Farm_Method", {
	Text = "Method",
	Help = "How the farm moves between targets",
	Values = { "Walk", "Tween", "Teleport" },
	Default = "Tween",
})
FarmOptions:AddToggle("Farm_Perfect", { Text = "Always Perfect", Default = true })
FarmOptions:AddSlider("Farm_Power", { Text = "Power", Min = 0, Max = 100, Default = 100, Suffix = "%" })
FarmOptions:AddSlider("Farm_Delay", { Text = "Stage delay", Min = 0.2, Max = 3, Rounding = 1, Default = 1, Suffix = "s" })
local SellOptions = Farm:AddToggle("Farm_Sell", { Text = "Auto Sell" }):AddGroup()
SellOptions:AddSlider("Farm_SellAt", { Text = "Sell at", Min = 1, Max = 100, Default = 50, Suffix = " items" })
SellOptions:AddToggle("Farm_KeepRare", { Text = "Keep Rare Items", Default = true })
Farm:AddDropdown("Farm_Targets", {
	Text = "Targets",
	Values = { "Bandits", "Wolves", "Guards", "Bosses" },
	Multi = true,
	Default = { "Bandits", "Wolves" },
	Callback = function(selected)
		local list = {}
		for name in pairs(selected) do
			table.insert(list, name)
		end
		print("[demo] Farm targets:", table.concat(list, ", "))
	end,
})
Farm:AddDropdown("Farm_Player", { Text = "Follow Player", SpecialType = "Player", ExcludeLocalPlayer = true, AllowNull = true, Searchable = true })

local FarmProgress = Autofarm:AddRightGroupbox("Progress", "activity")
local FarmStage = FarmProgress:AddStages("Farm_Stage", {
	Text = "Stage",
	Stages = { "Ready", "Travel", "Fight", "Loot", "Sell" },
})
local FarmStats = FarmProgress:AddStats({
	Columns = 3,
	Stats = {
		{ Name = "Cash", Value = 0, Accent = true },
		{ Name = "Runs", Value = 0 },
		{ Name = "Streak", Value = 0 },
		{ Name = "Target", Value = "-" },
		{ Name = "Method", Value = "Tween" },
		{ Name = "Progress", Value = "0%", Accent = true },
	},
})
FarmProgress:AddButton({
	Text = "Reset",
	Func = function()
		FarmStage:Reset()
		FarmStats:SetValue({ Cash = 0, Runs = 0, Streak = 0, Progress = "0%" })
	end,
})
-- made-up numbers that show the stages and stats moving
task.spawn(function()
	local names = { "Bandit", "Wolf", "Guard" }
	while not RebornUI.Unloaded do
		task.wait(Options.Farm_Delay.Value)
		if Toggles.Farm_Enabled.Value and not RebornUI.Unloaded then
			if FarmStage.Value > #FarmStage.Stages then
				FarmStage:Reset()
			else
				FarmStage:Next()
			end
			local done = FarmStage.Value > #FarmStage.Stages
			FarmStats:SetValue({
				Method = Options.Farm_Method.Value,
				Progress = string.format("%d%%", (FarmStage.Value - 1) / #FarmStage.Stages * 100),
			})
			if FarmStage.Value == 1 then
				FarmStats:Set("Target", names[math.random(#names)])
			elseif done then
				local value = FarmStats.Value
				FarmStats:SetValue({ Cash = value.Cash + math.random(50, 200), Runs = value.Runs + 1, Streak = value.Streak + 1 })
			end
		end
	end
end)

--==============================================================================
-- Character  (these actually work)
--==============================================================================
local Character = Window:AddTab({ Name = "Character", Icon = "person-standing", Section = "Main" })

local Movement = Character:AddLeftGroupbox("Movement", "footprints")
local Speed = Movement:AddToggle("Char_SpeedEnabled", {
	Text = "Custom WalkSpeed",
	Callback = function()
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.WalkSpeed = Toggles.Char_SpeedEnabled.Value and Options.Char_WalkSpeed.Value or 16
		end
	end,
}):AddGroup()
Speed:AddSlider("Char_WalkSpeed", {
	Text = "WalkSpeed",
	Min = 16,
	Max = 120,
	Default = 32,
	Callback = function(value)
		local humanoid = getHumanoid()
		if humanoid and Toggles.Char_SpeedEnabled.Value then
			humanoid.WalkSpeed = value
		end
	end,
})
local Jump = Movement:AddToggle("Char_JumpEnabled", {
	Text = "Custom JumpPower",
	Callback = function(value)
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.UseJumpPower = true
			humanoid.JumpPower = value and Options.Char_JumpPower.Value or 50
		end
	end,
}):AddGroup()
Jump:AddSlider("Char_JumpPower", {
	Text = "JumpPower",
	Min = 50,
	Max = 250,
	Default = 90,
	Callback = function(value)
		local humanoid = getHumanoid()
		if humanoid and Toggles.Char_JumpEnabled.Value then
			humanoid.JumpPower = value
		end
	end,
})

local CameraBox = Character:AddRightGroupbox("Camera", "camera")
CameraBox:AddSlider("Cam_FOV", {
	Text = "Field of View",
	Min = 40,
	Max = 120,
	Default = 70,
	Suffix = "°",
	Callback = function(value)
		workspace.CurrentCamera.FieldOfView = value
	end,
})
CameraBox:AddKeybind("Cam_ZoomKey", {
	Text = "Hold to Zoom",
	Default = "C",
	Mode = "Hold",
	Callback = function(held)
		workspace.CurrentCamera.FieldOfView = held and 30 or Options.Cam_FOV.Value
	end,
})

LocalPlayer.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")
	if Toggles.Char_SpeedEnabled.Value then
		humanoid.WalkSpeed = Options.Char_WalkSpeed.Value
	end
	if Toggles.Char_JumpEnabled.Value then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = Options.Char_JumpPower.Value
	end
end)

--==============================================================================
-- Visuals
--==============================================================================
local Visuals = Window:AddTab({ Name = "Visuals", Icon = "eye", Section = "Main" })
local VisualsMain = Visuals:AddSubTab("World", "sun")
local ESP = Visuals:AddSubTab("ESP", "scan")
local HitEffects = Visuals:AddSubTab("Hit Effects", "sparkles")

local original = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	Ambient = Lighting.Ambient,
	GlobalShadows = Lighting.GlobalShadows,
}

local World = VisualsMain:AddLeftGroupbox("World", "sun")
World:AddToggle("World_Fullbright", {
	Text = "Fullbright",
	Callback = function(value)
		Lighting.Brightness = value and 3 or original.Brightness
		Lighting.GlobalShadows = not value and original.GlobalShadows
	end,
})
World:AddSlider("World_Time", {
	Text = "Time of Day",
	Min = 0,
	Max = 24,
	Rounding = 1,
	Default = math.floor(original.ClockTime * 10) / 10,
	FormatDisplayValue = function(_, value)
		local hours = math.floor(value)
		local minutes = math.floor((value - hours) * 60)
		return string.format("%02d:%02d", hours, minutes)
	end,
	Callback = function(value)
		Lighting.ClockTime = value
	end,
})
World:AddLabel("Ambient"):AddColorPicker("World_Ambient", {
	Default = original.Ambient,
	Title = "Ambient",
	Callback = function(color)
		Lighting.Ambient = color
	end,
})
World:AddButton({
	Text = "Reset Lighting",
	DoubleClick = true,
	Tooltip = "Click twice to confirm",
	Func = function()
		Toggles.World_Fullbright:SetValue(false)
		Options.World_Time:SetValue(original.ClockTime)
		Options.World_Ambient:SetValueRGB(original.Ambient)
	end,
})

local Crosshair = VisualsMain:AddRightGroupbox("Crosshair", "crosshair")
Crosshair:AddToggle("Cross_Enabled", { Text = "Custom Crosshair" }):AddColorPicker("Cross_Color", { Default = Color3.new(1, 1, 1) })
Crosshair:AddSlider("Cross_Size", { Text = "Size", Min = 2, Max = 30, Default = 10 })
Crosshair:AddDropdown("Cross_Style", { Text = "Style", Values = { "Cross", "Dot", "Circle", "T-Shape" }, Default = 1 })

local EspSettings = ESP:AddLeftGroupbox("Player ESP", "scan")
EspSettings:AddToggle("ESP_Enabled", { Text = "Enabled", Master = true }):AddKeybind("ESP_Key", { Default = "Z" })
EspSettings:AddToggle("ESP_Box", { Text = "Box" }):AddColorPicker("ESP_BoxColor", { Default = Color3.fromRGB(59, 130, 246) })
EspSettings:AddToggle("ESP_Name", { Text = "Name", Default = true }):AddColorPicker("ESP_NameColor", { Default = Color3.new(1, 1, 1) })
EspSettings:AddToggle("ESP_Health", { Text = "Health Bar", Default = true })
EspSettings:AddToggle("ESP_Chams", { Text = "Chams" })
	:AddColorPicker("ESP_ChamsFill", { Default = Color3.fromRGB(239, 68, 68), Transparency = 0.5, Title = "Fill" })
	:AddColorPicker("ESP_ChamsOutline", { Default = Color3.new(1, 1, 1), Title = "Outline" })
EspSettings:AddDropdown("ESP_Teams", { Text = "Show", Values = { "Enemies", "Teammates", "NPCs" }, Multi = true, Default = { "Enemies" } })
EspSettings:AddSlider("ESP_Distance", { Text = "Max Distance", Min = 50, Max = 5000, Default = 1500, Suffix = " studs" })

local Preview = ESP:AddRightGroupbox("Preview", "user")
Preview:AddViewport({ Height = 300, Spin = true })

local Hits = HitEffects:AddLeftGroupbox("Hit Effects", "sparkles")
Hits:AddToggle("Hit_Marker", { Text = "Hit Marker" })
Hits:AddDropdown("Hit_Sound", { Text = "Hit Sound", Values = { "None", "Bell", "Pop", "Click" }, Default = "None" })

--==============================================================================
-- Chat
--==============================================================================
local Chat = Window:AddTab({ Name = "Chat", Icon = "message-circle", Section = "Misc" })
local ChatBox = Chat:AddLeftGroupbox("Message Preview", "message-square")
ChatBox:AddInput("Chat_Message", { Text = "Message", Placeholder = "Type something...", Default = "" })
ChatBox:AddButton({
	Text = "Preview as notification",
	Func = function()
		RebornUI:Notify({ Title = "Message", Description = Options.Chat_Message.Value ~= "" and Options.Chat_Message.Value or "(empty)", Time = 3 })
	end,
}):AddButton({
	Text = "Clear",
	Func = function()
		Options.Chat_Message:SetValue("")
	end,
})

local Notifications = Chat:AddRightGroupbox("Notifications", "bell")
for _, kind in ipairs({ "Info", "Success", "Warning", "Error" }) do
	Notifications:AddButton(kind, function()
		RebornUI:Notify({ Title = kind, Content = "This is a " .. string.lower(kind) .. " notification.", Type = kind, Duration = 4 })
	end)
end
Notifications:AddButton({
	Text = "With buttons",
	Func = function()
		RebornUI:Notify({
			Title = "Friend request",
			Content = "Builderman wants to join your party.",
			Duration = 8,
			Buttons = {
				{ Text = "Accept", Callback = function()
					RebornUI:Notify({ Title = "Accepted", Type = "Success", Duration = 2 })
				end },
				{ Text = "Ignore" },
			},
		})
	end,
}):AddButton({
	Text = "Spam 8",
	Tooltip = "Only 4 show at once; the rest fold into \"+N more\"",
	Func = function()
		for index = 1, 8 do
			RebornUI:Notify({ Title = "Notification " .. index, Content = "Stacking test", Duration = 6 })
		end
	end,
})

--==============================================================================
-- Obsidian-style  (shows that Obsidian-style scripts work too)
--==============================================================================
local Library = RebornUI -- the same object; Obsidian scripts call it `Library`
local Extra = Window:AddTab({ Name = "Extras", Icon = "boxes", Section = "Misc" })

Extra:UpdateWarningBox({
	Visible = true,
	Title = "Heads up",
	Text = "This tab is written exactly like an Obsidian script: AddLeftGroupbox, AddLeftTabbox, Toggles/Options and :OnChanged.",
	IsNormal = true,
})

local LeftGroupBox = Extra:AddLeftGroupbox("Groupbox", "boxes")
LeftGroupBox:AddToggle("MyToggle", {
	Text = "This is a toggle",
	Tooltip = "This is a tooltip",
	DisabledTooltip = "I am disabled!",
	Default = true,
	Callback = function(value)
		print("[demo] MyToggle changed to:", value)
	end,
}):AddColorPicker("ColorPicker1", {
	Default = Color3.new(1, 0, 0),
	Title = "Some color1",
	Transparency = 0,
}):AddKeyPicker("KeyPicker", {
	Default = "X",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "Auto lockpick safes",
})

Toggles.MyToggle:OnChanged(function()
	print("[demo] MyToggle is now", Toggles.MyToggle.Value)
end)

LeftGroupBox:AddCheckbox("MyCheckbox", { Text = "This is a checkbox", Default = true })
LeftGroupBox:AddToggle("DisabledToggle", { Text = "Disabled toggle", Disabled = true, DisabledTooltip = "I am disabled!" })

local MyButton = LeftGroupBox:AddButton({
	Text = "Button",
	Func = function()
		print("[demo] You clicked a button!")
	end,
	DoubleClick = false,
})
MyButton:AddButton({
	Text = "Sub button",
	Func = function()
		print("[demo] You clicked a sub button!")
	end,
	DoubleClick = true,
	Tooltip = "Double-click me",
})

LeftGroupBox:AddLabel("This is a label")
LeftGroupBox:AddLabel("This is a label\n\nwhich wraps its text!", true)
LeftGroupBox:AddDivider()
LeftGroupBox:AddSlider("MySlider", {
	Text = "This is my slider!",
	Default = 0,
	Min = 0,
	Max = 5,
	Rounding = 1,
	Compact = false,
	Callback = function(value)
		print("[demo] MySlider was changed! New value:", value)
	end,
})
LeftGroupBox:AddInput("MyTextbox", {
	Default = "My textbox!",
	Numeric = false,
	Finished = false,
	ClearTextOnFocus = true,
	Text = "This is a textbox",
	Tooltip = "This is a tooltip",
	Placeholder = "Placeholder text",
})
Options.MyTextbox:OnChanged(function()
	print("[demo] Text updated. New text:", Options.MyTextbox.Value)
end)

local RightGroupbox = Extra:AddRightGroupbox("Groupbox #2", "layers")
RightGroupbox:AddDropdown("MyDropdown", {
	Values = { "This", "is", "a", "dropdown" },
	Default = 1,
	Multi = false,
	Text = "A dropdown",
	Tooltip = "This is a tooltip",
	Searchable = true,
	Callback = function(value)
		print("[demo] Dropdown got changed. New value:", value)
	end,
	DisabledValues = { "a" },
})
RightGroupbox:AddDropdown("MyMultiDropdown", {
	Values = { "This", "is", "a", "dropdown" },
	Default = 1,
	Multi = true,
	Text = "A multi dropdown",
})
RightGroupbox:AddLabel("Color"):AddColorPicker("ColorPicker", {
	Default = Color3.new(0, 1, 0),
	Title = "Some color",
	Transparency = 0,
	Callback = function(value)
		print("[demo] Color changed!", value)
	end,
})
RightGroupbox:AddLabel("Keybind"):AddKeyPicker("KeyPicker2", {
	Default = "MB2",
	Mode = "Hold",
	Text = "Hold keybind",
	Callback = function(value)
		print("[demo] Keybind held:", value)
	end,
})
Options.KeyPicker2:OnClick(function()
	print("[demo] Keybind clicked!", Options.KeyPicker2:GetState())
end)

local TabBox = Extra:AddRightTabbox()
local Tab1 = TabBox:AddTab("Tab 1")
Tab1:AddToggle("Tab1Toggle", { Text = "Tab1 Toggle" })
Tab1:AddSlider("Tab1Slider", { Text = "Tab1 Slider", Min = 0, Max = 10, Default = 3 })
local Tab2 = TabBox:AddTab("Tab 2")
Tab2:AddToggle("Tab2Toggle", { Text = "Tab2 Toggle" })
Tab2:AddLabel("Each tab of a tabbox has its own content.")

--==============================================================================
-- Widgets (progress bars, range sliders, segmented pickers, images, dialogs)
--==============================================================================
local Widgets = Window:AddTab({ Name = "Widgets", Icon = "layout-grid", Section = "Misc" })

local Inputs = Widgets:AddLeftGroupbox("New inputs", "sliders-horizontal")
Inputs:AddSegmented("Widgets_Mode", {
	Text = "Aim mode",
	Inline = true, -- buttons on the right of the label
	Values = { "Legit", "Semi", "Rage" },
	Default = "Legit",
	Callback = function(value)
		print("[demo] mode:", value)
	end,
})
Inputs:AddRangeSlider("Widgets_Distance", {
	Text = "Target distance",
	Min = 0,
	Max = 1000,
	Default = { 50, 400 },
	Suffix = " studs",
	MinGap = 25,
	Callback = function(value)
		print("[demo] distance:", value.Min, value.Max)
	end,
})
Inputs:AddRangeSlider("Widgets_FOVRange", {
	Text = "FOV range",
	Min = 30,
	Max = 120,
	Default = { 60, 90 },
	Suffix = "°",
})
Inputs:AddSlider("Widgets_Steps", {
	Text = "Smoothness",
	Min = 0,
	Max = 10,
	Default = 4,
	Ticks = true, -- a dot for every step; drag to see the value bubble
})
Inputs:AddLabel("Tip: right-click any toggle, slider or dropdown for Reset / Copy / Paste.", true)

local Progress = Widgets:AddLeftGroupbox("Progress bars", "gauge")
local farmBar = Progress:AddProgressBar("Widgets_Farm", { Text = "Autofarm", Default = 35 })
local xpBar = Progress:AddProgressBar("Widgets_XP", { Text = "Level 12", Default = 1240, Max = 2000, Suffix = " xp", Color = "Success" })
Progress:AddProgressBar({ Default = 70, Color = "Warning" })
Progress:AddButton({
	Text = "Fill up",
	Func = function()
		task.spawn(function()
			farmBar:SetValue(0)
			for value = 0, 100, 5 do
				farmBar:SetValue(value)
				task.wait(0.05)
			end
			RebornUI:Notify({ Title = "Done", Content = "Progress reached 100%.", Type = "Success", Duration = 2 })
		end)
	end,
}):AddButton({
	Text = "+150 xp",
	Func = function()
		xpBar:Increment(150)
	end,
})

-- click the header of a Collapsible groupbox to fold it
local Folding = Widgets:AddRightGroupbox({ Name = "Collapsible", Icon = "layers", Collapsible = true })
Folding:AddLabel("Click this groupbox's header to fold it away.", true)
Folding:AddToggle("Widgets_Folded", { Text = "Something inside", Default = true })

local Media = Widgets:AddRightGroupbox("Images", "image")
Media:AddImage({
	Image = "rbxthumb://type=AvatarHeadShot&id=" .. math.max(LocalPlayer.UserId, 1) .. "&w=420&h=420",
	Height = 150,
	ScaleType = "Fit",
	Caption = "Any image id, rbxthumb:// link or Lucide icon name works.",
})
Media:AddImage({ Image = "trophy", Height = 90 })

local Dialogs = Widgets:AddRightGroupbox("Dialogs", "message-square")
Dialogs:AddButton({
	Text = "Confirm dialog",
	Func = function()
		RebornUI:Confirm({
			Title = "Teleport to spawn?",
			Content = "You'll lose your current position.",
			ConfirmText = "Teleport",
			Callback = function(confirmed)
				RebornUI:Notify({ Title = confirmed and "Confirmed" or "Cancelled", Duration = 2 })
			end,
		})
	end,
}):AddButton({
	Text = "Custom dialog",
	Func = function()
		RebornUI:Dialog({
			Title = "Pick a team",
			Content = "Dialogs can have any number of buttons.",
			Buttons = {
				{ Text = "Red", Value = "Red" },
				{ Text = "Blue", Value = "Blue", Style = "Primary" },
			},
			Callback = function(choice)
				RebornUI:Notify({ Title = "Team", Content = tostring(choice or "none"), Duration = 2 })
			end,
		})
	end,
})
Dialogs:AddButton({
	Text = "Reset character",
	Risky = true,
	Confirm = { Title = "Reset character?", Content = "Your character will respawn.", ConfirmText = "Reset" },
	Func = function()
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.Health = 0
		end
	end,
})
Dialogs:AddLabel("Keyboard: arrows move, Enter picks, Backspace goes back, PageUp/PageDown switch tabs. Gamepad: D-pad, A, B, L1/R1 (L3 opens the menu).", true)

--==============================================================================
-- Cloud (configs)
--==============================================================================
local Cloud = Window:AddTab({ Name = "Cloud", Icon = "cloud", Section = "Menu" })
local CloudInfo = Cloud:AddRightGroupbox("About", "info")
CloudInfo:AddParagraph({
	Title = "Where configs are saved",
	Content = "LocalScripts can't write files, so by default configs last until you leave the game (they survive re-running the script). Pass <b>Storage = { List, Read, Write, Delete }</b> to <b>AddConfigManager</b> to save them somewhere else, such as a DataStore through a RemoteFunction.",
})
-- built last in the script (see the bottom) so autoload can see every element

Window:SetFolderCallback(function()
	Cloud:Select()
end)

--==============================================================================
-- Settings
--==============================================================================
-- Pinned = "Bottom" keeps Settings at the bottom of the sidebar
local Settings = Window:AddTab({ Name = "Settings", Icon = "settings", Pinned = "Bottom" })
local Menu = Settings:AddLeftGroupbox("Menu", "wrench")
Menu:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
Library.ToggleKeybind = Options.MenuKeybind

Menu:AddToggle("KeybindMenuOpen", {
	Text = "Show keybind list",
	Default = Library.KeybindFrame.Visible,
	Callback = function(value)
		Library.KeybindFrame.Visible = value
	end,
})
Menu:AddDropdown("NotificationSide", {
	Text = "Notification side",
	Values = { "Left", "Right" },
	Default = "Right",
	Callback = function(value)
		Library:SetNotifySide(value)
	end,
})
Menu:AddDropdown("DPIDropdown", {
	Text = "DPI scale",
	Values = { "75%", "90%", "100%", "110%", "125%" },
	Default = "100%",
	Callback = function(value)
		Library:SetDPIScale(tonumber((string.gsub(value, "%%", ""))))
	end,
})
Menu:AddToggle("ShowWatermark", {
	Text = "Show watermark",
	Default = true,
	Callback = function(value)
		Library:SetWatermarkVisibility(value)
	end,
})
Menu:AddToggle("MenuNavigation", {
	Text = "Keyboard / gamepad control",
	Default = true,
	Tooltip = "Arrow keys and the D-pad move through the menu",
	Callback = function(value)
		Library:SetNavigation(value)
	end,
})
Menu:AddCheckbox("Theme_Checkboxes", {
	Text = "Prefer checkboxes",
	Tooltip = "Sets RebornUI.ForceCheckbox for toggles created after this",
	Default = RebornUI.ForceCheckbox,
	Callback = function(value)
		RebornUI.ForceCheckbox = value
	end,
})
Menu:AddButton({
	Text = "Unload",
	Risky = true,
	Confirm = { Title = "Unload reborncheats?", Content = "The menu closes and every feature turns off.", ConfirmText = "Unload" },
	Func = function()
		Library:Unload()
	end,
})

local Look = Settings:AddLeftGroupbox("Look", "sparkles")
Look:AddToggle("Look_Gradients", {
	Text = "Accent gradients",
	Default = true,
	Callback = function(value)
		Library:SetGradients(value)
	end,
})
Look:AddToggle("Look_Glow", {
	Text = "Accent glow",
	Default = true,
	Callback = function(value)
		Library:SetGlow(value)
	end,
})
Look:AddToggle("Look_Border", {
	Text = "Border shimmer",
	Default = true,
	Callback = function(value)
		Library:SetAnimatedBorder(value)
	end,
})
Look:AddSlider("Look_SnowAmount", {
	Text = "Snow amount",
	Description = "Needs falling snow on (Theme)",
	Min = 25,
	Max = 200,
	Default = 100,
	Suffix = "%",
	Callback = function(value)
		Library:SetSnow(Library.Effects.Snow, value / 100)
	end,
})
Look:AddButton({
	Text = "Fold sidebar",
	Func = function()
		Window:ToggleSidebar()
	end,
}):AddButton({
	Text = "Search (Ctrl+K)",
	Func = function()
		Window:OpenPalette()
	end,
})

-- preset dropdown, colour pickers, corner radius, low effects mode, spacing and a reset button
RebornUI:AddThemeSettings(Settings, { Side = "Right" })

RebornUI:AddWatermark({ ShowFPS = true, ShowPing = true, ShowTime = true })

Library:OnUnload(function()
	Lighting.Brightness = original.Brightness
	Lighting.ClockTime = original.ClockTime
	Lighting.Ambient = original.Ambient
	Lighting.GlobalShadows = original.GlobalShadows
	print("[demo] Unloaded!")
end)

-- the config manager goes last so "Load on start" can restore every element above
RebornUI:AddConfigManager(Cloud, { Side = "Left" })

RebornUI:Notify({
	Title = "reborncheats loaded",
	Content = "Press <b>RightShift</b> to toggle the menu, <b>Ctrl+K</b> to search and <b>Ctrl+Z</b> to undo.",
	Type = "Success",
	Duration = 5,
})
