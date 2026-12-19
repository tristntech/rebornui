--[[
	reborncheats  -  RebornUI example (single LocalScript)
	https://github.com/tristntech/rebornui

	Put this in a LocalScript inside StarterPlayer > StarterPlayerScripts.
	The library is bundled below so nothing else is needed.

	GENERATED FILE - edit src/RebornUI.lua or examples/demo.lua, then run build.ps1
]]

local RebornUI = (function()
--[[
	reborncheats

	RebornUI - a modern, animated Roblox UI library (Luau)
	https://github.com/tristntech/rebornui

	Usage (ModuleScript):
		local RebornUI = require(path.to.RebornUI)
		local Window = RebornUI:CreateWindow({ Title = "reborn", TitleAccent = "cheats" })

	Full documentation: docs/DOCUMENTATION.md
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer

--==============================================================================
-- Library table
--==============================================================================

local RebornUI = {}
RebornUI.Version = "1.0.0"
RebornUI.Flags = {}      -- [flag] = current value
RebornUI.Options = {}    -- [flag] = element object
RebornUI.Windows = {}
RebornUI.FontFamily = "rbxasset://fonts/families/BuilderSans.json"
RebornUI.ShadowImage = "rbxassetid://6014261993"

RebornUI.Theme = {
	Accent       = Color3.fromRGB(59, 130, 246),
	Background   = Color3.fromRGB(13, 14, 18),
	Sidebar      = Color3.fromRGB(16, 17, 22),
	Section      = Color3.fromRGB(20, 21, 27),
	Element      = Color3.fromRGB(29, 31, 38),
	ElementHover = Color3.fromRGB(38, 40, 49),
	Stroke       = Color3.fromRGB(37, 39, 48),
	Text         = Color3.fromRGB(236, 238, 243),
	TextDim      = Color3.fromRGB(148, 153, 166),
	TextMuted    = Color3.fromRGB(90, 95, 108),
	Knob         = Color3.fromRGB(255, 255, 255),
	Success      = Color3.fromRGB(34, 197, 94),
	Warning      = Color3.fromRGB(234, 179, 8),
	Error        = Color3.fromRGB(239, 68, 68),
}

RebornUI._connections = {}

local ThemeBindings = {}  -- { {instance, property, themeKey} }
local ThemeHooks = {}     -- { {fn, owner} }
local Keybinds = {}       -- active keybind objects

local AUTO_X = Enum.AutomaticSize.X
local AUTO_Y = Enum.AutomaticSize.Y
local AUTO_XY = Enum.AutomaticSize.XY
local W_REG = Enum.FontWeight.Regular
local W_MED = Enum.FontWeight.Medium
local W_SEMI = Enum.FontWeight.SemiBold
local W_BOLD = Enum.FontWeight.Bold
local MB1 = Enum.UserInputType.MouseButton1
local TOUCH = Enum.UserInputType.Touch
local MOVE = Enum.UserInputType.MouseMovement

--==============================================================================
-- Utilities
--==============================================================================

local function GetFont(weight)
	return Font.new(RebornUI.FontFamily, weight or W_MED)
end

local function Connect(owner, signal, fn)
	local connection = signal:Connect(fn)
	table.insert(owner._connections, connection)
	return connection
end

local function SafeCall(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	task.spawn(function(...)
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[RebornUI] Callback error: " .. tostring(err))
		end
	end, ...)
end

local function Bind(object, property, key)
	object[property] = RebornUI.Theme[key]
	table.insert(ThemeBindings, { object, property, key })
end

local function AddHook(owner, fn)
	table.insert(ThemeHooks, { fn, owner })
end

local function Create(className, props, children)
	local object = Instance.new(className)
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	if className == "TextButton" or className == "TextLabel" or className == "TextBox" then
		object.Text = ""
		object.FontFace = GetFont(W_MED)
		object.TextSize = 14
		if className == "TextButton" then
			object.AutoButtonColor = false
		end
	end
	local parent
	if props then
		for key, value in pairs(props) do
			if key == "Parent" then
				parent = value
			elseif key == "Theme" then
				for property, themeKey in pairs(value) do
					Bind(object, property, themeKey)
				end
			else
				object[key] = value
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = object
		end
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local function Tween(object, props, time, style, direction)
	local tween = TweenService:Create(
		object,
		TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
end

-- Tween, or set instantly when time == 0
local function Animate(object, props, time, style, direction)
	if time == 0 then
		for key, value in pairs(props) do
			object[key] = value
		end
		return nil
	end
	return Tween(object, props, time, style, direction)
end

local function Corner(radius)
	return Create("UICorner", { CornerRadius = UDim.new(0, radius or 6) })
end

local function Round()
	return Create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function Stroke(themeKey, thickness, transparency)
	return Create("UIStroke", {
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Theme = { Color = themeKey or "Stroke" },
	})
end

local function Padding(top, right, bottom, left)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
	})
end

local function List(padding, direction, hAlign, vAlign)
	return Create("UIListLayout", {
		Padding = UDim.new(0, padding or 0),
		FillDirection = direction or Enum.FillDirection.Vertical,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

local function Label(props)
	props.BackgroundTransparency = 1
	props.FontFace = props.FontFace or GetFont(W_MED)
	props.TextSize = props.TextSize or 14
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	if props.Theme == nil then
		props.Theme = { TextColor3 = "Text" }
	end
	return Create("TextLabel", props)
end

local function Escape(text)
	text = tostring(text)
	text = string.gsub(text, "&", "&amp;")
	text = string.gsub(text, "<", "&lt;")
	text = string.gsub(text, ">", "&gt;")
	return text
end

local function ToHex(color)
	return string.format(
		"%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5)
	)
end

local function FromHex(hex)
	hex = string.gsub(tostring(hex), "#", "")
	if #hex ~= 6 then
		return nil
	end
	local r = tonumber(string.sub(hex, 1, 2), 16)
	local g = tonumber(string.sub(hex, 3, 4), 16)
	local b = tonumber(string.sub(hex, 5, 6), 16)
	if not (r and g and b) then
		return nil
	end
	return Color3.fromRGB(r, g, b)
end

local function NormalizeImage(icon)
	if type(icon) == "number" then
		return "rbxassetid://" .. icon
	end
	if type(icon) == "string" and string.match(icon, "^%d+$") then
		return "rbxassetid://" .. icon
	end
	return icon
end

local function Opts(value, key)
	if type(value) == "string" then
		return { [key or "Name"] = value }
	end
	return value or {}
end

local function IsClick(input)
	return input.UserInputType == MB1 or input.UserInputType == TOUCH
end

-- Screen-space pointer position (matches AbsolutePosition because IgnoreGuiInset = true)
local function PointerPosition(input)
	if input and input.UserInputType == TOUCH then
		local inset = GuiService:GetGuiInset()
		return Vector2.new(input.Position.X, input.Position.Y) + inset
	end
	return UserInputService:GetMouseLocation()
end

-- Generic drag helper: onStart(pos), onMove(pos), onEnd()
local function OnDrag(owner, hitbox, onStart, onMove, onEnd)
	local dragging = false
	Connect(owner, hitbox.InputBegan, function(input)
		if IsClick(input) then
			dragging = true
			if onStart then
				onStart(PointerPosition(input))
			end
		end
	end)
	Connect(owner, UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == MOVE or input.UserInputType == TOUCH) then
			onMove(PointerPosition(input))
		end
	end)
	Connect(owner, UserInputService.InputEnded, function(input)
		if dragging and IsClick(input) then
			dragging = false
			if onEnd then
				onEnd()
			end
		end
	end)
end

local function Ripple(window, button)
	local mouse = UserInputService:GetMouseLocation()
	local scale = window:_unscale(1)
	local relative = (mouse - button.AbsolutePosition) * scale
	local size = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * scale * 2.2
	local circle = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(relative.X, relative.Y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.82,
		ZIndex = button.ZIndex + 1,
		Parent = button,
	}, { Round() })
	Tween(circle, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, 0.55)
	task.delay(0.6, function()
		circle:Destroy()
	end)
end

-- Two-bar chevron drawn with frames (no image assets needed). Returns setter(open)
local function Chevron(parent)
	local holder = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(12, 8),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	local left = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -2, 0.5, 0),
		Size = UDim2.fromOffset(7, 2),
		Rotation = 45,
		Theme = { BackgroundColor3 = "TextDim" },
		Parent = holder,
	}, { Corner(1) })
	local right = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 2, 0.5, 0),
		Size = UDim2.fromOffset(7, 2),
		Rotation = -45,
		Theme = { BackgroundColor3 = "TextDim" },
		Parent = holder,
	}, { Corner(1) })
	return function(open)
		Tween(left, { Rotation = open and -45 or 45 }, 0.3)
		Tween(right, { Rotation = open and 45 or -45 }, 0.3)
	end
end

local function Ring(parent, size, themeKey, thickness)
	local ring = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent,
	}, { Round() })
	local stroke = Create("UIStroke", { Thickness = thickness or 1.6, Parent = ring })
	if themeKey then
		Bind(stroke, "Color", themeKey)
	end
	return ring, stroke
end

local KEY_NAMES = {
	LeftShift = "LShift", RightShift = "RShift",
	LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt",
	MouseButton1 = "MB1", MouseButton2 = "MB2", MouseButton3 = "MB3",
	Return = "Enter", Escape = "Esc", Backquote = "`",
	CapsLock = "Caps", PageUp = "PgUp", PageDown = "PgDn",
}

local function KeyName(key)
	if key == nil then
		return "None"
	end
	return KEY_NAMES[key.Name] or key.Name
end

local function ParseKey(key)
	if key == nil or key == "None" then
		return nil
	end
	if typeof(key) == "EnumItem" then
		return key
	end
	if type(key) == "string" then
		local ok, result = pcall(function()
			return Enum.KeyCode[key]
		end)
		if ok and result then
			return result
		end
		ok, result = pcall(function()
			return Enum.UserInputType[key]
		end)
		if ok and result then
			return result
		end
	end
	return nil
end

local function RegisterFlag(object)
	if object.Flag then
		RebornUI.Options[object.Flag] = object
		RebornUI.Flags[object.Flag] = object.Value
	end
end

local function SetFlag(object)
	if object.Flag then
		RebornUI.Flags[object.Flag] = object.Value
	end
end

--==============================================================================
-- Global input (keybinds)
--==============================================================================

local inputHooked = false

local function HookInput()
	if inputHooked then
		return
	end
	inputHooked = true

	Connect(RebornUI, UserInputService.InputBegan, function(input)
		for _, keybind in ipairs(Keybinds) do
			if keybind.Listening then
				if input.UserInputType == MB1 or input.UserInputType == TOUCH then
					keybind.Listening = false
					keybind:_render()
				elseif keybind:_capture(input) then
					return
				end
			end
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		for _, keybind in ipairs(Keybinds) do
			if keybind:_matches(input) then
				keybind:_press()
			end
		end
	end)

	Connect(RebornUI, UserInputService.InputEnded, function(input)
		for _, keybind in ipairs(Keybinds) do
			if keybind:_matches(input) then
				keybind:_release()
			end
		end
	end)
end

--==============================================================================
-- Classes
--==============================================================================

local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

local SubTab = {}
SubTab.__index = SubTab

local Section = {}
Section.__index = Section

local Element = {}
Element.__index = Element

function Element:SetVisible(visible)
	self.Hidden = not visible
	if self._frame then
		self._frame.Visible = visible
	end
end

function Element:Destroy()
	if self.Flag then
		RebornUI.Options[self.Flag] = nil
		RebornUI.Flags[self.Flag] = nil
	end
	for index, keybind in ipairs(Keybinds) do
		if keybind == self then
			table.remove(Keybinds, index)
			break
		end
	end
	if self._frame then
		self._frame:Destroy()
	end
end

--==============================================================================
-- Shared builders: keybind button & color picker
--==============================================================================

local function BuildKeybind(window, parent, opts, layoutOrder)
	local keybind = {
		Type = "Keybind",
		Name = opts.Name or "Keybind",
		Value = ParseKey(opts.Default),
		Mode = opts.Mode or "Toggle", -- "Toggle" | "Hold"
		Flag = opts.Flag,
		Callback = opts.Callback,
		ChangedCallback = opts.ChangedCallback,
		State = false,
		Listening = false,
		_window = window,
	}

	local button = Create("TextButton", {
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = AUTO_X,
		TextSize = 12,
		LayoutOrder = layoutOrder or 0,
		Theme = { BackgroundColor3 = "Element" },
		Parent = parent,
	}, {
		Corner(6),
		Padding(0, 8, 0, 8),
		Create("UISizeConstraint", { MinSize = Vector2.new(38, 0) }),
	})
	local stroke = Stroke()
	stroke.Parent = button
	keybind._button = button

	function keybind:_render()
		local theme = RebornUI.Theme
		button.Text = self.Listening and "..." or KeyName(self.Value)
		Tween(button, { TextColor3 = self.Listening and theme.Accent or theme.TextDim }, 0.15)
		Tween(stroke, { Color = self.Listening and theme.Accent or theme.Stroke }, 0.15)
	end

	function keybind:Set(key)
		self.Value = ParseKey(key)
		SetFlag(self)
		self:_render()
		SafeCall(self.ChangedCallback, self.Value)
	end

	function keybind:Get()
		return self.Value
	end

	function keybind:_capture(input)
		local key
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				self.Listening = false
				self:_render()
				return true
			end
			if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
				key = nil
			else
				key = input.KeyCode
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
			key = input.UserInputType
		else
			return false
		end
		self.Listening = false
		RebornUI._lastCapture = os.clock()
		self:Set(key)
		return true
	end

	function keybind:_matches(input)
		local value = self.Value
		if value == nil or self.Listening then
			return false
		end
		if value.EnumType == Enum.KeyCode then
			return input.KeyCode == value
		end
		return input.UserInputType == value
	end

	function keybind:_press()
		if self.Mode == "Hold" then
			self.State = true
		else
			self.State = not self.State
		end
		if self._onPress then
			self._onPress(self.State)
		end
		SafeCall(self.Callback, self.State)
	end

	function keybind:_release()
		if self.Mode == "Hold" and self.State then
			self.State = false
			if self._onPress then
				self._onPress(false)
			end
			SafeCall(self.Callback, false)
		end
	end

	Connect(window, button.Activated, function()
		if keybind.Listening then
			return
		end
		keybind.Listening = true
		keybind:_render()
	end)
	Connect(window, button.MouseEnter, function()
		if not keybind.Listening then
			Tween(button, { TextColor3 = RebornUI.Theme.Text }, 0.15)
		end
	end)
	Connect(window, button.MouseLeave, function()
		keybind:_render()
	end)

	AddHook(window, function()
		keybind:_render()
	end)
	keybind:_render()

	HookInput()
	table.insert(Keybinds, keybind)
	return keybind
end

local HUE_SEQUENCE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
	ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
	ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
	ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
	ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
	ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
	ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
})

local PICKER_HEIGHT = 146

local function BuildColorPicker(window, swatchParent, panelParent, opts, swatchOrder, panelOrder)
	local picker = {
		Type = "ColorPicker",
		Name = opts.Name or "Color",
		Value = opts.Default or Color3.fromRGB(255, 255, 255),
		Flag = opts.Flag,
		Callback = opts.Callback,
		Open = false,
	}
	local hue, sat, val = picker.Value:ToHSV()

	local swatch = Create("TextButton", {
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = picker.Value,
		LayoutOrder = swatchOrder or 0,
		Parent = swatchParent,
	}, {
		Corner(5),
		Create("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.82, Thickness = 1 }),
	})

	local panel = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = panelOrder or 100,
		Parent = panelParent,
	})
	local box = Create("Frame", {
		Position = UDim2.fromOffset(1, 5),
		Size = UDim2.new(1, -2, 0, PICKER_HEIGHT - 8),
		Theme = { BackgroundColor3 = "Element" },
		Parent = panel,
	}, { Corner(8) })
	Stroke().Parent = box

	local sv = Create("Frame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 90),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		Parent = box,
	}, { Corner(6) })
	Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = sv,
	}, { Corner(6), Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		Parent = sv,
	}, { Corner(6), Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local svCursor = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = sv,
	}, { Round(), Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
	local svHit = Create("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4, Parent = sv })

	local hueBar = Create("Frame", {
		Position = UDim2.fromOffset(8, 112),
		Size = UDim2.new(1, -100, 0, 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = box,
	}, { Corner(6), Create("UIGradient", { Color = HUE_SEQUENCE }) })
	local hueCursor = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(6, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 3,
		Parent = hueBar,
	}, { Corner(3), Create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.6, Thickness = 1 }) })
	local hueHit = Create("TextButton", { Size = UDim2.new(1, 0, 1, 8), Position = UDim2.fromOffset(0, -4), BackgroundTransparency = 1, ZIndex = 4, Parent = hueBar })

	local hexBox = Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 106),
		Size = UDim2.fromOffset(78, 24),
		TextSize = 12,
		ClearTextOnFocus = false,
		Text = "#" .. ToHex(picker.Value),
		Theme = { BackgroundColor3 = "Section", TextColor3 = "Text" },
		Parent = box,
	}, { Corner(6) })
	Stroke().Parent = hexBox

	local function update(fire)
		picker.Value = Color3.fromHSV(hue, sat, val)
		sv.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		svCursor.Position = UDim2.fromScale(sat, 1 - val)
		hueCursor.Position = UDim2.fromScale(hue, 0.5)
		swatch.BackgroundColor3 = picker.Value
		if not hexBox:IsFocused() then
			hexBox.Text = "#" .. ToHex(picker.Value)
		end
		SetFlag(picker)
		if fire then
			SafeCall(picker.Callback, picker.Value)
		end
	end

	local function setSV(position)
		local relative = (position - sv.AbsolutePosition) / sv.AbsoluteSize
		sat = math.clamp(relative.X, 0, 1)
		val = 1 - math.clamp(relative.Y, 0, 1)
		update(true)
	end

	local function setHue(position)
		hue = math.clamp((position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 0.999)
		update(true)
	end

	OnDrag(window, svHit, setSV, setSV)
	OnDrag(window, hueHit, setHue, setHue)

	Connect(window, hexBox.FocusLost, function()
		local color = FromHex(hexBox.Text)
		if color then
			picker:Set(color)
		else
			hexBox.Text = "#" .. ToHex(picker.Value)
		end
	end)

	function picker:Set(color, silent)
		if typeof(color) ~= "Color3" then
			color = FromHex(color)
			if not color then
				return
			end
		end
		hue, sat, val = color:ToHSV()
		update(not silent)
	end

	function picker:Get()
		return self.Value
	end

	function picker:SetOpen(open)
		self.Open = open
		Tween(panel, { Size = UDim2.new(1, 0, 0, open and PICKER_HEIGHT or 0) }, 0.35)
	end

	Connect(window, swatch.Activated, function()
		picker:SetOpen(not picker.Open)
	end)
	Connect(window, swatch.MouseEnter, function()
		Tween(swatch, { Size = UDim2.fromOffset(20, 20) }, 0.15)
	end)
	Connect(window, swatch.MouseLeave, function()
		Tween(swatch, { Size = UDim2.fromOffset(18, 18) }, 0.15)
	end)

	update(false)
	return picker
end

--==============================================================================
-- Window
--==============================================================================

function RebornUI:CreateWindow(opts)
	opts = opts or {}
	local window = setmetatable({}, Window)
	window._connections = {}
	window.Tabs = {}
	window.Visible = true
	window.ToggleKey = ParseKey(opts.ToggleKey) or Enum.KeyCode.RightShift
	window.FolderCallback = opts.FolderCallback
	window._notifyOrder = 0
	window._tipToken = 0

	local size = opts.Size or Vector2.new(700, 480)
	if typeof(size) == "UDim2" then
		size = Vector2.new(size.X.Offset, size.Y.Offset)
	end
	window.MinSize = opts.MinSize or Vector2.new(560, 380)

	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	window._baseScale = opts.Scale or math.min(1, (viewport.X - 24) / size.X, (viewport.Y - 24) / size.Y)

	local sidebarWidth = opts.SidebarWidth or 190

	------------------------------------------------------------------ root
	local gui = Create("ScreenGui", {
		Name = opts.GuiName or "RebornUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = opts.DisplayOrder or 50,
		Parent = opts.Parent or LocalPlayer:WaitForChild("PlayerGui"),
	})
	window._gui = gui

	local holder = Create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	window._holder = holder
	local scale = Create("UIScale", { Scale = window._baseScale * 0.92, Parent = holder })
	window._scale = scale

	local shadow = Create("ImageLabel", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 4),
		Size = UDim2.new(1, 70, 1, 70),
		BackgroundTransparency = 1,
		Image = RebornUI.ShadowImage,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 0,
		Parent = holder,
	})
	window._shadow = shadow

	local main = Create("CanvasGroup", {
		Name = "Main",
		Size = UDim2.fromScale(1, 1),
		GroupTransparency = 1,
		ZIndex = 1,
		Theme = { BackgroundColor3 = "Background" },
		Parent = holder,
	}, { Corner(12) })
	window._main = main

	local outline = Create("Frame", {
		Name = "Outline",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = holder,
	}, { Corner(12) })
	local outlineStroke = Stroke("Stroke", 1, 1)
	outlineStroke.Parent = outline
	window._outline = outlineStroke

	------------------------------------------------------------------ sidebar
	local sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = main,
	})
	Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0),
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = sidebar,
	})

	local header = Create("Frame", { Size = UDim2.new(1, -1, 0, 72), BackgroundTransparency = 1, Parent = sidebar })
	local logo = Create("Frame", {
		Position = UDim2.fromOffset(16, 18),
		Size = UDim2.fromOffset(36, 36),
		Theme = { BackgroundColor3 = "Element" },
		Parent = header,
	}, { Corner(9) })
	Stroke().Parent = logo
	local logoText, logoImage
	if opts.LogoImage then
		logoImage = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24),
			BackgroundTransparency = 1,
			Image = NormalizeImage(opts.LogoImage),
			Parent = logo,
		})
	else
		logoText = Label({
			Size = UDim2.fromScale(1, 1),
			Text = "",
			RichText = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			FontFace = GetFont(W_BOLD),
			TextSize = 16,
			Parent = logo,
		})
	end

	local title = Label({
		Position = UDim2.fromOffset(62, 18),
		Size = UDim2.new(1, -70, 0, 20),
		Text = "",
		RichText = true,
		FontFace = GetFont(W_BOLD),
		TextSize = 18,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	local subtitle = Label({
		Position = UDim2.fromOffset(62, 38),
		Size = UDim2.new(1, -70, 0, 16),
		Text = opts.Subtitle or "Universal",
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "TextDim" },
		Parent = header,
	})
	window._subtitle = subtitle

	window.Title = opts.Title or "reborn"
	window.TitleAccent = opts.TitleAccent or "cheats"
	local logoString = opts.LogoText or "RC"

	local function renderTitle()
		local hex = ToHex(RebornUI.Theme.Accent)
		title.Text = string.format('%s<font color="#%s">%s</font>', Escape(window.Title), hex, Escape(window.TitleAccent))
		if logoText then
			logoText.Text = string.format(
				'%s<font color="#%s">%s</font>',
				Escape(string.sub(logoString, 1, 1)),
				hex,
				Escape(string.sub(logoString, 2))
			)
		end
	end
	window._renderTitle = renderTitle
	AddHook(window, renderTitle)
	renderTitle()

	-- tab list
	local tabScroll = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 80),
		Size = UDim2.new(1, -1, 1, -80 - 70),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = sidebar,
	})
	local tabHighlight = Create("Frame", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 0, 36),
		Visible = false,
		Theme = { BackgroundColor3 = "Element" },
		Parent = tabScroll,
	}, { Corner(8) })
	Stroke("Stroke", 1, 0.4).Parent = tabHighlight
	local tabBar = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 16),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = tabHighlight,
	}, { Corner(2) })
	local tabHolder = Create("Frame", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = tabScroll,
	}, { List(4) })
	window._tabHighlight = tabHighlight
	window._tabBar = tabBar
	window._tabHolder = tabHolder

	-- user card
	local userCard = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, -1, 0, 66),
		BackgroundTransparency = 1,
		Parent = sidebar,
	})
	Create("Frame", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 0, 1),
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = userCard,
	})
	local avatar = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		Image = "",
		Theme = { BackgroundColor3 = "Element" },
		Parent = userCard,
	}, { Corner(9) })
	Create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 3, 1, 3),
		Size = UDim2.fromOffset(10, 10),
		Theme = { BackgroundColor3 = "Success" },
		Parent = avatar,
	}, { Round(), Stroke("Sidebar", 2) })
	local userName = Label({
		Position = UDim2.fromOffset(60, 15),
		Size = UDim2.new(1, -70, 0, 18),
		Text = opts.UserTitle or LocalPlayer.DisplayName,
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = userCard,
	})
	local userStatus = Label({
		Position = UDim2.fromOffset(60, 33),
		Size = UDim2.new(1, -70, 0, 16),
		Text = opts.UserSubtitle or ("@" .. LocalPlayer.Name),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "TextDim" },
		Parent = userCard,
	})
	window._userName = userName
	window._userStatus = userStatus
	task.spawn(function()
		local ok, image = pcall(function()
			return Players:GetUserThumbnailAsync(
				math.max(LocalPlayer.UserId, 1),
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
		end)
		if ok and avatar.Parent then
			avatar.Image = image
		end
	end)

	------------------------------------------------------------------ content
	local content = Create("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(sidebarWidth, 0),
		Size = UDim2.new(1, -sidebarWidth, 1, 0),
		BackgroundTransparency = 1,
		Parent = main,
	})

	local topbar = Create("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, Parent = content })
	local pageIcon = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 20, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 0.82,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = topbar,
	}, { Round() })
	Ring(pageIcon, 10, "Accent", 2)
	local pageTitle = Label({
		Position = UDim2.fromOffset(58, 0),
		Size = UDim2.new(1, -330, 1, 0),
		Text = "",
		FontFace = GetFont(W_SEMI),
		TextSize = 19,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = topbar,
	})
	window._pageTitle = pageTitle

	-- search
	local search = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -62, 0.5, 0),
		Size = UDim2.fromOffset(200, 34),
		Theme = { BackgroundColor3 = "Element" },
		Parent = topbar,
	}, { Corner(8) })
	local searchStroke = Stroke()
	searchStroke.Parent = search
	local magnifier = Create("Frame", {
		Position = UDim2.new(0, 12, 0.5, -7),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Parent = search,
	}, { Round(), Stroke("TextMuted", 1.5) })
	Create("Frame", {
		Position = UDim2.fromOffset(9, 9),
		Size = UDim2.fromOffset(5, 2),
		Rotation = 45,
		Theme = { BackgroundColor3 = "TextMuted" },
		Parent = magnifier,
	}, { Corner(1) })
	local searchBox = Create("TextBox", {
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -40, 1, 0),
		BackgroundTransparency = 1,
		PlaceholderText = opts.SearchPlaceholder or "Search... (Ctrl+F)",
		ClearTextOnFocus = false,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" },
		Parent = search,
	})
	window._searchBox = searchBox
	Connect(window, searchBox.Focused, function()
		Tween(searchStroke, { Color = RebornUI.Theme.Accent }, 0.2)
	end)
	Connect(window, searchBox.FocusLost, function()
		Tween(searchStroke, { Color = RebornUI.Theme.Stroke }, 0.2)
	end)
	Connect(window, searchBox:GetPropertyChangedSignal("Text"), function()
		window:_applySearch()
	end)
	if opts.Search == false then
		search.Visible = false
	end

	-- folder / config button
	local folderButton = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		Theme = { BackgroundColor3 = "Element" },
		Parent = topbar,
	}, { Corner(8) })
	Stroke().Parent = folderButton
	local folderBody = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 1),
		Size = UDim2.fromOffset(14, 10),
		BackgroundTransparency = 1,
		Parent = folderButton,
	}, { Corner(2) })
	local folderStroke = Stroke("TextDim", 1.5)
	folderStroke.Parent = folderBody
	local folderTab = Create("Frame", {
		Position = UDim2.new(0.5, -7, 0.5, -6),
		Size = UDim2.fromOffset(6, 3),
		Theme = { BackgroundColor3 = "TextDim" },
		Parent = folderButton,
	}, { Corner(1) })
	Connect(window, folderButton.MouseEnter, function()
		Tween(folderButton, { BackgroundColor3 = RebornUI.Theme.ElementHover }, 0.15)
		Tween(folderStroke, { Color = RebornUI.Theme.Accent }, 0.15)
		Tween(folderTab, { BackgroundColor3 = RebornUI.Theme.Accent }, 0.15)
	end)
	Connect(window, folderButton.MouseLeave, function()
		Tween(folderButton, { BackgroundColor3 = RebornUI.Theme.Element }, 0.15)
		Tween(folderStroke, { Color = RebornUI.Theme.TextDim }, 0.15)
		Tween(folderTab, { BackgroundColor3 = RebornUI.Theme.TextDim }, 0.15)
	end)
	Connect(window, folderButton.Activated, function()
		if window.FolderCallback then
			SafeCall(window.FolderCallback)
		else
			window:Notify({ Title = "Configs", Content = "Set FolderCallback in CreateWindow to use this button.", Duration = 3 })
		end
	end)
	if opts.FolderButton == false then
		folderButton.Visible = false
		search.Position = UDim2.new(1, -18, 0.5, 0)
	end

	-- pages
	local pages = Create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 1, -62),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = content,
	})
	window._pages = pages
	local cover = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Theme = { BackgroundColor3 = "Background" },
		Parent = pages,
	})
	window._cover = cover

	-- resize grip
	local grip = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = main,
	})
	for _, point in ipairs({ { 11, 11 }, { 7, 11 }, { 11, 7 }, { 3, 11 }, { 11, 3 }, { 7, 7 } }) do
		Create("Frame", {
			Position = UDim2.fromOffset(point[1], point[2]),
			Size = UDim2.fromOffset(2, 2),
			ZIndex = 10,
			Theme = { BackgroundColor3 = "TextMuted" },
			Parent = grip,
		}, { Corner(1) })
	end
	if opts.Resizable == false then
		grip.Visible = false
	end

	------------------------------------------------------------------ overlays
	local notifyHolder = Create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.new(0, 290, 1, -36),
		BackgroundTransparency = 1,
		Parent = gui,
	}, { List(8, nil, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom) })
	window._notifyHolder = notifyHolder

	local tooltip = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = AUTO_XY,
		Visible = false,
		ZIndex = 200,
		Theme = { BackgroundColor3 = "Section" },
		Parent = gui,
	}, { Corner(6), Padding(6, 9, 6, 9), Create("UISizeConstraint", { MaxSize = Vector2.new(260, 400) }) })
	Stroke().Parent = tooltip
	local tooltipLabel = Label({
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = AUTO_XY,
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		ZIndex = 201,
		Theme = { TextColor3 = "TextDim" },
		Parent = tooltip,
	})
	window._tooltip = tooltip
	window._tooltipLabel = tooltipLabel
	Connect(window, RunService.RenderStepped, function()
		if tooltip.Visible then
			local mouse = UserInputService:GetMouseLocation()
			tooltip.Position = UDim2.fromOffset(mouse.X + 14, mouse.Y + 16)
		end
	end)

	------------------------------------------------------------------ dragging & resizing
	local dragStart, startPosition
	local function beginDrag(position)
		dragStart = position
		startPosition = holder.Position
	end
	local function moveDrag(position)
		local delta = position - dragStart
		Tween(holder, {
			Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			),
		}, 0.08)
	end
	OnDrag(window, topbar, beginDrag, moveDrag)
	OnDrag(window, header, beginDrag, moveDrag)

	local resizeStart, startSize, resizePosition
	OnDrag(window, grip, function(position)
		resizeStart = position
		startSize = Vector2.new(holder.Size.X.Offset, holder.Size.Y.Offset)
		resizePosition = holder.Position
	end, function(position)
		local currentScale = scale.Scale
		local delta = (position - resizeStart) / currentScale
		local width = math.max(window.MinSize.X, startSize.X + delta.X)
		local height = math.max(window.MinSize.Y, startSize.Y + delta.Y)
		holder.Size = UDim2.fromOffset(width, height)
		holder.Position = UDim2.new(
			resizePosition.X.Scale,
			resizePosition.X.Offset + (width - startSize.X) * currentScale / 2,
			resizePosition.Y.Scale,
			resizePosition.Y.Offset + (height - startSize.Y) * currentScale / 2
		)
	end)

	------------------------------------------------------------------ hotkeys
	Connect(window, UserInputService.InputBegan, function(input)
		if UserInputService:GetFocusedTextBox() then
			return
		end
		-- don't react to the key that a keybind button is currently capturing
		if os.clock() - (RebornUI._lastCapture or 0) < 0.1 then
			return
		end
		for _, keybind in ipairs(Keybinds) do
			if keybind.Listening then
				return
			end
		end
		if window.ToggleKey and input.KeyCode == window.ToggleKey then
			window:Toggle()
			return
		end
		if input.KeyCode == Enum.KeyCode.F and window.Visible and search.Visible
			and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			task.delay(0.05, function()
				searchBox:CaptureFocus()
			end)
		end
	end)

	------------------------------------------------------------------ mobile toggle button
	local showMobile = opts.MobileButton
	if showMobile == nil then
		showMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	end
	if showMobile then
		local mobile = Create("TextButton", {
			Position = UDim2.fromOffset(20, 90),
			Size = UDim2.fromOffset(46, 46),
			RichText = true,
			FontFace = GetFont(W_BOLD),
			TextSize = 16,
			ZIndex = 150,
			Theme = { BackgroundColor3 = "Section", TextColor3 = "Text" },
			Parent = gui,
		}, { Round() })
		Stroke("Accent", 1.5).Parent = mobile
		local function renderMobile()
			mobile.Text = string.format(
				'%s<font color="#%s">%s</font>',
				Escape(string.sub(logoString, 1, 1)),
				ToHex(RebornUI.Theme.Accent),
				Escape(string.sub(logoString, 2))
			)
		end
		AddHook(window, renderMobile)
		renderMobile()
		local moved, origin, startPos = false, nil, nil
		OnDrag(window, mobile, function(position)
			moved = false
			origin = position
			startPos = mobile.Position
		end, function(position)
			local delta = position - origin
			if delta.Magnitude > 6 then
				moved = true
			end
			if moved then
				mobile.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
			end
		end, function()
			if not moved then
				window:Toggle()
			end
		end)
	end

	table.insert(RebornUI.Windows, window)

	-- open animation
	window:_animate(true)
	return window
end

function Window:_unscale(value)
	return value / math.max(self._scale.Scale, 0.01)
end

function Window:_animate(visible)
	local holder = self._holder
	if visible then
		holder.Visible = true
		Tween(self._scale, { Scale = self._baseScale }, 0.45, Enum.EasingStyle.Back)
		Tween(self._main, { GroupTransparency = 0 }, 0.3)
		Tween(self._outline, { Transparency = 0 }, 0.3)
		Tween(self._shadow, { ImageTransparency = 0.45 }, 0.4)
	else
		Tween(self._scale, { Scale = self._baseScale * 0.94 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		Tween(self._main, { GroupTransparency = 1 }, 0.2)
		Tween(self._outline, { Transparency = 1 }, 0.2)
		Tween(self._shadow, { ImageTransparency = 1 }, 0.2)
		self._tooltip.Visible = false
		task.delay(0.22, function()
			if not self.Visible and holder.Parent then
				holder.Visible = false
			end
		end)
	end
end

function Window:SetVisible(visible)
	visible = visible and true or false
	if self.Visible == visible then
		return
	end
	self.Visible = visible
	self:_animate(visible)
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:IsVisible()
	return self.Visible
end

function Window:SetToggleKey(key)
	self.ToggleKey = ParseKey(key)
end

function Window:SetTitle(titleText, accentText)
	self.Title = titleText or self.Title
	self.TitleAccent = accentText or self.TitleAccent
	self._renderTitle()
end

function Window:SetSubtitle(text)
	self._subtitle.Text = tostring(text)
end

function Window:SetUser(titleText, subtitleText)
	if titleText then
		self._userName.Text = tostring(titleText)
	end
	if subtitleText then
		self._userStatus.Text = tostring(subtitleText)
	end
end

function Window:SetScale(value)
	self._baseScale = value
	if self.Visible then
		Tween(self._scale, { Scale = value }, 0.3)
	end
end

function Window:_fadeCover()
	self._cover.BackgroundTransparency = 0
	Tween(self._cover, { BackgroundTransparency = 1 }, 0.35)
end

function Window:_attachTooltip(target, text)
	local hovering = false
	Connect(self, target.MouseEnter, function()
		hovering = true
		self._tipToken = self._tipToken + 1
		local token = self._tipToken
		task.delay(0.35, function()
			if hovering and token == self._tipToken and self.Visible then
				self._tooltipLabel.Text = tostring(text)
				self._tooltip.Visible = true
			end
		end)
	end)
	Connect(self, target.MouseLeave, function()
		hovering = false
		self._tipToken = self._tipToken + 1
		self._tooltip.Visible = false
	end)
end

function Window:_applySearch()
	local query = string.lower(self._searchBox.Text or "")
	local tab = self.ActiveTab
	if not tab then
		return
	end
	for _, sub in ipairs(tab.SubTabs) do
		for _, section in ipairs(sub.Sections) do
			local sectionMatch = query == "" or string.find(section.NameLower, query, 1, true) ~= nil
			local any = false
			for _, entry in ipairs(section.Elements) do
				local visible = (not entry.Object.Hidden)
					and (sectionMatch or string.find(entry.Name, query, 1, true) ~= nil)
				entry.Frame.Visible = visible
				if visible then
					any = true
				end
			end
			section.Frame.Visible = (not section.Hidden) and (query == "" or sectionMatch or any)
		end
	end
end

function Window:SelectTab(tab, instant)
	if self.ActiveTab == tab then
		return
	end
	local previous = self.ActiveTab
	self.ActiveTab = tab
	if previous then
		previous.Page.Visible = false
		previous._render(false)
	end
	tab.Page.Visible = true
	tab._render(instant)

	local highlight = self._tabHighlight
	local y = (tab.Index - 1) * 40
	if not highlight.Visible then
		highlight.Visible = true
		instant = true
	end
	Animate(highlight, { Position = UDim2.fromOffset(12, y) }, instant and 0 or 0.35)
	self._tabBar.Size = UDim2.fromOffset(3, 4)
	Tween(self._tabBar, { Size = UDim2.fromOffset(3, 16) }, 0.4, Enum.EasingStyle.Back)

	local pageTitle = self._pageTitle
	pageTitle.Text = tab.Name
	if not instant then
		pageTitle.TextTransparency = 1
		pageTitle.Position = UDim2.fromOffset(66, 0)
		Tween(pageTitle, { TextTransparency = 0, Position = UDim2.fromOffset(58, 0) }, 0.35)
		self:_fadeCover()
		tab.Page.Position = UDim2.fromOffset(0, 12)
		Tween(tab.Page, { Position = UDim2.fromOffset(0, 0) }, 0.4)
	end
	task.defer(function()
		tab:_snapHighlight(true)
	end)
	self:_applySearch()
end

function Window:Notify(opts)
	opts = Opts(opts, "Content")
	local theme = RebornUI.Theme
	local kind = opts.Type or "Info"
	local colorKey = ({ Success = "Success", Warning = "Warning", Error = "Error" })[kind] or "Accent"
	local duration = opts.Duration or 4

	self._notifyOrder = self._notifyOrder + 1
	local wrapper = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._notifyOrder,
		Parent = self._notifyHolder,
	})
	local card = Create("TextButton", {
		Position = UDim2.new(1, 30, 0, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Theme = { BackgroundColor3 = "Section" },
		Parent = wrapper,
	}, { Corner(10), Padding(12, 14, 12, 14), List(6) })
	Stroke().Parent = card

	local titleRow = Create("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = 1, Parent = card })
	local dot = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = theme[colorKey],
		Parent = titleRow,
	}, { Round() })
	Create("UIStroke", { Color = theme[colorKey], Transparency = 0.6, Thickness = 3, Parent = dot })
	Label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -18, 1, 0),
		Text = opts.Title or "Notification",
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = titleRow,
	})
	if opts.Content and opts.Content ~= "" then
		Label({
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = AUTO_Y,
			Text = opts.Content,
			TextSize = 13,
			TextWrapped = true,
			RichText = true,
			LayoutOrder = 2,
			Theme = { TextColor3 = "TextDim" },
			Parent = card,
		})
	end
	local track = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 3),
		LayoutOrder = 3,
		Theme = { BackgroundColor3 = "Element" },
		Parent = card,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = theme[colorKey],
		Parent = track,
	}, { Round() })

	Tween(card, { Position = UDim2.fromScale(0, 0) }, 0.45, Enum.EasingStyle.Quint)
	Tween(fill, { Size = UDim2.fromScale(0, 1) }, duration, Enum.EasingStyle.Linear)

	local closed = false
	local function close()
		if closed then
			return
		end
		closed = true
		Tween(card, { Position = UDim2.new(1, 30, 0, 0) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.3, function()
			if not wrapper.Parent then
				return
			end
			wrapper.AutomaticSize = Enum.AutomaticSize.None
			wrapper.Size = UDim2.new(1, 0, 0, wrapper.AbsoluteSize.Y)
			Tween(wrapper, { Size = UDim2.new(1, 0, 0, 0) }, 0.2)
			task.delay(0.22, function()
				wrapper:Destroy()
			end)
		end)
	end
	card.Activated:Connect(close)
	task.delay(duration, close)

	return { Close = close }
end

function Window:Destroy()
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	self._connections = {}
	for index = #Keybinds, 1, -1 do
		if Keybinds[index]._window == self then
			table.remove(Keybinds, index)
		end
	end
	for index = #ThemeHooks, 1, -1 do
		if ThemeHooks[index][2] == self then
			table.remove(ThemeHooks, index)
		end
	end
	for index, other in ipairs(RebornUI.Windows) do
		if other == self then
			table.remove(RebornUI.Windows, index)
			break
		end
	end
	self.Visible = false
	self:_animate(false)
	task.delay(0.25, function()
		self._gui:Destroy()
	end)
end

--==============================================================================
-- Tabs
--==============================================================================

function Window:AddTab(opts)
	opts = Opts(opts)
	local window = self
	local tab = setmetatable({
		Window = window,
		Name = opts.Name or "Tab",
		SubTabs = {},
		Index = #self.Tabs + 1,
		_hover = false,
	}, Tab)

	local button = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = tab.Index,
		Parent = self._tabHolder,
	})
	local iconHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Parent = button,
	})
	local iconImage, ringStroke
	if opts.Icon then
		iconImage = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = NormalizeImage(opts.Icon),
			Parent = iconHolder,
		})
	else
		local _, stroke = Ring(iconHolder, 11, nil, 1.6)
		ringStroke = stroke
	end
	local label = Label({
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -46, 1, 0),
		Text = tab.Name,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = {},
		Parent = button,
	})

	function tab._render(instant)
		local theme = RebornUI.Theme
		local time = instant and 0 or 0.2
		local selected = window.ActiveTab == tab
		local textColor = theme.TextDim
		local iconColor = theme.TextMuted
		if selected then
			textColor = theme.Text
			iconColor = theme.Accent
		elseif tab._hover then
			textColor = theme.TextDim:Lerp(theme.Text, 0.6)
			iconColor = theme.TextDim
		end
		Animate(label, { TextColor3 = textColor }, time)
		if iconImage then
			Animate(iconImage, { ImageColor3 = iconColor }, time)
		end
		if ringStroke then
			Animate(ringStroke, { Color = iconColor }, time)
		end
	end

	Connect(window, button.MouseEnter, function()
		tab._hover = true
		tab._render(false)
	end)
	Connect(window, button.MouseLeave, function()
		tab._hover = false
		tab._render(false)
	end)
	Connect(window, button.Activated, function()
		window:SelectTab(tab)
	end)
	AddHook(window, function()
		tab._render(false)
	end)

	-- page
	tab.Page = Create("Frame", {
		Name = tab.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self._pages,
	})
	tab.SubBar = Create("Frame", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 0, 34),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = tab.Page,
	})
	tab.SubHighlight = Create("Frame", {
		Size = UDim2.fromOffset(0, 34),
		Theme = { BackgroundColor3 = "Element" },
		Parent = tab.SubBar,
	}, { Corner(8) })
	Stroke("Stroke", 1, 0.4).Parent = tab.SubHighlight
	Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(2, 14),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = tab.SubHighlight,
	}, { Corner(1) })
	tab.SubList = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = tab.SubBar,
	}, { List(6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	tab.SubPages = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = tab.Page,
	})
	tab.SubCover = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Theme = { BackgroundColor3 = "Background" },
		Parent = tab.SubPages,
	})

	table.insert(self.Tabs, tab)
	tab._render(true)
	if not self.ActiveTab then
		self:SelectTab(tab, true)
	end
	return tab
end

function Tab:Select()
	self.Window:SelectTab(self)
end

function Tab:_snapHighlight(instant)
	local sub = self.ActiveSubTab
	if not sub or not sub.Button then
		return
	end
	local window = self.Window
	local offset = sub.Button.AbsolutePosition - self.SubBar.AbsolutePosition
	local width = sub.Button.AbsoluteSize.X
	Animate(self.SubHighlight, {
		Position = UDim2.fromOffset(window:_unscale(offset.X), 0),
		Size = UDim2.fromOffset(window:_unscale(width), 34),
	}, instant and 0 or 0.35)
end

function Tab:_default()
	if not self._implicit then
		if #self.SubTabs > 0 then
			return self.SubTabs[1]
		end
		self._implicit = self:AddSubTab({ Name = self.Name, _implicit = true })
	end
	return self._implicit
end

function Tab:AddSection(opts)
	return self:_default():AddSection(opts)
end

function Tab:AddSubTab(opts)
	opts = Opts(opts)
	local tab = self
	local window = self.Window
	local sub = setmetatable({
		Tab = tab,
		Window = window,
		Name = opts.Name or "SubTab",
		Sections = {},
		Index = #self.SubTabs + 1,
		_autoSide = 0,
		_hover = false,
	}, SubTab)

	if not opts._implicit then
		tab.SubBar.Visible = true
		tab.SubPages.Position = UDim2.fromOffset(0, 46)
		tab.SubPages.Size = UDim2.new(1, 0, 1, -46)

		local button = Create("TextButton", {
			Size = UDim2.fromOffset(0, 34),
			AutomaticSize = AUTO_X,
			BackgroundTransparency = 1,
			LayoutOrder = sub.Index,
			Parent = tab.SubList,
		}, {
			Padding(0, 14, 0, 12),
			List(8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center),
		})
		local iconHolder = Create("Frame", {
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = button,
		})
		local iconImage, ringStroke
		if opts.Icon then
			iconImage = Create("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = NormalizeImage(opts.Icon),
				Parent = iconHolder,
			})
		else
			local _, stroke = Ring(iconHolder, 10, nil, 1.5)
			ringStroke = stroke
		end
		local label = Label({
			Size = UDim2.fromOffset(0, 34),
			AutomaticSize = AUTO_X,
			Text = sub.Name,
			TextSize = 13,
			LayoutOrder = 2,
			Theme = {},
			Parent = button,
		})
		sub.Button = button

		function sub._render(instant)
			local theme = RebornUI.Theme
			local time = instant and 0 or 0.2
			local selected = tab.ActiveSubTab == sub
			local textColor = theme.TextDim
			local iconColor = theme.TextMuted
			if selected then
				textColor = theme.Text
				iconColor = theme.Accent
			elseif sub._hover then
				textColor = theme.TextDim:Lerp(theme.Text, 0.6)
			end
			Animate(label, { TextColor3 = textColor }, time)
			if iconImage then
				Animate(iconImage, { ImageColor3 = iconColor }, time)
			end
			if ringStroke then
				Animate(ringStroke, { Color = iconColor }, time)
			end
		end

		Connect(window, button.MouseEnter, function()
			sub._hover = true
			sub._render(false)
		end)
		Connect(window, button.MouseLeave, function()
			sub._hover = false
			sub._render(false)
		end)
		Connect(window, button.Activated, function()
			sub:Select()
		end)
		Connect(window, button:GetPropertyChangedSignal("AbsoluteSize"), function()
			if tab.ActiveSubTab == sub then
				tab:_snapHighlight(true)
			end
		end)
		Connect(window, button:GetPropertyChangedSignal("AbsolutePosition"), function()
			if tab.ActiveSubTab == sub then
				tab:_snapHighlight(true)
			end
		end)
		AddHook(window, function()
			sub._render(false)
		end)
		sub._render(true)
	end

	local page = Create("ScrollingFrame", {
		Name = sub.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
		Visible = false,
		Theme = { ScrollBarImageColor3 = "Stroke" },
		Parent = tab.SubPages,
	}, { Padding(2, 18, 18, 18) })
	sub.Page = page
	sub.Left = Create("Frame", {
		Name = "Left",
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = page,
	}, { List(12) })
	sub.Right = Create("Frame", {
		Name = "Right",
		Position = UDim2.new(0.5, 6, 0, 0),
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = page,
	}, { List(12) })

	table.insert(tab.SubTabs, sub)
	if not tab.ActiveSubTab then
		sub:Select(true)
	end
	return sub
end

function SubTab:Select(instant)
	local tab = self.Tab
	if tab.ActiveSubTab == self then
		return
	end
	local previous = tab.ActiveSubTab
	tab.ActiveSubTab = self
	if previous then
		previous.Page.Visible = false
		if previous._render then
			previous._render(false)
		end
	end
	self.Page.Visible = true
	if self._render then
		self._render(instant)
	end
	tab:_snapHighlight(instant)
	if not instant then
		tab.SubCover.BackgroundTransparency = 0
		Tween(tab.SubCover, { BackgroundTransparency = 1 }, 0.3)
		self.Page.Position = UDim2.fromOffset(0, 10)
		Tween(self.Page, { Position = UDim2.fromOffset(0, 0) }, 0.35)
	end
	self.Window:_applySearch()
end

--==============================================================================
-- Sections
--==============================================================================

function SubTab:AddSection(opts)
	opts = Opts(opts)
	local side = opts.Side
	if side == nil then
		self._autoSide = self._autoSide + 1
		side = (self._autoSide % 2 == 1) and "Left" or "Right"
	end
	local column = (string.lower(tostring(side)) == "right") and self.Right or self.Left

	local section = setmetatable({
		SubTab = self,
		Window = self.Window,
		Name = opts.Name or "Section",
		NameLower = string.lower(opts.Name or "section"),
		Elements = {},
		Hidden = false,
		_order = 0,
	}, Section)

	local frame = Create("Frame", {
		Name = section.Name,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		LayoutOrder = #self.Sections + 1,
		Theme = { BackgroundColor3 = "Section" },
		Parent = column,
	}, { Corner(10) })
	Stroke().Parent = frame

	local header = Create("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Parent = frame })
	local iconHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		Parent = header,
	})
	if opts.Icon then
		Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = NormalizeImage(opts.Icon),
			Theme = { ImageColor3 = "Accent" },
			Parent = iconHolder,
		})
	else
		Ring(iconHolder, 11, "Accent", 2)
	end
	local headerLabel = Label({
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Text = section.Name,
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	Create("Frame", {
		Position = UDim2.new(0, 16, 1, -1),
		Size = UDim2.new(1, -32, 0, 1),
		BackgroundTransparency = 0.5,
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = header,
	})

	local body = Create("Frame", {
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = frame,
	}, { List(2), Padding(0, 16, 12, 16) })

	section.Frame = frame
	section.Body = body
	section._headerLabel = headerLabel
	table.insert(self.Sections, section)
	return section
end

function Section:SetName(name)
	self.Name = tostring(name)
	self.NameLower = string.lower(self.Name)
	self._headerLabel.Text = self.Name
end

function Section:SetVisible(visible)
	self.Hidden = not visible
	self.Frame.Visible = visible
end

function Section:_nextOrder()
	self._order = self._order + 1
	return self._order
end

function Section:_register(object, frame, name, tooltip, hoverTarget)
	object._frame = frame
	object.Hidden = false
	table.insert(self.Elements, { Name = string.lower(name or ""), Frame = frame, Object = object })
	RegisterFlag(object)
	if tooltip then
		self.Window:_attachTooltip(hoverTarget or frame, tooltip)
	end
	return setmetatable(object, Element)
end

-- A transparent element row with a label on the left and a right-aligned addon strip
function Section:_row(name, height)
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(0) })
	local row = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, height or 30),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = holder,
	})
	local label = Label({
		Size = UDim2.new(1, -60, 1, 0),
		Text = name,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = {},
		Parent = row,
	})
	local addons = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		Parent = row,
	}, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	local window = self.Window
	Connect(window, addons:GetPropertyChangedSignal("AbsoluteSize"), function()
		label.Size = UDim2.new(1, -(window:_unscale(addons.AbsoluteSize.X) + 10), 1, 0)
	end)
	return holder, row, label, addons
end

--==============================================================================
-- Elements
--==============================================================================

-------------------------------------------------------------------- Toggle
function Section:AddToggle(opts)
	opts = Opts(opts)
	local window = self.Window
	local toggle = {
		Type = "Toggle",
		Name = opts.Name or "Toggle",
		Value = opts.Default == true,
		Flag = opts.Flag,
		Callback = opts.Callback,
		_hover = false,
		_addonOrder = 0,
		_panelOrder = 1,
	}

	local holder, row, label, addons = self:_row(toggle.Name, 30)

	local track = Create("Frame", {
		Size = UDim2.fromOffset(36, 20),
		LayoutOrder = 1000,
		Parent = addons,
	}, { Round() })
	local trackStroke = Create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = track })
	local knob = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Parent = track,
	}, { Round() })

	local function render(instant)
		local theme = RebornUI.Theme
		local time = instant and 0 or 0.25
		local on = toggle.Value
		Animate(track, { BackgroundColor3 = on and theme.Accent or theme.Element }, time)
		Animate(trackStroke, { Color = on and theme.Accent or theme.Stroke }, time)
		Animate(knob, {
			Position = on and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = on and theme.Knob or theme.TextMuted,
		}, instant and 0 or 0.35, Enum.EasingStyle.Back)
		local textColor = theme.TextDim
		if on then
			textColor = theme.Text
		elseif toggle._hover then
			textColor = theme.TextDim:Lerp(theme.Text, 0.55)
		end
		Animate(label, { TextColor3 = textColor }, time)
	end

	function toggle:Set(value, silent)
		self.Value = value and true or false
		SetFlag(self)
		render(false)
		if not silent then
			SafeCall(self.Callback, self.Value)
		end
	end

	function toggle:Get()
		return self.Value
	end

	function toggle:Toggle()
		self:Set(not self.Value)
	end

	function toggle:AddKeybind(kopts)
		kopts = Opts(kopts, "Default")
		self._addonOrder = self._addonOrder + 1
		local keybind = BuildKeybind(window, addons, kopts, self._addonOrder)
		local owner = self
		keybind._onPress = function(state)
			if keybind.Mode == "Hold" then
				owner:Set(state)
			else
				owner:Set(not owner.Value)
			end
		end
		RegisterFlag(keybind)
		return setmetatable(keybind, Element)
	end

	function toggle:AddColorPicker(copts)
		copts = Opts(copts)
		self._addonOrder = self._addonOrder + 1
		self._panelOrder = self._panelOrder + 1
		local picker = BuildColorPicker(window, addons, holder, copts, self._addonOrder, self._panelOrder)
		RegisterFlag(picker)
		return setmetatable(picker, Element)
	end

	Connect(window, row.Activated, function()
		toggle:Set(not toggle.Value)
	end)
	Connect(window, row.MouseEnter, function()
		toggle._hover = true
		render(false)
	end)
	Connect(window, row.MouseLeave, function()
		toggle._hover = false
		render(false)
	end)
	AddHook(window, function()
		render(false)
	end)
	render(true)

	return self:_register(toggle, holder, toggle.Name, opts.Tooltip, row)
end

-------------------------------------------------------------------- Slider
function Section:AddSlider(opts)
	opts = Opts(opts)
	local window = self.Window
	local min = opts.Min or 0
	local max = opts.Max or 100
	local increment = opts.Increment or opts.Rounding or 1
	local decimals = 0
	do
		local text = tostring(increment)
		local dot = string.find(text, ".", 1, true)
		if dot then
			decimals = #text - dot
		end
	end

	local slider = {
		Type = "Slider",
		Name = opts.Name or "Slider",
		Min = min,
		Max = max,
		Increment = increment,
		Suffix = opts.Suffix or "",
		Flag = opts.Flag,
		Callback = opts.Callback,
	}

	local function round(value)
		value = math.clamp(value, min, max)
		value = math.floor((value - min) / increment + 0.5) * increment + min
		value = math.clamp(value, min, max)
		return tonumber(string.format("%." .. decimals .. "f", value))
	end

	local function format(value)
		return string.format("%." .. decimals .. "f", value) .. slider.Suffix
	end

	slider.Value = round(opts.Default or min)

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	Label({
		Size = UDim2.new(1, -80, 0, 22),
		Text = slider.Name,
		TextSize = 14,
		Parent = holder,
	})
	local valueBox = Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(76, 22),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		Theme = { TextColor3 = "TextDim" },
		Parent = holder,
	})
	local track = Create("Frame", {
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 6),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, {
		Round(),
		Create("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(200, 200, 200), Color3.new(1, 1, 1)),
		}),
	})
	local knob = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(12, 12),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Knob" },
		Parent = track,
	}, { Round() })
	local knobStroke = Stroke("Accent", 2)
	knobStroke.Parent = knob
	local hit = Create("TextButton", {
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = holder,
	})

	local dragging, hovering = false, false
	local function renderKnob()
		local big = dragging or hovering
		Tween(knob, { Size = big and UDim2.fromOffset(16, 16) or UDim2.fromOffset(12, 12) }, 0.2, Enum.EasingStyle.Back)
	end

	local function render(instant)
		local percent = 0
		if max > min then
			percent = (slider.Value - min) / (max - min)
		end
		local time = instant and 0 or 0.12
		Animate(fill, { Size = UDim2.fromScale(percent, 1) }, time)
		Animate(knob, { Position = UDim2.fromScale(percent, 0.5) }, time)
		if not valueBox:IsFocused() then
			valueBox.Text = format(slider.Value)
		end
	end

	function slider:Set(value, silent)
		value = tonumber(value)
		if not value then
			return
		end
		value = round(value)
		local changed = value ~= self.Value
		self.Value = value
		SetFlag(self)
		render(false)
		if changed and not silent then
			SafeCall(self.Callback, value)
		end
	end

	function slider:Get()
		return self.Value
	end

	local function setFromPosition(position)
		local relative = (position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
		slider:Set(min + (max - min) * math.clamp(relative, 0, 1))
	end

	OnDrag(window, hit, function(position)
		dragging = true
		renderKnob()
		setFromPosition(position)
	end, setFromPosition, function()
		dragging = false
		renderKnob()
	end)
	Connect(window, hit.MouseEnter, function()
		hovering = true
		renderKnob()
	end)
	Connect(window, hit.MouseLeave, function()
		hovering = false
		renderKnob()
	end)
	Connect(window, valueBox.Focused, function()
		valueBox.Text = string.format("%." .. decimals .. "f", slider.Value)
	end)
	Connect(window, valueBox.FocusLost, function()
		local number = tonumber(string.match(valueBox.Text, "%-?[%d%.]+") or "")
		if number then
			slider:Set(number)
		end
		valueBox.Text = format(slider.Value)
	end)

	render(true)
	return self:_register(slider, holder, slider.Name, opts.Tooltip, hit)
end

-------------------------------------------------------------------- Dropdown
function Section:AddDropdown(opts)
	opts = Opts(opts)
	local window = self.Window
	local dropdown = {
		Type = "Dropdown",
		Name = opts.Name or "Dropdown",
		Options = opts.Options or opts.Values or {},
		Multi = opts.Multi == true,
		Flag = opts.Flag,
		Callback = opts.Callback,
		Open = false,
	}
	local maxVisible = opts.MaxVisible or 6

	if dropdown.Multi then
		dropdown.Value = {}
		if type(opts.Default) == "table" then
			for _, option in ipairs(opts.Default) do
				table.insert(dropdown.Value, option)
			end
		elseif opts.Default ~= nil then
			dropdown.Value = { opts.Default }
		end
	else
		dropdown.Value = opts.Default
	end

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(0), Padding(2, 0, 4, 0) })
	Label({
		Size = UDim2.new(1, 0, 0, 24),
		Text = dropdown.Name,
		TextSize = 14,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = 1,
		Parent = holder,
	})
	local box = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 2,
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Corner(8) })
	local boxStroke = Stroke()
	boxStroke.Parent = box
	local valueLabel = Label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -44, 1, 0),
		Text = "",
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = box,
	})
	local setChevron = Chevron(box)

	local listClip = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 3,
		Parent = holder,
	})
	local listBox = Create("Frame", {
		Position = UDim2.fromOffset(1, 5),
		Size = UDim2.new(1, -2, 1, -6),
		Theme = { BackgroundColor3 = "Element" },
		Parent = listClip,
	}, { Corner(8) })
	Stroke().Parent = listBox
	local scroll = Create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Theme = { ScrollBarImageColor3 = "TextMuted" },
		Parent = listBox,
	}, { List(2), Padding(4, 4, 4, 4) })

	local optionButtons = {}

	local function isSelected(option)
		if dropdown.Multi then
			return table.find(dropdown.Value, option) ~= nil
		end
		return dropdown.Value == option
	end

	local function displayText()
		if dropdown.Multi then
			if #dropdown.Value == 0 then
				return "None"
			end
			local parts = {}
			for _, option in ipairs(dropdown.Value) do
				table.insert(parts, tostring(option))
			end
			return table.concat(parts, ", ")
		end
		if dropdown.Value == nil then
			return "None"
		end
		return tostring(dropdown.Value)
	end

	local function renderOptions(instant)
		local theme = RebornUI.Theme
		local time = instant and 0 or 0.18
		for _, entry in ipairs(optionButtons) do
			local selected = isSelected(entry.Option)
			Animate(entry.Label, { TextColor3 = selected and theme.Text or theme.TextDim }, time)
			Animate(entry.Dot, {
				Size = selected and UDim2.fromOffset(6, 6) or UDim2.fromOffset(0, 0),
				BackgroundTransparency = selected and 0 or 1,
			}, time)
		end
		valueLabel.Text = displayText()
	end

	local function openHeight()
		local count = math.max(1, math.min(#dropdown.Options, maxVisible))
		return count * 28 + (count - 1) * 2 + 8 + 6
	end

	function dropdown:SetOpen(open)
		self.Open = open
		Tween(listClip, { Size = UDim2.new(1, 0, 0, open and openHeight() or 0) }, 0.35)
		setChevron(open)
		Tween(boxStroke, { Color = open and RebornUI.Theme.Accent or RebornUI.Theme.Stroke }, 0.2)
	end

	function dropdown:Set(value, silent)
		if self.Multi then
			local list = {}
			if type(value) == "table" then
				for _, option in ipairs(value) do
					if table.find(self.Options, option) and not table.find(list, option) then
						table.insert(list, option)
					end
				end
			elseif value ~= nil then
				list = { value }
			end
			self.Value = list
		else
			self.Value = value
		end
		SetFlag(self)
		renderOptions(false)
		if not silent then
			SafeCall(self.Callback, self.Value)
		end
	end

	function dropdown:Get()
		return self.Value
	end

	local function choose(option)
		if dropdown.Multi then
			local copy = table.clone(dropdown.Value)
			local index = table.find(copy, option)
			if index then
				table.remove(copy, index)
			else
				table.insert(copy, option)
			end
			dropdown:Set(copy)
		else
			dropdown:Set(option)
			dropdown:SetOpen(false)
		end
	end

	local function build()
		for _, entry in ipairs(optionButtons) do
			entry.Button:Destroy()
		end
		optionButtons = {}
		for index, option in ipairs(dropdown.Options) do
			local button = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				LayoutOrder = index,
				Theme = { BackgroundColor3 = "ElementHover" },
				Parent = scroll,
			}, { Corner(6) })
			local optionLabel = Label({
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -34, 1, 0),
				Text = tostring(option),
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Theme = {},
				Parent = button,
			})
			local dot = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				Theme = { BackgroundColor3 = "Accent" },
				Parent = button,
			}, { Round() })
			Connect(window, button.MouseEnter, function()
				Tween(button, { BackgroundTransparency = 0 }, 0.15)
			end)
			Connect(window, button.MouseLeave, function()
				Tween(button, { BackgroundTransparency = 1 }, 0.15)
			end)
			Connect(window, button.Activated, function()
				choose(option)
			end)
			table.insert(optionButtons, { Option = option, Button = button, Label = optionLabel, Dot = dot })
		end
		renderOptions(true)
	end

	function dropdown:Refresh(options, keepSelection)
		self.Options = options or {}
		if keepSelection then
			if self.Multi then
				self:Set(self.Value, true)
			elseif not table.find(self.Options, self.Value) then
				self.Value = nil
				SetFlag(self)
			end
		else
			self.Value = self.Multi and {} or nil
			SetFlag(self)
		end
		build()
		if self.Open then
			self:SetOpen(true)
		end
	end

	Connect(window, box.Activated, function()
		dropdown:SetOpen(not dropdown.Open)
	end)
	Connect(window, box.MouseEnter, function()
		Tween(box, { BackgroundColor3 = RebornUI.Theme.ElementHover }, 0.15)
	end)
	Connect(window, box.MouseLeave, function()
		Tween(box, { BackgroundColor3 = RebornUI.Theme.Element }, 0.15)
	end)
	AddHook(window, function()
		renderOptions(false)
	end)

	build()
	return self:_register(dropdown, holder, dropdown.Name, opts.Tooltip, box)
end

-------------------------------------------------------------------- Button
function Section:AddButton(opts)
	opts = Opts(opts)
	local window = self.Window
	local primary = opts.Style == "Primary"
	local buttonObject = {
		Type = "Button",
		Name = opts.Name or "Button",
		Callback = opts.Callback,
	}

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local button = Create("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0, 34),
		Text = buttonObject.Name,
		TextSize = 13,
		FontFace = GetFont(W_SEMI),
		ClipsDescendants = true,
		Theme = primary and { BackgroundColor3 = "Accent", TextColor3 = "Knob" } or { BackgroundColor3 = "Element", TextColor3 = "Text" },
		Parent = holder,
	}, { Corner(8) })
	local stroke = Stroke(primary and "Accent" or "Stroke")
	stroke.Parent = button
	local scale = Create("UIScale", { Parent = button })

	Connect(window, button.MouseEnter, function()
		if primary then
			Tween(button, { BackgroundTransparency = 0.12 }, 0.15)
		else
			Tween(button, { BackgroundColor3 = RebornUI.Theme.ElementHover }, 0.15)
		end
	end)
	Connect(window, button.MouseLeave, function()
		if primary then
			Tween(button, { BackgroundTransparency = 0 }, 0.15)
		else
			Tween(button, { BackgroundColor3 = RebornUI.Theme.Element }, 0.15)
		end
		Tween(scale, { Scale = 1 }, 0.15)
	end)
	Connect(window, button.MouseButton1Down, function()
		Tween(scale, { Scale = 0.97 }, 0.1)
	end)
	Connect(window, button.MouseButton1Up, function()
		Tween(scale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
	end)
	Connect(window, button.Activated, function()
		Ripple(window, button)
		SafeCall(buttonObject.Callback)
	end)

	function buttonObject:SetText(text)
		self.Name = tostring(text)
		button.Text = self.Name
	end

	function buttonObject:Fire()
		SafeCall(self.Callback)
	end

	return self:_register(buttonObject, holder, buttonObject.Name, opts.Tooltip, button)
end

-------------------------------------------------------------------- Keybind
function Section:AddKeybind(opts)
	opts = Opts(opts)
	local holder, row, label, addons = self:_row(opts.Name or "Keybind", 30)
	Bind(label, "TextColor3", "Text")
	local keybind = BuildKeybind(self.Window, addons, opts, 1)
	return self:_register(keybind, holder, keybind.Name, opts.Tooltip, row)
end

-------------------------------------------------------------------- ColorPicker
function Section:AddColorPicker(opts)
	opts = Opts(opts)
	local holder, row, label, addons = self:_row(opts.Name or "Color", 30)
	Bind(label, "TextColor3", "Text")
	local picker = BuildColorPicker(self.Window, addons, holder, opts, 1, 2)
	Connect(self.Window, row.Activated, function()
		picker:SetOpen(not picker.Open)
	end)
	return self:_register(picker, holder, picker.Name, opts.Tooltip, row)
end

-------------------------------------------------------------------- Input
function Section:AddInput(opts)
	opts = Opts(opts)
	local window = self.Window
	local input = {
		Type = "Input",
		Name = opts.Name or "Input",
		Value = tostring(opts.Default or ""),
		Numeric = opts.Numeric == true,
		Flag = opts.Flag,
		Callback = opts.Callback,
	}
	local finished = opts.Finished ~= false

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	Label({
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, 0, 0, 22),
		Text = input.Name,
		TextSize = 14,
		Parent = holder,
	})
	local box = Create("Frame", {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 34),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Corner(8) })
	local stroke = Stroke()
	stroke.Parent = box
	local textBox = Create("TextBox", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Text = input.Value,
		PlaceholderText = opts.Placeholder or "",
		ClearTextOnFocus = opts.ClearOnFocus == true,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" },
		Parent = box,
	})

	local function sanitize(text)
		if input.Numeric then
			local number = tonumber(text)
			if number == nil then
				return input.Value
			end
			return tostring(number)
		end
		if opts.MaxLength and #text > opts.MaxLength then
			return string.sub(text, 1, opts.MaxLength)
		end
		return text
	end

	function input:Set(text, silent)
		self.Value = sanitize(tostring(text or ""))
		textBox.Text = self.Value
		SetFlag(self)
		if not silent then
			SafeCall(self.Callback, self.Numeric and tonumber(self.Value) or self.Value)
		end
	end

	function input:Get()
		return self.Value
	end

	Connect(window, textBox.Focused, function()
		Tween(stroke, { Color = RebornUI.Theme.Accent }, 0.2)
	end)
	Connect(window, textBox.FocusLost, function(enterPressed)
		Tween(stroke, { Color = RebornUI.Theme.Stroke }, 0.2)
		if finished then
			input.Value = sanitize(textBox.Text)
			textBox.Text = input.Value
			SetFlag(input)
			SafeCall(input.Callback, input.Numeric and tonumber(input.Value) or input.Value, enterPressed)
		end
	end)
	if not finished then
		Connect(window, textBox:GetPropertyChangedSignal("Text"), function()
			input.Value = textBox.Text
			SetFlag(input)
			SafeCall(input.Callback, input.Numeric and tonumber(input.Value) or input.Value)
		end)
	end

	return self:_register(input, holder, input.Name, opts.Tooltip, box)
end

Section.AddTextbox = Section.AddInput

-------------------------------------------------------------------- Label
function Section:AddLabel(opts)
	opts = Opts(opts, "Text")
	local labelObject = { Type = "Label", Name = opts.Text or "" }
	local text = Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Text = labelObject.Name,
		TextSize = 13,
		TextWrapped = true,
		RichText = true,
		LayoutOrder = self:_nextOrder(),
		Theme = { TextColor3 = opts.Color or "TextDim" },
		Parent = self.Body,
	}, nil)
	Padding(5, 0, 5, 0).Parent = text

	function labelObject:Set(value)
		self.Name = tostring(value)
		text.Text = self.Name
	end

	return self:_register(labelObject, text, labelObject.Name, opts.Tooltip)
end

-------------------------------------------------------------------- Paragraph
function Section:AddParagraph(opts)
	opts = Opts(opts, "Title")
	local paragraph = { Type = "Paragraph", Name = opts.Title or "" }
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(3), Padding(5, 0, 5, 0) })
	local titleLabel = Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Text = paragraph.Name,
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextWrapped = true,
		LayoutOrder = 1,
		Parent = holder,
	})
	local contentLabel = Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Text = opts.Content or "",
		FontFace = GetFont(W_REG),
		TextSize = 13,
		TextWrapped = true,
		RichText = true,
		LayoutOrder = 2,
		Theme = { TextColor3 = "TextDim" },
		Parent = holder,
	})

	function paragraph:Set(titleText, contentText)
		if titleText then
			self.Name = tostring(titleText)
			titleLabel.Text = self.Name
		end
		if contentText then
			contentLabel.Text = tostring(contentText)
		end
	end

	return self:_register(paragraph, holder, paragraph.Name .. " " .. (opts.Content or ""), opts.Tooltip)
end

-------------------------------------------------------------------- Divider
function Section:AddDivider(opts)
	opts = Opts(opts, "Text")
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = holder,
	})
	if opts.Text and opts.Text ~= "" then
		local text = Label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = AUTO_X,
			Text = opts.Text,
			TextSize = 11,
			Theme = { TextColor3 = "TextMuted", BackgroundColor3 = "Section" },
			Parent = holder,
		})
		text.BackgroundTransparency = 0
		Padding(0, 8, 0, 8).Parent = text
	end
	local divider = { Type = "Divider", Name = opts.Text or "" }
	return self:_register(divider, holder, divider.Name)
end

-------------------------------------------------------------------- Viewport (3D preview)
function Section:AddViewport(opts)
	opts = Opts(opts)
	local window = self.Window
	local viewportObject = { Type = "Viewport", Name = opts.Name or "Preview" }
	local height = opts.Height or 230

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		LayoutOrder = self:_nextOrder(),
		Theme = { BackgroundColor3 = "Element" },
		Parent = self.Body,
	}, { Corner(8) })
	Create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new(0.4, 0),
		Parent = holder,
	})
	local viewport = Create("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 180),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -1, -1),
		Parent = holder,
	})
	local worldModel = Create("WorldModel", { Parent = viewport })
	local camera = Create("Camera", { FieldOfView = opts.FieldOfView or 35, Parent = viewport })
	viewport.CurrentCamera = camera

	local model
	local angle = 0
	local dragging = false
	local spin = opts.Spin ~= false
	local spinSpeed = opts.SpinSpeed or 0.6
	local center = Vector3.new()

	local function place()
		if model then
			model:PivotTo(CFrame.Angles(0, math.pi + angle, 0))
		end
	end

	function viewportObject:SetModel(source)
		if model then
			model:Destroy()
			model = nil
		end
		if not source then
			return
		end
		local ok, clone = pcall(function()
			local archivable = source.Archivable
			source.Archivable = true
			local copy = source:Clone()
			source.Archivable = archivable
			return copy
		end)
		if not ok or not clone then
			return
		end
		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BaseScript") or descendant:IsA("Sound") or descendant:IsA("ForceField") then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
			end
		end
		if clone:IsA("Model") and not clone.PrimaryPart then
			clone.PrimaryPart = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChildWhichIsA("BasePart", true)
		end
		model = clone
		model.Parent = worldModel
		angle = 0
		place()
		local boxCFrame, boxSize = model:GetBoundingBox()
		center = boxCFrame.Position
		local fov = math.rad(camera.FieldOfView)
		local distance = (math.max(boxSize.Y, boxSize.X) / 2) / math.tan(fov / 2) * (opts.Zoom or 1.25)
		camera.CFrame = CFrame.lookAt(center + Vector3.new(0, boxSize.Y * 0.05, distance), center)
	end

	function viewportObject:Refresh()
		self:SetModel(opts.Model or LocalPlayer.Character)
	end

	function viewportObject:SetSpin(enabled)
		spin = enabled and true or false
	end

	local dragOrigin, angleOrigin
	OnDrag(window, viewport, function(position)
		dragging = true
		dragOrigin = position
		angleOrigin = angle
	end, function(position)
		angle = angleOrigin + (position.X - dragOrigin.X) * 0.012
		place()
	end, function()
		dragging = false
	end)

	Connect(window, RunService.RenderStepped, function(deltaTime)
		if spin and not dragging and model and window.Visible and holder.Visible then
			angle = angle + deltaTime * spinSpeed
			place()
		end
	end)

	if opts.Model then
		viewportObject:SetModel(opts.Model)
	else
		task.spawn(function()
			if not LocalPlayer.Character then
				LocalPlayer.CharacterAdded:Wait()
			end
			if not LocalPlayer:HasAppearanceLoaded() then
				LocalPlayer.CharacterAppearanceLoaded:Wait()
			end
			if holder.Parent then
				viewportObject:SetModel(LocalPlayer.Character)
			end
		end)
		Connect(window, LocalPlayer.CharacterAppearanceLoaded, function(character)
			viewportObject:SetModel(character)
		end)
	end

	return self:_register(viewportObject, holder, viewportObject.Name, opts.Tooltip)
end

--==============================================================================
-- Library-level API
--==============================================================================

function RebornUI:SetTheme(changes)
	for key, value in pairs(changes) do
		self.Theme[key] = value
	end
	for index = #ThemeBindings, 1, -1 do
		local binding = ThemeBindings[index]
		local object = binding[1]
		if object.Parent == nil then
			table.remove(ThemeBindings, index)
		else
			pcall(Tween, object, { [binding[2]] = self.Theme[binding[3]] }, 0.3)
		end
	end
	for _, hook in ipairs(ThemeHooks) do
		pcall(hook[1])
	end
end

function RebornUI:SetAccent(color)
	self:SetTheme({ Accent = color })
end

function RebornUI:Notify(opts)
	local window = self.Windows[#self.Windows]
	if window then
		return window:Notify(opts)
	end
	return nil
end

function RebornUI:GetFlag(flag)
	return self.Flags[flag]
end

function RebornUI:SetFlag(flag, value)
	local object = self.Options[flag]
	if object and object.Set then
		object:Set(value)
	end
end

local function Serialize(value)
	local kind = typeof(value)
	if kind == "Color3" then
		return { __t = "Color3", v = ToHex(value) }
	elseif kind == "EnumItem" then
		return { __t = "Enum", e = tostring(value.EnumType), v = value.Name }
	elseif kind == "table" then
		local out = {}
		for index, item in ipairs(value) do
			out[index] = Serialize(item)
		end
		return out
	end
	return value
end

local function Deserialize(value)
	if type(value) == "table" then
		if value.__t == "Color3" then
			return FromHex(value.v)
		elseif value.__t == "Enum" then
			local ok, result = pcall(function()
				return Enum[value.e][value.v]
			end)
			if ok then
				return result
			end
			return nil
		elseif value.__t == "None" then
			return nil
		end
		local out = {}
		for index, item in ipairs(value) do
			out[index] = Deserialize(item)
		end
		return out
	end
	return value
end

function RebornUI:GetConfig()
	local config = {}
	for flag, object in pairs(self.Options) do
		if object.Type ~= "Button" then
			if object.Value == nil then
				config[flag] = { __t = "None" }
			else
				config[flag] = Serialize(object.Value)
			end
		end
	end
	return config
end

function RebornUI:ExportConfig()
	return HttpService:JSONEncode(self:GetConfig())
end

function RebornUI:LoadConfig(data)
	if type(data) == "string" then
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(data)
		end)
		if not ok or type(decoded) ~= "table" then
			return false, "Invalid config JSON"
		end
		data = decoded
	end
	if type(data) ~= "table" then
		return false, "Config must be a table or JSON string"
	end
	for flag, raw in pairs(data) do
		local object = self.Options[flag]
		if object and object.Set then
			pcall(object.Set, object, Deserialize(raw))
		end
	end
	return true
end

function RebornUI:Destroy()
	for index = #self.Windows, 1, -1 do
		self.Windows[index]:Destroy()
	end
end

return RebornUI

end)()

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
