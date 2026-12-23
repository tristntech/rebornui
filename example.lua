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

	RebornUI v2 - a modern, animated Roblox UI library (Luau)
	https://github.com/tristntech/rebornui

	Two API styles are supported and can be mixed:
	  RebornUI style   Section:AddToggle({ Name = "Fly", Flag = "Fly", Callback = fn })
	  Obsidian style   Groupbox:AddToggle("Fly", { Text = "Fly", Callback = fn })

	Full documentation: docs/DOCUMENTATION.md
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local Teams = game:GetService("Teams")
local ContentProvider = game:GetService("ContentProvider")
local MarketplaceService = game:GetService("MarketplaceService")
local ContextActionService = game:GetService("ContextActionService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

-- Lucide icon names, in the order they appear on assets/icons.png (16 per row, 64px cells)
local ICON_NAMES = {
	"user", "users", "user-round", "user-plus", "user-cog", "user-check", "circle-user", "contact",
	"person-standing", "bot", "ghost", "skull", "crown", "crosshair", "target", "locate-fixed",
	"scan", "focus", "radar", "aperture", "circle-dot", "swords", "sword", "shield", "shield-check",
	"shield-alert", "shield-off", "axe", "hammer", "wrench", "pickaxe", "bomb", "flame", "zap", "eye",
	"eye-off", "glasses", "palette", "paintbrush", "brush", "pipette", "sparkles", "wand-sparkles",
	"sun", "moon", "sun-moon", "lightbulb", "image", "camera", "video", "house", "layout-dashboard",
	"layout-grid", "layout-list", "app-window", "panels-top-left", "grid-3x3", "list", "menu",
	"boxes", "box", "package", "layers", "settings", "settings-2", "sliders-horizontal",
	"sliders-vertical", "toggle-left", "toggle-right", "cog", "gauge", "message-circle",
	"message-square", "messages-square", "send", "mail", "at-sign", "bell", "bell-off", "megaphone",
	"cloud", "cloud-download", "cloud-upload", "database", "server", "hard-drive", "save", "download",
	"upload", "folder", "folder-open", "file", "file-text", "files", "archive", "search", "filter",
	"info", "circle-help", "circle-alert", "triangle-alert", "octagon-alert", "circle-check",
	"circle-x", "check", "x", "plus", "minus", "chevron-up", "chevron-down", "chevron-left",
	"chevron-right", "arrow-up", "arrow-down", "arrow-left", "arrow-right", "move", "maximize",
	"minimize", "expand", "shrink", "refresh-cw", "rotate-cw", "rotate-ccw", "undo", "redo", "power",
	"log-in", "log-out", "lock", "lock-open", "key", "key-round", "fingerprint", "keyboard", "mouse",
	"mouse-pointer", "mouse-pointer-click", "gamepad-2", "joystick", "monitor", "laptop",
	"smartphone", "tablet", "tv", "cpu", "memory-stick", "globe", "map", "map-pin", "compass",
	"navigation", "rocket", "plane", "car", "bike", "ship", "footprints", "mountain", "trees", "star",
	"heart", "thumbs-up", "trophy", "medal", "award", "gem", "coins", "wallet", "shopping-cart",
	"shopping-bag", "gift", "badge-dollar-sign", "dollar-sign", "code", "terminal", "bug", "braces",
	"link", "share-2", "copy", "clipboard", "pencil", "pen-tool", "trash-2", "scissors", "magnet",
	"anchor", "flask-conical", "atom", "dna", "brain", "activity", "heart-pulse", "timer", "clock",
	"calendar", "hourglass", "history", "bookmark", "book", "book-open", "flag", "tag", "hash",
	"music", "volume-2", "volume-x", "mic", "headphones", "play", "pause", "square", "circle",
	"triangle", "diamond", "hexagon", "puzzle", "dices", "dice-5", "club", "spade", "wifi", "signal",
	"battery", "bluetooth", "droplet", "wind", "snowflake", "cloud-rain", "tornado", "leaf", "cat",
	"dog", "hand", "hand-metal", "sparkle", "infinity", "percent", "binary", "list-checks",
	"list-todo", "clipboard-list", "notebook-pen", "sticky-note", "backpack", "store", "building",
	"bone", "biohazard", "radiation", "siren",
}

--==============================================================================
-- Library table
--==============================================================================

local RebornUI = {
	Version = "2.5.0",

	Flags = {},    -- [idx] = current value (every element with an idx/Flag)
	Options = {},  -- [idx] = element object (everything except toggles)
	Toggles = {},  -- [idx] = toggle / checkbox object
	Labels = {},   -- [idx] = label object
	Buttons = {},  -- [idx] = button object
	Windows = {},

	Unloaded = false,
	ForceCheckbox = true, -- toggles are checkboxes; false = switches
	NotifySide = "Right",
	CornerRadius = 12,
	ShowCustomCursor = false,
	ShowToggleFrameInKeybinds = true,

	FontFamily = "rbxasset://fonts/families/BuilderSans.json",
	ShadowImage = "rbxassetid://6014261993",
	ShadowTransparency = 0.78, -- 0 = solid black, 1 = no shadow
	IconSheet = "rbxassetid://137121423191169", -- assets/icons.png on Roblox (set your own id to use a different sheet)
	IconNames = ICON_NAMES,

	Navigation = true,      -- arrow keys / gamepad can drive the menu
	ContextMenus = true,    -- right-click menu on elements
	MaxNotifications = 4,   -- older notifications fold into "+N more"

	Gradients = true,       -- two-tone accent gradients on fills, buttons and the title
	Glow = true,            -- soft accent glow behind the active tab, toggles and focus
	AnimatedBorder = true,  -- slow accent shimmer around the window outline
	UppercaseHeaders = false, -- true = small uppercase groupbox titles
	CollapsibleGroupboxes = false, -- every groupbox can be folded by clicking its header
	StaggerAnimations = true, -- groupboxes fade in one after another when a page opens
	Density = "Comfortable", -- "Compact" puts rows and groupboxes closer together, see SetDensity
	LowEffects = false,     -- true = no snow, glow or animations, see SetLowEffects
	UndoEnabled = true,     -- Ctrl+Z / Ctrl+Y undo and redo changes made in the menu
	SnowAmount = 1,         -- how much snow falls (0.25 = a little, 2 = a lot)
	Effects = { Snow = false, SnowCap = false, Lights = false, ClickBurst = false }, -- seasonal effects, see SetEffects
	ClipboardFunction = nil, -- e.g. setclipboard; used by the colour picker's copy button
	MonoFontFamily = "rbxasset://fonts/families/RobotoMono.json", -- slider and progress numbers
	ColorPresets = { "FFFFFF", "EF4444", "F97316", "EAB308", "22C55E", "06B6D4", "3B82F6", "8B5CF6", "EC4899" },

	Theme = {
		Accent       = Color3.fromRGB(59, 130, 246),
		Background   = Color3.fromRGB(13, 14, 18),
		Sidebar      = Color3.fromRGB(16, 17, 22),
		Section      = Color3.fromRGB(20, 21, 27),
		Element      = Color3.fromRGB(29, 31, 38),
		ElementHover = Color3.fromRGB(38, 40, 49),
		Stroke       = Color3.fromRGB(37, 39, 48),
		Text         = Color3.fromRGB(236, 238, 243),
		TextDim      = Color3.fromRGB(164, 168, 180),
		TextMuted    = Color3.fromRGB(124, 128, 139),
		Knob         = Color3.fromRGB(255, 255, 255),
		Success      = Color3.fromRGB(34, 197, 94),
		Warning      = Color3.fromRGB(234, 179, 8),
		Error        = Color3.fromRGB(239, 68, 68),
	},

	_connections = {},
	_unloadCallbacks = {},
	_all = {},
	_lastCapture = 0,
	_keybindControl = false,
	_themeListeners = {},
	_dense = {},           -- sizes that follow Density, see Dense
	_shines = {},          -- moving light on progress bars: { frame, tween }
	_favorites = {},       -- indexes shown on the Home page, in order
}

-- untyped alias used for dynamic fields (keeps the Luau type checker quiet)
local Lib: any = RebornUI

local ThemeBindings = {}  -- { {instance, property, themeKey} }
local ThemeHooks = {}     -- { {fn, owner} }
local Keybinds = {}       -- every key picker

-- Built-in themes. Missing keys fall back to Default. Add your own with RebornUI:RegisterTheme.
local rgb = Color3.fromRGB
Lib.ThemeName = "Default"
Lib.ThemeOrder = { "Default", "Luxe", "Midnight", "Ocean", "Rose", "Emerald", "Mono", "Light", "Christmas" }
Lib.Themes = {
	Default = table.clone(RebornUI.Theme),
	-- black and champagne gold
	Luxe = {
		Accent = rgb(212, 175, 108), Accent2 = rgb(246, 226, 172), Background = rgb(10, 9, 8),
		Sidebar = rgb(13, 12, 10), Section = rgb(18, 16, 13), Element = rgb(28, 25, 20),
		ElementHover = rgb(38, 34, 27), Stroke = rgb(46, 40, 30), Text = rgb(246, 239, 226),
		TextDim = rgb(175, 163, 142), TextMuted = rgb(133, 124, 107), Knob = rgb(22, 19, 14),
	},
	Midnight = {
		Accent = rgb(139, 92, 246), Background = rgb(10, 10, 16), Sidebar = rgb(13, 13, 21),
		Section = rgb(17, 17, 27), Element = rgb(26, 26, 40), ElementHover = rgb(35, 35, 52),
		Stroke = rgb(36, 36, 54), Text = rgb(237, 236, 248), TextDim = rgb(165, 163, 185),
		TextMuted = rgb(125, 124, 146),
	},
	Ocean = {
		Accent = rgb(14, 165, 233), Background = rgb(9, 16, 24), Sidebar = rgb(11, 20, 30),
		Section = rgb(14, 25, 37), Element = rgb(21, 35, 50), ElementHover = rgb(28, 45, 63),
		Stroke = rgb(30, 46, 64), Text = rgb(230, 240, 248), TextDim = rgb(152, 173, 192),
		TextMuted = rgb(115, 133, 152),
	},
	Rose = {
		Accent = rgb(244, 63, 94), Background = rgb(17, 12, 15), Sidebar = rgb(21, 15, 19),
		Section = rgb(27, 19, 24), Element = rgb(38, 27, 33), ElementHover = rgb(49, 35, 43),
		Stroke = rgb(52, 36, 45), Text = rgb(246, 236, 240), TextDim = rgb(186, 162, 171),
		TextMuted = rgb(144, 124, 132),
	},
	Emerald = {
		Accent = rgb(16, 185, 129), Background = rgb(10, 15, 13), Sidebar = rgb(12, 19, 16),
		Section = rgb(16, 24, 21), Element = rgb(23, 34, 30), ElementHover = rgb(31, 45, 39),
		Stroke = rgb(32, 46, 41), Text = rgb(232, 243, 238), TextDim = rgb(152, 174, 164),
		TextMuted = rgb(114, 134, 125),
	},
	Mono = {
		Accent = rgb(229, 229, 229), Background = rgb(12, 12, 12), Sidebar = rgb(15, 15, 15),
		Section = rgb(20, 20, 20), Element = rgb(30, 30, 30), ElementHover = rgb(40, 40, 40),
		Stroke = rgb(40, 40, 40), Text = rgb(240, 240, 240), TextDim = rgb(167, 167, 167),
		TextMuted = rgb(127, 127, 127), Knob = rgb(18, 18, 18),
	},
	Light = {
		Accent = rgb(37, 99, 235), Background = rgb(244, 245, 248), Sidebar = rgb(236, 238, 242),
		Section = rgb(255, 255, 255), Element = rgb(240, 241, 245), ElementHover = rgb(229, 231, 237),
		Stroke = rgb(222, 225, 232), Text = rgb(20, 22, 28), TextDim = rgb(78, 83, 96),
		TextMuted = rgb(112, 116, 127), Knob = rgb(255, 255, 255),
	},
	-- deep red and candy red, with snow and string lights
	Christmas = {
		Accent = rgb(244, 58, 70), Accent2 = rgb(255, 126, 88), Background = rgb(28, 8, 12),
		Sidebar = rgb(38, 11, 16), Section = rgb(50, 15, 21), Element = rgb(72, 24, 31),
		ElementHover = rgb(92, 33, 41), Stroke = rgb(92, 36, 44), Text = rgb(255, 246, 244),
		TextDim = rgb(217, 174, 174), TextMuted = rgb(167, 120, 123), Success = rgb(52, 199, 110),
		Warning = rgb(245, 196, 81), Error = rgb(255, 122, 112),
		Effects = { Snow = true, SnowCap = true, Lights = true, ClickBurst = true },
		BorderColors = { rgb(230, 48, 62), rgb(250, 250, 250), rgb(46, 175, 98), rgb(245, 196, 81), rgb(230, 48, 62) },
	},
}

-- theme keys that change more than colours; ApplyTheme handles them
local THEME_EXTRAS = { Effects = true, BorderColors = true }

local AUTO_X = Enum.AutomaticSize.X
local AUTO_Y = Enum.AutomaticSize.Y
local AUTO_XY = Enum.AutomaticSize.XY
local W_REG = Enum.FontWeight.Regular
local W_MED = Enum.FontWeight.Medium
local W_SEMI = Enum.FontWeight.SemiBold
local W_BOLD = Enum.FontWeight.Bold
local MB1 = Enum.UserInputType.MouseButton1
local MB2 = Enum.UserInputType.MouseButton2
local MB3 = Enum.UserInputType.MouseButton3
local TOUCH = Enum.UserInputType.Touch
local MOVE = Enum.UserInputType.MouseMovement

--==============================================================================
-- Utilities
--==============================================================================

local function GetFont(weight)
	return Font.new(Lib.FontFamily, weight or W_MED)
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
	object[property] = Lib.Theme[key]
	table.insert(ThemeBindings, { object, property, key })
end

local function AddHook(owner, fn)
	table.insert(ThemeHooks, { fn, owner })
end

local function Create(className: any, props: any, children: any): any
	local object: any = Instance.new(className)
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

local function Tween(object, props, time, style, direction): any
	if Lib.LowEffects then
		time = 0
	end
	local tween = TweenService:Create(
		object,
		TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
end

-- Tween, or set instantly when time == 0
local function Animate(object, props, time, style, direction): any
	if time == 0 or Lib.LowEffects then
		for key, value in pairs(props) do
			object[key] = value
		end
		return nil
	end
	return Tween(object, props, time, style, direction)
end

local function Corner(radius): any
	return Create("UICorner", { CornerRadius = UDim.new(0, radius or 6) })
end

local function Round(): any
	return Create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function Stroke(themeKey, thickness, transparency): any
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

local function List(padding, direction, hAlign, vAlign): any
	return Create("UIListLayout", {
		Padding = UDim.new(0, padding or 0),
		FillDirection = direction or Enum.FillDirection.Vertical,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

-- a size that depends on RebornUI.Density
local function Dense(object, property, comfortable, compact)
	object[property] = Lib.Density == "Compact" and compact or comfortable
	table.insert(Lib._dense, { object, property, comfortable, compact })
	return object
end

local function DenseList(comfortable, compact)
	return Dense(List(comfortable), "Padding", UDim.new(0, comfortable), UDim.new(0, compact))
end

local function Label(props: any): any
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

local function NormalizeImage(icon: any): any
	if type(icon) == "number" then
		return "rbxassetid://" .. tostring(icon)
	end
	if type(icon) == "string" then
		local text: string = tostring(icon)
		if string.match(text, "^%d+$") then
			return "rbxassetid://" .. text
		end
	end
	return icon
end

local function IsClick(input)
	return input.UserInputType == MB1 or input.UserInputType == TOUCH
end

-- AbsolutePosition is measured from the bottom of Roblox's top bar, but our ScreenGuis
-- (IgnoreGuiInset) and the mouse start at the very top of the screen. An invisible probe at
-- 0, 0 of a gui gives the exact difference.
local originProbe: any = nil
local function AddOriginProbe(gui)
	originProbe = Create("Frame", {
		Name = "Origin",
		Size = UDim2.new(),
		BackgroundTransparency = 1,
		Parent = gui,
	})
end

-- where an object is on the whole screen: compare it with PointerPosition, or use it as an
-- offset inside our ScreenGuis
local function ScreenPosition(object)
	if originProbe and originProbe.Parent then
		return object.AbsolutePosition - originProbe.AbsolutePosition
	end
	local inset = GuiService:GetGuiInset()
	return object.AbsolutePosition + inset
end

-- pointer position on the whole screen (top bar included), see ScreenPosition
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
			Lib._beginStep(true)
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
	if Lib.LowEffects then
		return
	end
	local mouse = UserInputService:GetMouseLocation()
	local factor = window:_unscale(1)
	local relative = (mouse - ScreenPosition(button)) * factor
	local size = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * factor * 1.6
	local circle = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(relative.X, relative.Y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 0.92,
		ZIndex = button.ZIndex + 1,
		Theme = { BackgroundColor3 = "Text" },
		Parent = button,
	}, { Round() })
	Tween(circle, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, 0.45)
	task.delay(0.5, function()
		circle:Destroy()
	end)
end

-- Two-bar chevron drawn with frames. Returns setter(open)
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

--==============================================================================
-- Accent gradients and glows
--==============================================================================

local accentGradients = {} -- every UIGradient that shows the accent colours

-- the second gradient colour: the theme's Accent2, or the accent with its hue nudged
local function SecondAccent(theme)
	if typeof(theme.Accent2) == "Color3" then
		return theme.Accent2
	end
	local h, s, v = theme.Accent:ToHSV()
	if s < 0.08 then
		return Color3.fromHSV(h, s, math.clamp(v + (v > 0.5 and -0.18 or 0.18), 0, 1))
	end
	-- the next hue over, so a blue accent runs from blue into indigo
	return Color3.fromHSV((h + 0.055) % 1, math.clamp(s * 0.92, 0, 1), math.clamp(v * 1.06, 0, 1))
end

local function AccentSequence()
	local theme = Lib.Theme
	if Lib.Gradients == false then
		return ColorSequence.new(theme.Accent)
	end
	return ColorSequence.new(theme.Accent, SecondAccent(theme))
end

-- the window border can have its own colours (a theme's BorderColors)
local function BorderSequence()
	local colors = Lib.BorderColors
	if type(colors) ~= "table" or #colors < 2 then
		return nil
	end
	local points = {}
	for index, color in ipairs(colors) do
		table.insert(points, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(points)
end

local function RefreshGradients()
	local sequence = AccentSequence()
	local border = BorderSequence()
	for index = #accentGradients, 1, -1 do
		local gradient = accentGradients[index]
		if gradient.Parent == nil then
			table.remove(accentGradients, index)
		else
			gradient.Color = (gradient.Name == "BorderGradient" and border) or sequence
		end
	end
end

-- a UIGradient in the accent colours (the object's own colour should be white)
local function AccentGradient(object, rotation)
	local gradient = Create("UIGradient", { Color = AccentSequence(), Rotation = rotation or 0, Parent = object })
	table.insert(accentGradients, gradient)
	return gradient
end

-- fills a frame with the accent gradient
local function AccentFill(frame, rotation): any
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	return AccentGradient(frame, rotation)
end

-- A filled button whose text sits on a label above a gradient fill (a UIGradient on the
-- button itself would tint its text too). Returns the fill.
local function GradientButton(button, radius)
	local pad = button:FindFirstChildOfClass("UIPadding")
	local left, right, top, bottom = 0, 0, 0, 0
	if pad then
		left, right = pad.PaddingLeft.Offset, pad.PaddingRight.Offset
		top, bottom = pad.PaddingTop.Offset, pad.PaddingBottom.Offset
	end
	local fill = Create("Frame", {
		Name = "Fill",
		Position = UDim2.fromOffset(-left, -top),
		Size = UDim2.new(1, left + right, 1, top + bottom),
		ZIndex = 1,
		Parent = button,
	}, { Corner(radius or 8) })
	AccentFill(fill, 0)
	local text = Create("TextLabel", {
		Name = "Label",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = button.Text,
		FontFace = button.FontFace,
		TextSize = button.TextSize,
		TextColor3 = button.TextColor3,
		TextTruncate = button.TextTruncate,
		ZIndex = 3,
		Parent = button,
	})
	button.BackgroundTransparency = 1
	button.TextTransparency = 1
	for _, property in ipairs({ "Text", "TextColor3", "FontFace", "TextSize" }) do
		button:GetPropertyChangedSignal(property):Connect(function()
			text[property] = button[property]
		end)
	end
	return fill
end

local function GetPing()
	local stats: any = Stats
	local ok, value = pcall(function()
		return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(value) == "number" then
		return value
	end
	local ok2, network = pcall(function()
		return LocalPlayer:GetNetworkPing()
	end)
	if ok2 and type(network) == "number" then
		return network * 2000
	end
	return nil
end

-- A soft halo that follows its parent's rounded shape: a few rounded layers, each a
-- little bigger and fainter. radius = the parent's corner radius (nil = pill / circle).
-- Starts hidden; show it with SetHalo(halo, GlowAmount(true), time).
local haloLayers = setmetatable({}, { __mode = "k" })
local HALO_WEIGHTS = { 0.5, 0.32, 0.2, 0.11 }

local function MakeHalo(parent, spread, zIndex, radius, themeKey, offsetY)
	local holder = Create("Frame", {
		Name = "Glow",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, offsetY or 0),
		BackgroundTransparency = 1,
		ZIndex = zIndex or 1,
		Parent = parent,
	})
	local layers = {}
	for index, weight in ipairs(HALO_WEIGHTS) do
		local grow = spread * index / #HALO_WEIGHTS
		local layer = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, grow * 2, 1, grow * 2),
			BackgroundTransparency = 1,
			ZIndex = zIndex or 1,
			Parent = holder,
		}, { radius and Corner(radius + grow) or Round() })
		if themeKey then
			Bind(layer, "BackgroundColor3", themeKey)
		else
			layer.BackgroundColor3 = Color3.new(0, 0, 0)
		end
		table.insert(layers, { layer, weight })
	end
	haloLayers[holder] = layers
	return holder
end

-- level works like a transparency: 1 = hidden, lower = stronger
local function SetHalo(halo, level, time, style)
	local strength = 1 - math.clamp(level, 0, 1)
	for _, entry in ipairs(haloLayers[halo] or {}) do
		Animate(entry[1], { BackgroundTransparency = 1 - strength * entry[2] }, time or 0, style)
	end
end

local function MakeGlow(parent, spread, zIndex, radius)
	return MakeHalo(parent, spread, zIndex, radius, "Accent")
end

local function GlowAmount(on, strength)
	if not on or Lib.Glow == false or Lib.LowEffects then
		return 1
	end
	return strength or 0.6
end

-- fixed-width digits (slider values, progress numbers)
local function MonoFont(weight)
	return Font.new(Lib.MonoFontFamily or "rbxasset://fonts/families/RobotoMono.json", weight or W_MED)
end

-- the small value bubble above a slider knob while it is dragged. Returns label, setShown(bool)
local function MakeBubble(knob)
	local bubble = Create("Frame", {
		Name = "Bubble",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Element" },
		Parent = knob,
	}, { Corner(6), Padding(0, 7, 0, 7) })
	local stroke = Stroke("Stroke", 1, 1)
	stroke.Parent = bubble
	local scale = Create("UIScale", { Scale = 0.8, Parent = bubble })
	local label = Label({
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = AUTO_X,
		Text = "",
		FontFace = MonoFont(W_SEMI),
		TextSize = 11,
		TextTransparency = 1,
		ZIndex = 7,
		Parent = bubble,
	})
	local shown = false
	local function setShown(value)
		value = value and true or false
		if value == shown then
			return
		end
		shown = value
		Tween(bubble, { BackgroundTransparency = value and 0 or 1 }, 0.15)
		Tween(stroke, { Transparency = value and 0 or 1 }, 0.15)
		Tween(label, { TextTransparency = value and 0 or 1 }, 0.15)
		Tween(scale, { Scale = value and 1 or 0.8 }, 0.22, Enum.EasingStyle.Back)
	end
	return label, setShown
end

-- the value of a slider as a box you can type in; it lights up under the mouse
local function ValueBox(window, holder, object)
	local box = Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 7, 0, 0),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = MonoFont(),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
		Parent = holder,
	}, { Corner(6), Padding(0, 7, 0, 7) })
	local stroke = Stroke("Accent", 1, 1)
	stroke.Parent = box
	local hovered = false
	local function render()
		local focused = box:IsFocused()
		Tween(box, { BackgroundTransparency = (focused or (hovered and not object.Disabled)) and 0 or 1 }, 0.15)
		Tween(stroke, { Transparency = focused and 0 or 1 }, 0.15)
	end
	Connect(window, holder.MouseEnter, function()
		hovered = true
		render()
	end)
	Connect(window, holder.MouseLeave, function()
		hovered = false
		render()
	end)
	Connect(window, box.Focused, function()
		task.defer(render)
	end)
	Connect(window, box.FocusLost, function()
		task.defer(render)
	end)
	window:_attachTooltip(box, function()
		return not object.Disabled and not box:IsFocused() and "Click to type a value" or nil
	end)
	return box
end

-- tick dots along a slider track: Ticks = true (one per step, up to 20) or a number of gaps
local function AddTicks(track, ticks, steps)
	local count = 0
	if ticks == true then
		count = steps <= 20 and math.floor(steps + 0.5) or 10
	elseif type(ticks) == "number" then
		count = math.floor(ticks)
	end
	for index = 1, count - 1 do
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(index / count, 0.5),
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 0.45,
			ZIndex = 2,
			Theme = { BackgroundColor3 = "Text" },
			Parent = track,
		}, { Round() })
	end
end

--==============================================================================
-- Icons (Lucide spritesheet)
--==============================================================================

local ICON_INDEX = {}
for index, name in ipairs(ICON_NAMES) do
	ICON_INDEX[name] = index - 1
end

local SHEET_CELL = 64
local SHEET_SIZE = 1024
local sheetCache = {}   -- [IconSheet] = { Image = content, Scale = number }
local sheetWatched = {} -- [content] = true once a preload was started
local sheetFailed = {}  -- [content] = true when it failed to load
local iconFallbacks = {} -- { { imageLabel, ring, content } }

-- Works out which content id to use for Lib.IconSheet. A Decal id can't be shown
-- in an ImageLabel, so for decals the asset thumbnail is used instead (lower res).
local function ResolveSheet(): any
	local sheet = Lib.IconSheet
	if sheet == nil or sheet == "" then
		return nil
	end
	local cached = sheetCache[sheet]
	if cached then
		return cached
	end
	local image = NormalizeImage(sheet)
	local info = { Image = image, Scale = 1 }
	local id = tonumber(string.match(tostring(image), "^rbxassetid://(%d+)$"))
	if id then
		local market: any = MarketplaceService
		local ok, product = pcall(function()
			return market:GetProductInfoAsync(id, Enum.InfoType.Asset)
		end)
		if not ok then
			ok, product = pcall(function()
				return market:GetProductInfo(id, Enum.InfoType.Asset)
			end)
		end
		if ok and type(product) == "table" and product.AssetTypeId == 13 then
			info.Image = "rbxthumb://type=Asset&id=" .. tostring(id) .. "&w=420&h=420"
			info.Scale = 420 / SHEET_SIZE
			warn("[RebornUI] IconSheet " .. tostring(id) .. " is a Decal id, so a low-resolution thumbnail is used."
				.. " Set RebornUI.IconSheet to the Image id for sharp icons (see README -> Icons).")
		end
	end
	sheetCache[sheet] = info
	return info
end

-- Preloads the sheet once; if it fails, every sheet icon turns into a ring.
local function WatchSheet(content)
	if sheetWatched[content] then
		return
	end
	sheetWatched[content] = true
	task.spawn(function()
		local failed = false
		pcall(function()
			ContentProvider:PreloadAsync({ content }, function(_, status)
				if status == Enum.AssetFetchStatus.Failure then
					failed = true
				end
			end)
		end)
		if not failed then
			return
		end
		sheetFailed[content] = true
		warn("[RebornUI] The icon sheet (" .. tostring(content) .. ") failed to load, so rings are shown instead."
			.. " Make sure RebornUI.IconSheet is an Image id you can use (see README -> Icons).")
		for _, entry in ipairs(iconFallbacks) do
			if entry[3] == content and entry[1].Parent then
				entry[1].Visible = false
				entry[2].Visible = true
			end
		end
	end)
end

-- Returns image, rectOffset, rectSize  (or nil when the icon can't be shown)
local function ResolveIcon(icon: any): (any, any, any)
	if type(icon) == "number" then
		return "rbxassetid://" .. tostring(icon), nil, nil
	end
	if type(icon) ~= "string" or icon == "" then
		return nil, nil, nil
	end
	local text: string = tostring(icon)
	if string.match(text, "^%d+$") then
		return "rbxassetid://" .. text, nil, nil
	end
	if string.find(text, "://", 1, true) then
		return text, nil, nil
	end
	local index = ICON_INDEX[string.lower(text)]
	if index == nil then
		return nil, nil, nil
	end
	local sheet = ResolveSheet()
	if sheet == nil or sheetFailed[sheet.Image] then
		return nil, nil, nil
	end
	local cell = SHEET_CELL * sheet.Scale
	return sheet.Image,
		Vector2.new((index % 16) * cell, math.floor(index / 16) * cell),
		Vector2.new(cell, cell)
end

-- Creates an icon (or a ring when the icon isn't available). Returns holder, setColor(color, time)
local function MakeIcon(parent, icon, size, ringSize, ringThickness)
	local holder = Create("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	local image, rectOffset, rectSize = ResolveIcon(icon)
	if image then
		local imageLabel = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = image,
			Parent = holder,
		})
		if not rectOffset then
			return holder, function(color, time)
				Animate(imageLabel, { ImageColor3 = color }, time or 0)
			end
		end
		imageLabel.ImageRectOffset = rectOffset
		imageLabel.ImageRectSize = rectSize
		-- hidden ring, shown if the sheet fails to load
		local ring, ringStroke = Ring(holder, ringSize or math.floor(size * 0.7), nil, ringThickness or 1.6)
		ring.Visible = false
		if #iconFallbacks > 300 then
			for index = #iconFallbacks, 1, -1 do
				if iconFallbacks[index][1].Parent == nil then
					table.remove(iconFallbacks, index)
				end
			end
		end
		table.insert(iconFallbacks, { imageLabel, ring, image })
		WatchSheet(image)
		return holder, function(color, time)
			Animate(imageLabel, { ImageColor3 = color }, time or 0)
			Animate(ringStroke, { Color = color }, time or 0)
		end
	end
	local _, stroke = Ring(holder, ringSize or math.floor(size * 0.7), nil, ringThickness or 1.6)
	return holder, function(color, time)
		Animate(stroke, { Color = color }, time or 0)
	end
end

--==============================================================================
-- Keys
--==============================================================================

local KEYCODES = {}
for _, item in ipairs(Enum.KeyCode:GetEnumItems()) do
	KEYCODES[item.Name] = item
end

local MOUSE_NAMES = {
	MB1 = MB1, MB2 = MB2, MB3 = MB3,
	MouseButton1 = MB1, MouseButton2 = MB2, MouseButton3 = MB3,
}

local SHORT_NAMES = {
	LeftShift = "LShift", RightShift = "RShift",
	LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt",
	Return = "Enter", Escape = "Esc", Backquote = "`",
	CapsLock = "Caps", PageUp = "PgUp", PageDown = "PgDn",
}

-- Accepts an EnumItem, "Q", "RightShift", "MB2", "MouseButton2", "None" or nil
local function ParseKey(key)
	if key == nil or key == "None" or key == "" then
		return nil
	end
	if typeof(key) == "EnumItem" then
		return key
	end
	if type(key) == "string" then
		return MOUSE_NAMES[key] or KEYCODES[key]
	end
	return nil
end

-- Canonical string value stored in .Value ("None", "MB2", "Q", ...)
local function KeyString(key)
	if key == nil then
		return "None"
	end
	if key == MB1 then
		return "MB1"
	elseif key == MB2 then
		return "MB2"
	elseif key == MB3 then
		return "MB3"
	end
	return key.Name
end

local function KeyLabel(key)
	local text = KeyString(key)
	return SHORT_NAMES[text] or text
end

--==============================================================================
-- Undo history
--==============================================================================

-- Everything that changes between two clicks (or key presses) is one step, so a slider
-- drag, a loaded config or a theme goes back in one go.
local History: any = {
	Undo = {}, Redo = {},
	Gesture = 0, Started = -1, Time = -1, Held = false, Busy = false,
	Kinds = {
		Toggle = true, Slider = true, RangeSlider = true, Dropdown = true,
		Input = true, ColorPicker = true, KeyPicker = true, Segmented = true,
	},
}

function History.Begin(held)
	local now = os.clock()
	-- a click reaches us through several signals; only the first one starts a step
	if now - History.Started > 0.01 then
		History.Started = now
		History.Gesture = History.Gesture + 1
	end
	History.Time = now
	History.Held = held == true or History.Held
end

Lib._beginStep = History.Begin -- OnDrag is defined above this

-- later changes go into a new step
function History.Cut()
	History.Gesture = History.Gesture + 1
end

function History.Snapshot(object)
	local value = object.Value
	return {
		Value = type(value) == "table" and table.clone(value) or value,
		Transparency = object.Transparency,
		Mode = object.Mode,
	}
end

function History.Same(a, b)
	if a.Transparency ~= b.Transparency or a.Mode ~= b.Mode then
		return false
	end
	local x, y = a.Value, b.Value
	if type(x) == "table" and type(y) == "table" then
		for key, value in pairs(x) do
			if y[key] ~= value then
				return false
			end
		end
		for key, value in pairs(y) do
			if x[key] ~= value then
				return false
			end
		end
		return true
	end
	if typeof(x) == "Color3" and typeof(y) == "Color3" then
		return ToHex(x) == ToHex(y)
	end
	return x == y
end

-- puts a snapshot back on an element
function History.Apply(object, snapshot)
	local value = snapshot.Value
	if type(value) == "table" then
		value = table.clone(value)
	end
	if object.Type == "ColorPicker" then
		object:SetValueRGB(value, snapshot.Transparency)
	elseif object.Type == "KeyPicker" then
		object:SetValue({ value, snapshot.Mode })
	else
		object:SetValue(value)
	end
end

-- remembers the value an element had before a change made in the open menu
function History.Track(object)
	if object._mirrorOf or not History.Kinds[object.Type] then
		return
	end
	local before = object._snapshot
	local now = History.Snapshot(object)
	object._snapshot = now
	if before == nil or History.Busy or Lib.UndoEnabled == false or object.NoUndo or History.Same(before, now) then
		return
	end
	local clock = os.clock()
	local open = false
	for _, window in ipairs(Lib.Windows) do
		open = open or window.Visible
	end
	-- changes scripts make on their own are left out
	if not open or not (History.Held or clock - History.Time < 0.5) then
		return
	end
	local last = History.Undo[#History.Undo]
	local typing = last and object.Type == "Input" and #last.Items == 1
		and last.Items[1].Object == object and clock - last.Time < 1.5
	if last and (last.Gesture == History.Gesture or typing) then
		last.Time = clock
		last.Gesture = History.Gesture
		for _, item in ipairs(last.Items) do
			if item.Object == object then
				return
			end
		end
	else
		last = { Items = {}, Time = clock, Gesture = History.Gesture }
		table.insert(History.Undo, last)
		if #History.Undo > 60 then
			table.remove(History.Undo, 1)
		end
	end
	table.insert(last.Items, { Object = object, Before = before })
	History.Redo = {}
end

-- Ctrl+Z and friends must not also press a keybind that sits on Z or Y
function History.IsShortcut(input)
	if Lib.UndoEnabled == false or (input.KeyCode ~= Enum.KeyCode.Z and input.KeyCode ~= Enum.KeyCode.Y) then
		return false
	end
	if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
		return false
	end
	for _, window in ipairs(Lib.Windows) do
		if window.Visible then
			return true
		end
	end
	return false
end

-- moves one step from one list to the other. Returns the elements it changed
function History.Step(from, to)
	local items
	repeat
		local step = table.remove(from)
		if not step then
			return nil
		end
		items = {}
		for _, item in ipairs(step.Items) do
			if not item.Object._destroyed then
				-- theme presets first, their colours after them
				table.insert(items, item.Object._loadFirst and 1 or #items + 1, item)
			end
		end
	until #items > 0
	local back = {}
	for _, item in ipairs(items) do
		table.insert(back, { Object = item.Object, Before = History.Snapshot(item.Object) })
	end
	History.Busy = true
	for _, item in ipairs(items) do
		if not History.Same(History.Snapshot(item.Object), item.Before) then
			pcall(History.Apply, item.Object, item.Before)
		end
	end
	History.Busy = false
	table.insert(to, { Items = back, Time = -1, Gesture = -1 })
	return items
end

--==============================================================================
-- Element base
--==============================================================================

local Element: any = {}
Element.__index = Element

local function SyncFlag(object)
	if object.Idx then
		Lib.Flags[object.Idx] = object.Value
	end
	History.Track(object)
	-- copies on the Home page follow the real element
	for _, mirror in ipairs(object._mirrors or {}) do
		if mirror.Min ~= nil and mirror.Max ~= nil then
			mirror.Min, mirror.Max = object.Min, object.Max
		end
		local snapshot = History.Snapshot(object)
		if not History.Same(History.Snapshot(mirror), snapshot) then
			History.Apply(mirror, snapshot)
		end
	end
	if object.Type == "Toggle" and object._window then
		object._window:_touch()
	end
end

local function NewElement(kind, idx, opts)
	local text = opts.Text or opts.Name or opts.Title
	local object: any = setmetatable({
		Type = kind,
		Text = text or kind,
		Name = text or kind,
		Idx = idx or opts.Flag or opts.Idx,
		Callback = opts.Callback or opts.Func,
		Disabled = opts.Disabled == true,
		Visible = opts.Visible ~= false,
		Hidden = opts.Visible == false,
		Risky = opts.Risky == true,
		Tooltip = opts.Tooltip,
		DisabledTooltip = opts.DisabledTooltip,
		Description = opts.Description,
		Help = opts.Help,
		NoContextMenu = opts.ContextMenu == false,
		NoUndo = opts.Undo == false,
		_opts = opts,
		_mirrorOf = opts._mirrorOf,
		_changed = {},
	}, Element)
	object.Flag = object.Idx
	return object
end

local function RegisterIdx(object, registry)
	local idx = object.Idx
	if not idx then
		return
	end
	Lib[registry][idx] = object
	Lib._all[idx] = object
	Lib.Flags[idx] = object.Value
	-- a favourite that was waiting for its element
	if table.find(Lib._favorites, idx) then
		for _, window in ipairs(Lib.Windows) do
			window:_touch()
		end
	end
end

function Element:_emit(value)
	SafeCall(self.Callback, value)
	for _, fn in ipairs(self._changed) do
		SafeCall(fn, value)
	end
end

function Element:OnChanged(fn)
	table.insert(self._changed, fn)
	return self
end

function Element:SetVisible(visible)
	self.Visible = visible and true or false
	self.Hidden = not self.Visible
	if self._frame then
		self._frame.Visible = self.Visible
	end
	return self
end

function Element:SetDisabled(disabled)
	self.Disabled = disabled and true or false
	if self._render then
		self._render(false)
	end
	for _, mirror in ipairs(self._mirrors or {}) do
		mirror:SetDisabled(disabled)
	end
	return self
end

function Element:SetText(text)
	self.Text = tostring(text)
	self.Name = self.Text
	if self._setText then
		self._setText(self.Text)
	end
	return self
end

-- changes the grey line under the label (only for elements created with a Description)
function Element:SetDescription(text)
	self.Description = text
	if self._descLabel then
		self._descLabel.Text = tostring(text or "")
	end
	return self
end

function Element:Set(...)
	return self:SetValue(...)
end

function Element:Get()
	return self.Value
end

function Element:Destroy()
	self._destroyed = true
	local idx = self.Idx
	if idx then
		Lib.Options[idx] = nil
		Lib.Toggles[idx] = nil
		Lib.Labels[idx] = nil
		Lib.Buttons[idx] = nil
		Lib._all[idx] = nil
		Lib.Flags[idx] = nil
	end
	for index, keybind in ipairs(Keybinds) do
		if keybind == self then
			table.remove(Keybinds, index)
			break
		end
	end
	for index, entry in ipairs(self._entries or {}) do
		if entry.Object == self then
			table.remove(self._entries, index)
			break
		end
	end
	if self._frame then
		self._frame:Destroy()
	end
	for _, window in ipairs(Lib.Windows) do
		window:_touch()
	end
end

-- (idx, opts) | (opts) | ("Text")
local function ParseArgs(a, b)
	if type(a) == "table" then
		return nil, a
	end
	if type(b) == "table" then
		return a, b
	end
	if a ~= nil then
		return nil, { Text = tostring(a) }
	end
	return nil, {}
end

-- Name-only options: ("Name") | ({ Name = ... }) | ("Name", "icon")
local function NameOpts(a, b)
	if type(a) == "table" then
		return a
	end
	return { Name = a, Icon = b }
end

--==============================================================================
-- Global input (keybinds) and the keybind list
--==============================================================================

local inputHooked = false
local activePopup = nil
local activePopupClose = nil   -- when set, called instead of destroying the popup
local activePopupAnchors = nil -- clicks on these don't close it (they toggle it themselves)

local function ClosePopup()
	if activePopup then
		local popup, onClose = activePopup, activePopupClose
		activePopup, activePopupClose, activePopupAnchors = nil, nil, nil
		if onClose then
			onClose()
		else
			popup:Destroy()
		end
	end
end

-- a popup that closes itself (onClose) stops being the open popup
local function ForgetPopup(popup)
	if activePopup == popup then
		activePopup, activePopupClose, activePopupAnchors = nil, nil, nil
	end
end

-- is object (and every parent up to root) visible?
local function ShownIn(object, root)
	local current = object
	while current and current ~= root do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		current = current.Parent
	end
	return current == root
end

-- false once an anchor hides, scrolls out of its page, or its window closes
local function AnchorVisible(window, anchor)
	if not window.Visible or not anchor.Parent or not ShownIn(anchor, window._gui) then
		return false
	end
	local scroll = anchor:FindFirstAncestorWhichIsA("ScrollingFrame")
	if scroll then
		local top = scroll.AbsolutePosition.Y
		local y = anchor.AbsolutePosition.Y
		if y + anchor.AbsoluteSize.Y < top or y > top + scroll.AbsoluteSize.Y then
			return false
		end
	end
	return true
end

-- the soft drop shadow under floating cards
local function PopupShadow(parent)
	return Create("ImageLabel", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 5),
		Size = UDim2.new(1, 34, 1, 34),
		BackgroundTransparency = 1,
		Image = Lib.ShadowImage,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		SliceScale = 0.36,
		ZIndex = 1,
		Parent = parent,
	})
end

local function RefreshKeybindList()
	for _, window in ipairs(Lib.Windows) do
		window:_touch() -- the Home page lists keybinds too
	end
	local frame = Lib.KeybindFrame
	if not frame or not frame.Parent then
		return
	end
	local list = frame:FindFirstChild("List")
	if not list then
		return
	end
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local theme = Lib.Theme
	local order = 0
	for _, keybind in ipairs(Keybinds) do
		if not keybind.NoUI and keybind._key ~= nil then
			order = order + 1
			local active = keybind:GetState()
			local row = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundTransparency = 1,
				LayoutOrder = order,
				Parent = list,
			})
			Label({
				Size = UDim2.new(1, -60, 1, 0),
				Text = keybind.Text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = active and theme.Text or theme.TextDim,
				Theme = {},
				Parent = row,
			})
			Label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, 60, 1, 0),
				Text = "[" .. KeyLabel(keybind._key) .. "]",
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = active and theme.Accent or theme.TextMuted,
				Theme = {},
				Parent = row,
			})
		end
	end
	local empty = list:FindFirstChild("Empty")
	if empty then
		empty.Visible = order == 0
	end
end

local function HookInput()
	if inputHooked then
		return
	end
	inputHooked = true

	Connect(Lib, UserInputService.InputBegan, function(input)
		History.Begin(IsClick(input))
		if input.UserInputType == MB1 or input.UserInputType == TOUCH then
			if activePopup then
				local position = PointerPosition(input)
				local function inside(object)
					local topLeft = ScreenPosition(object)
					local bottomRight = topLeft + object.AbsoluteSize
					return position.X >= topLeft.X and position.Y >= topLeft.Y and position.X <= bottomRight.X and position.Y <= bottomRight.Y
				end
				local keep = inside(activePopup)
				for _, anchor in ipairs(activePopupAnchors or {}) do
					if anchor.Parent and inside(anchor) then
						keep = true
					end
				end
				if not keep then
					ClosePopup()
				end
			end
		end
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
		if History.IsShortcut(input) then
			return
		end
		for _, keybind in ipairs(Keybinds) do
			if keybind:_matches(input) then
				keybind:_press()
			end
		end
	end)

	Connect(Lib, UserInputService.InputEnded, function(input)
		History.Time = os.clock()
		if IsClick(input) then
			History.Held = false
		end
		for _, keybind in ipairs(Keybinds) do
			if keybind:_matches(input) then
				keybind:_release()
			end
		end
	end)
end

-- shows a popup that stays alive: onClose hides it when the user clicks elsewhere
local function OpenPopup(popup, onClose, anchors)
	HookInput()
	ClosePopup()
	activePopup = popup
	activePopupClose = onClose
	activePopupAnchors = anchors
end

--==============================================================================
-- Key picker (used by toggles, labels and Section:AddKeybind)
--==============================================================================

local KEY_MODES = { "Toggle", "Hold", "Always", "Press" }

local function BuildKeyPicker(window, parent, idx, opts, layoutOrder, owner, syncDefault)
	local picker: any = NewElement("KeyPicker", idx, opts)
	picker.Text = opts.Text or opts.Name or (owner and owner.Text) or "Keybind"
	picker.Name = picker.Text
	picker.Mode = table.find(KEY_MODES, opts.Mode) and opts.Mode or "Toggle"
	picker.Toggled = false
	picker.NoUI = opts.NoUI == true
	picker.ChangedCallback = opts.ChangedCallback
	picker.Listening = false
	picker.SyncToggleState = opts.SyncToggleState
	if picker.SyncToggleState == nil then
		picker.SyncToggleState = syncDefault == true
	end
	picker._key = ParseKey(opts.Default)
	picker.Value = KeyString(picker._key)
	picker._owner = owner
	picker._window = window
	picker._held = false
	picker._clicks = {}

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
		Create("UISizeConstraint", { MinSize = Vector2.new(34, 0) }),
	})
	local stroke = Stroke()
	stroke.Parent = button
	picker._button = button
	-- shown instead of a text while no key is set
	local emptyIcon, setEmptyColor = MakeIcon(button, "keyboard", 14, 9, 1.5)
	emptyIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	emptyIcon.Position = UDim2.fromScale(0.5, 0.5)
	window:_attachTooltip(button, function()
		if picker.Listening then
			return "Press a key, or Backspace to clear"
		end
		return picker._key == nil and "Click to set a key" or nil
	end)

	function picker._render()
		local theme = Lib.Theme
		local empty = picker._key == nil and not picker.Listening
		button.Text = picker.Listening and "..." or (empty and "" or KeyLabel(picker._key))
		emptyIcon.Visible = empty
		local color = picker.Listening and theme.Accent or theme.TextDim
		if picker.Disabled then
			color = theme.TextMuted
		end
		Tween(button, { TextColor3 = color }, 0.15)
		setEmptyColor(color, 0.15)
		Tween(stroke, { Color = picker.Listening and theme.Accent or theme.Stroke }, 0.15)
	end

	function picker:GetState()
		if self.Mode == "Always" then
			return true
		elseif self.Mode == "Hold" then
			return self._held
		elseif self.Mode == "Press" then
			return false
		end
		return self.Toggled
	end

	function picker:SetMode(mode)
		if table.find(KEY_MODES, mode) then
			self.Mode = mode
			self.Toggled = false
			self._held = false
			History.Track(self)
			if self._mirrorOf and self._mirrorOf.Mode ~= mode then
				self._mirrorOf:SetMode(mode)
			end
			for _, mirror in ipairs(self._mirrors or {}) do
				if mirror.Mode ~= mode then
					mirror:SetMode(mode)
				end
			end
			RefreshKeybindList()
		end
		return self
	end

	-- SetValue("Q") | SetValue(Enum.KeyCode.Q) | SetValue({ "MB2", "Hold" })
	function picker:SetValue(data)
		local keyValue = data
		if type(data) == "table" then
			keyValue = data[1]
			if data[2] then
				self:SetMode(data[2])
			end
		end
		self._key = ParseKey(keyValue)
		self.Value = KeyString(self._key)
		SyncFlag(self)
		self:_render()
		SafeCall(self.ChangedCallback, self._key)
		for _, fn in ipairs(self._changed) do
			SafeCall(fn, self.Value)
		end
		RefreshKeybindList()
		return self
	end

	function picker:OnClick(fn)
		table.insert(self._clicks, fn)
		return self
	end

	function picker:_capture(input)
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
		elseif input.UserInputType == MB2 or input.UserInputType == MB3 then
			key = input.UserInputType
		else
			return false
		end
		self.Listening = false
		Lib._lastCapture = os.clock()
		self:SetValue(key)
		return true
	end

	function picker:_matches(input)
		local key = self._key
		if key == nil or self.Listening or self.Disabled or self._mirrorOf then
			return false
		end
		if key.EnumType == Enum.KeyCode then
			return input.KeyCode == key
		end
		return input.UserInputType == key
	end

	function picker:_press()
		local sync = self._owner and self.SyncToggleState
		if self.Mode == "Toggle" then
			if sync then
				self._owner:SetValue(not self._owner.Value)
				self.Toggled = self._owner.Value
			else
				self.Toggled = not self.Toggled
			end
			SafeCall(self.Callback, self.Toggled)
			for _, fn in ipairs(self._clicks) do
				SafeCall(fn, self.Toggled)
			end
		elseif self.Mode == "Hold" then
			self._held = true
			if sync then
				self._owner:SetValue(true)
			end
			SafeCall(self.Callback, true)
		elseif self.Mode == "Press" then
			SafeCall(self.Callback, true)
			for _, fn in ipairs(self._clicks) do
				SafeCall(fn, true)
			end
		end
		RefreshKeybindList()
	end

	function picker:_release()
		if self.Mode == "Hold" and self._held then
			self._held = false
			if self._owner and self.SyncToggleState then
				self._owner:SetValue(false)
			end
			SafeCall(self.Callback, false)
			RefreshKeybindList()
		end
	end

	local function openModeMenu()
		ClosePopup()
		local gui = window._gui
		local factor = window._scale.Scale
		local corner = ScreenPosition(button)
		local popup = Create("Frame", {
			Position = UDim2.fromOffset(corner.X, corner.Y + button.AbsoluteSize.Y + 4),
			Size = UDim2.fromOffset(96, 0),
			AutomaticSize = AUTO_Y,
			ZIndex = 300,
			Theme = { BackgroundColor3 = "Section" },
			Parent = gui,
		}, {
			Corner(8),
			Padding(4, 4, 4, 4),
			List(2),
			Create("UIScale", { Scale = factor }),
		})
		Stroke().Parent = popup
		for index, mode in ipairs(KEY_MODES) do
			local option = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = mode == picker.Mode and 0 or 1,
				Text = mode,
				TextSize = 12,
				ZIndex = 301,
				LayoutOrder = index,
				Theme = { BackgroundColor3 = "ElementHover" },
				TextColor3 = mode == picker.Mode and Lib.Theme.Accent or Lib.Theme.TextDim,
				Parent = popup,
			}, { Corner(5) })
			option.Activated:Connect(function()
				picker:SetMode(mode)
				ClosePopup()
			end)
		end
		activePopup = popup
	end

	Connect(window, button.Activated, function()
		if picker.Listening or picker.Disabled then
			return
		end
		picker.Listening = true
		picker:_render()
	end)
	Connect(window, button.MouseButton2Click, function()
		if not picker.Disabled then
			openModeMenu()
		end
	end)
	Connect(window, button.MouseEnter, function()
		if not picker.Listening then
			Tween(button, { TextColor3 = Lib.Theme.Text }, 0.15)
			setEmptyColor(Lib.Theme.Text, 0.15)
		end
	end)
	Connect(window, button.MouseLeave, function()
		picker:_render()
	end)

	AddHook(window, function()
		picker:_render()
	end)
	picker:_render()

	HookInput()
	table.insert(Keybinds, picker)
	RegisterIdx(picker, "Options")
	History.Track(picker) -- the first call only remembers the starting value
	RefreshKeybindList()
	return picker
end

--==============================================================================
-- Color picker (used by toggles, labels and Section:AddColorPicker)
--==============================================================================

local HUE_SEQUENCE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
	ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
	ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
	ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
	ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
	ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
	ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
})

local contextClipboard = nil -- { Type, Value, Transparency, Mode } (right-click Copy / Paste)
local recentColors = {}      -- newest first, shared by every colour picker
local PICKER_WIDTH = 236

local function PushRecentColor(color)
	local hex = ToHex(color)
	for index = #recentColors, 1, -1 do
		if ToHex(recentColors[index]) == hex then
			table.remove(recentColors, index)
		end
	end
	table.insert(recentColors, 1, color)
	while #recentColors > 9 do
		table.remove(recentColors)
	end
end

-- copies text with RebornUI.ClipboardFunction (for example setclipboard) when one is set
local function CopyText(text)
	local fn = Lib.ClipboardFunction
	if type(fn) == "function" then
		return (pcall(fn, text))
	end
	return false
end

local function BuildColorPicker(window, swatchParent, _panelParent, idx, opts, swatchOrder, _panelOrder)
	local picker: any = NewElement("ColorPicker", idx, opts)
	local default = opts.Default
	if typeof(default) ~= "Color3" then
		default = FromHex(default) or Color3.fromRGB(255, 255, 255)
	end
	picker.Value = default
	picker.Transparency = opts.Transparency
	picker.Title = opts.Title
	picker.Open = false
	local hasAlpha = opts.Transparency ~= nil
	local hue, sat, val = default:ToHSV()
	local alpha = opts.Transparency or 0

	local swatch = Create("TextButton", {
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = default,
		LayoutOrder = swatchOrder or 0,
		Parent = swatchParent,
	}, {
		Corner(5),
		Create("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.82, Thickness = 1 }),
	})
	picker._anchors = { swatch }

	-- the picker opens as a floating card next to its swatch
	local popup = Create("Frame", {
		Name = "ColorPicker",
		Size = UDim2.fromOffset(PICKER_WIDTH, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 300,
		Parent = window._gui,
	})
	local popupScale = Create("UIScale", { Parent = popup })
	local shadow = PopupShadow(popup)
	local card = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Section" },
		Parent = popup,
	}, { Corner(10) })
	Stroke().Parent = card
	local cardScale = Create("UIScale", { Parent = card })
	swatch.Destroying:Connect(function()
		popup:Destroy()
	end)

	local y = 10
	if picker.Title then
		Label({
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -24, 0, 16),
			Text = tostring(picker.Title),
			FontFace = GetFont(W_SEMI),
			TextSize = 13,
			Parent = card,
		})
		y = y + 22
	end

	local sv = Create("Frame", {
		Position = UDim2.fromOffset(10, y),
		Size = UDim2.new(1, -20, 0, 120),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		Parent = card,
	}, { Corner(7) })
	Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = sv,
	}, { Corner(7), Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		Parent = sv,
	}, { Corner(7), Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local svCursor = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = sv,
	}, { Round(), Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
	local svHit = Create("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4, Parent = sv })
	y = y + 130

	local function makeBar(barY)
		local bar = Create("Frame", {
			Position = UDim2.fromOffset(10, barY),
			Size = UDim2.new(1, -20, 0, 12),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = card,
		}, { Corner(6) })
		local cursor = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(6, 16),
			BackgroundColor3 = Color3.new(1, 1, 1),
			ZIndex = 3,
			Parent = bar,
		}, { Corner(3), Create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.6, Thickness = 1 }) })
		local hit = Create("TextButton", {
			Position = UDim2.fromOffset(0, -4),
			Size = UDim2.new(1, 0, 1, 8),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = bar,
		})
		return bar, cursor, hit
	end

	local hueBar, hueCursor, hueHit = makeBar(y)
	Create("UIGradient", { Color = HUE_SEQUENCE, Parent = hueBar })
	y = y + 20

	local alphaBar, alphaCursor, alphaHit, alphaFill
	if hasAlpha then
		alphaBar, alphaCursor, alphaHit = makeBar(y)
		alphaBar.BackgroundColor3 = Color3.fromRGB(60, 60, 66)
		alphaFill = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = default,
			Parent = alphaBar,
		}, { Corner(6), Create("UIGradient", { Transparency = NumberSequence.new(1, 0) }) })
		y = y + 20
	end
	y = y + 2

	-- hex value and a copy button
	local hexBox = Create("TextBox", {
		Position = UDim2.fromOffset(10, y),
		Size = UDim2.new(1, -56, 0, 26),
		FontFace = MonoFont(),
		TextSize = 12,
		ClearTextOnFocus = false,
		Text = "#" .. ToHex(default),
		Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
		Parent = card,
	}, { Corner(6) })
	Stroke().Parent = hexBox
	local copyButton = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, y),
		Size = UDim2.fromOffset(38, 26),
		Theme = { BackgroundColor3 = "Element" },
		Parent = card,
	}, { Corner(6) })
	Stroke().Parent = copyButton
	local copyIcon, setCopyColor = MakeIcon(copyButton, "copy", 13, 8, 1.6)
	copyIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	copyIcon.Position = UDim2.fromScale(0.5, 0.5)
	setCopyColor(Lib.Theme.TextDim, 0)
	window:_attachTooltip(copyButton, "Copy hex")
	y = y + 36

	local function caption(text, captionY)
		Label({
			Position = UDim2.fromOffset(12, captionY),
			Size = UDim2.new(1, -24, 0, 12),
			Text = text,
			TextSize = 10,
			FontFace = GetFont(W_BOLD),
			Theme = { TextColor3 = "TextMuted" },
			Parent = card,
		})
	end
	local function swatchRow(rowY)
		return Create("Frame", {
			Position = UDim2.fromOffset(10, rowY),
			Size = UDim2.new(1, -20, 0, 20),
			BackgroundTransparency = 1,
			Parent = card,
		}, { List(4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	end
	caption("PRESETS", y)
	y = y + 16
	local presetRow = swatchRow(y)
	y = y + 28
	caption("RECENT", y)
	y = y + 16
	local recentRow = swatchRow(y)
	y = y + 30
	local popupHeight = y
	popup.Size = UDim2.fromOffset(PICKER_WIDTH, popupHeight)

	local function swatchButton(parent, color, order)
		local stroke = Create("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.85, Thickness = 1 })
		local button = Create("TextButton", {
			Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = color,
			LayoutOrder = order,
			Parent = parent,
		}, { Corner(5), stroke })
		button.MouseEnter:Connect(function()
			Tween(stroke, { Transparency = 0.25 }, 0.12)
		end)
		button.MouseLeave:Connect(function()
			Tween(stroke, { Transparency = 0.85 }, 0.12)
		end)
		button.Activated:Connect(function()
			picker:SetValueRGB(color)
		end)
		return button
	end
	local presetCount = 0
	for _, preset in ipairs(Lib.ColorPresets or {}) do
		local color = typeof(preset) == "Color3" and preset or FromHex(preset)
		if color and presetCount < 9 then
			presetCount = presetCount + 1
			swatchButton(presetRow, color, presetCount)
		end
	end
	local recentEmpty = Label({
		Size = UDim2.new(1, 0, 1, 0),
		Text = "Colours you pick show up here",
		TextSize = 11,
		Theme = { TextColor3 = "TextMuted" },
		Parent = recentRow,
	})
	local function buildRecent()
		for _, child in ipairs(recentRow:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		recentEmpty.Visible = #recentColors == 0
		for index, color in ipairs(recentColors) do
			swatchButton(recentRow, color, index)
		end
	end

	local function update(fire)
		picker.Value = Color3.fromHSV(hue, sat, val)
		if hasAlpha then
			picker.Transparency = alpha
		end
		sv.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		svCursor.Position = UDim2.fromScale(sat, 1 - val)
		hueCursor.Position = UDim2.fromScale(hue, 0.5)
		if alphaCursor then
			alphaCursor.Position = UDim2.fromScale(1 - alpha, 0.5)
			alphaFill.BackgroundColor3 = picker.Value
		end
		swatch.BackgroundColor3 = picker.Value
		swatch.BackgroundTransparency = hasAlpha and alpha * 0.8 or 0
		if not hexBox:IsFocused() then
			hexBox.Text = "#" .. ToHex(picker.Value)
		end
		SyncFlag(picker)
		if fire then
			picker:_emit(picker.Value)
		end
	end

	function picker:SetValueRGB(color, transparency)
		if typeof(color) ~= "Color3" then
			color = FromHex(color)
			if not color then
				return self
			end
		end
		hue, sat, val = color:ToHSV()
		if transparency ~= nil then
			alpha = math.clamp(transparency, 0, 1)
		end
		update(true)
		return self
	end

	-- SetValue(Color3 | "#hex" | { h, s, v }, transparency?)
	function picker:SetValue(value, transparency)
		if type(value) == "table" then
			hue = math.clamp(value[1] or 0, 0, 1)
			sat = math.clamp(value[2] or 0, 0, 1)
			val = math.clamp(value[3] or 0, 0, 1)
			if transparency ~= nil then
				alpha = math.clamp(transparency, 0, 1)
			end
			update(true)
			return self
		end
		return self:SetValueRGB(value, transparency)
	end

	-- keeps the card beside the swatch (below it, or above when there is no room)
	local function place()
		local factor = window._scale.Scale
		popupScale.Scale = factor
		local width, height = PICKER_WIDTH * factor, popupHeight * factor
		local anchorPosition, anchorSize = ScreenPosition(swatch), swatch.AbsoluteSize
		local screen = window._gui.AbsoluteSize
		local x = anchorPosition.X + anchorSize.X - width
		local top = anchorPosition.Y + anchorSize.Y + 8
		if top + height > screen.Y - 8 then
			top = anchorPosition.Y - 8 - height
		end
		popup.Position = UDim2.fromOffset(math.clamp(x, 8, math.max(8, screen.X - width - 8)), math.max(8, top))
	end

	local follow, openToken, openedWith = nil, 0, nil
	function picker:SetOpen(open)
		open = (open and not self.Disabled) and true or false
		if open == self.Open then
			return self
		end
		self.Open = open
		openToken = openToken + 1
		local token = openToken
		if follow then
			follow:Disconnect()
			follow = nil
		end
		if open then
			openedWith = ToHex(self.Value)
			buildRecent()
			OpenPopup(popup, function()
				picker:SetOpen(false)
			end, self._anchors)
			place()
			popup.Visible = true
			cardScale.Scale = 0.94
			Tween(cardScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
			shadow.ImageTransparency = 1
			Tween(shadow, { ImageTransparency = 0.45 }, 0.25)
			follow = RunService.RenderStepped:Connect(function()
				if not AnchorVisible(window, swatch) then
					picker:SetOpen(false)
					return
				end
				place()
			end)
		else
			ForgetPopup(popup)
			if openedWith and ToHex(self.Value) ~= openedWith then
				PushRecentColor(self.Value)
			end
			Tween(cardScale, { Scale = 0.96 }, 0.12)
			Tween(shadow, { ImageTransparency = 1 }, 0.12)
			task.delay(0.12, function()
				if token == openToken then
					popup.Visible = false
				end
			end)
		end
		return self
	end

	local function setSV(position)
		local relative = (position - ScreenPosition(sv)) / sv.AbsoluteSize
		sat = math.clamp(relative.X, 0, 1)
		val = 1 - math.clamp(relative.Y, 0, 1)
		update(true)
	end
	local function setHue(position)
		hue = math.clamp((position.X - ScreenPosition(hueBar).X) / hueBar.AbsoluteSize.X, 0, 0.999)
		update(true)
	end
	local function setAlpha(position)
		alpha = 1 - math.clamp((position.X - ScreenPosition(alphaBar).X) / alphaBar.AbsoluteSize.X, 0, 1)
		update(true)
	end

	OnDrag(window, svHit, setSV, setSV)
	OnDrag(window, hueHit, setHue, setHue)
	if alphaHit then
		OnDrag(window, alphaHit, setAlpha, setAlpha)
	end

	Connect(window, hexBox.FocusLost, function()
		local color = FromHex(hexBox.Text)
		if color then
			picker:SetValueRGB(color)
		else
			hexBox.Text = "#" .. ToHex(picker.Value)
		end
	end)
	Connect(window, copyButton.Activated, function()
		local text = "#" .. ToHex(picker.Value)
		contextClipboard = { Type = "ColorPicker", Value = picker.Value, Transparency = picker.Transparency }
		if not CopyText(text) then
			-- no clipboard access: select the hex so Ctrl+C copies it
			hexBox:CaptureFocus()
			hexBox.Text = text
			hexBox.SelectionStart = 1
			hexBox.CursorPosition = #text + 1
		end
		setCopyColor(Lib.Theme.Success, 0.1)
		task.delay(0.9, function()
			setCopyColor(Lib.Theme.TextDim, 0.3)
		end)
	end)
	Connect(window, swatch.Activated, function()
		if not picker.Disabled then
			picker:SetOpen(not picker.Open)
		end
	end)
	Connect(window, swatch.MouseEnter, function()
		Tween(swatch, { Size = UDim2.fromOffset(20, 20) }, 0.15)
	end)
	Connect(window, swatch.MouseLeave, function()
		Tween(swatch, { Size = UDim2.fromOffset(18, 18) }, 0.15)
	end)

	update(false)
	RegisterIdx(picker, "Options")
	return picker
end

--==============================================================================
-- Shared helpers: overlay gui, fades, shine, context menus, dialogs
--==============================================================================

local function CloneValue(value)
	if type(value) == "table" then
		return table.clone(value)
	end
	return value
end

-- ScreenGui for things that live outside a window (watermark, dialogs with no window)
local overlayGui = nil
local function GetOverlay()
	if overlayGui and overlayGui.Parent then
		return overlayGui
	end
	overlayGui = Create("ScreenGui", {
		Name = "RebornUIOverlay",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 60,
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
	})
	AddOriginProbe(overlayGui)
	return overlayGui
end

-- Remembers the transparency of every object in a tree so it can be faded out and in
local function CaptureFade(root)
	local entries = {}
	local function add(object)
		if object:IsA("GuiObject") then
			table.insert(entries, { object, "BackgroundTransparency", object.BackgroundTransparency })
		end
		if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
			table.insert(entries, { object, "TextTransparency", object.TextTransparency })
		elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
			table.insert(entries, { object, "ImageTransparency", object.ImageTransparency })
		elseif object:IsA("UIStroke") then
			table.insert(entries, { object, "Transparency", object.Transparency })
		end
	end
	add(root)
	for _, descendant in ipairs(root:GetDescendants()) do
		add(descendant)
	end
	return entries
end

local function FadeEntries(entries, visible, time)
	for _, entry in ipairs(entries) do
		Animate(entry[1], { [entry[2]] = visible and entry[3] or 1 }, time)
	end
end

-- A soft light sweep across a bar (progress bars, the loading screen)
local function AddShine(parent)
	local shine = Create("Frame", {
		Name = "Shine",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = parent,
	}, { Round() })
	local gradient = Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.72),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Offset = Vector2.new(-1, 0),
		Parent = shine,
	})
	local tween = TweenService:Create(
		gradient,
		TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
		{ Offset = Vector2.new(1, 0) }
	)
	table.insert(Lib._shines, { shine, tween })
	shine.Visible = not Lib.LowEffects
	if not Lib.LowEffects then
		tween:Play()
	end
	return shine, tween
end

-------------------------------------------------------------------- Context menu (right-click on elements)
local CONTEXT_TYPES = {
	Toggle = true, Slider = true, RangeSlider = true, Dropdown = true,
	Input = true, ColorPicker = true, KeyPicker = true, Segmented = true,
}

local function ResetElement(object)
	if not object._hasDefault then
		return
	end
	if object.Type == "ColorPicker" then
		object:SetValueRGB(object._default, object._defaultTransparency)
	elseif object.Type == "KeyPicker" then
		object:SetValue({ object._default, object._defaultMode })
	else
		object:SetValue(CloneValue(object._default))
	end
end

local function OpenContextMenu(window, object, position)
	ClosePopup()
	object = object._mirrorOf or object -- a copy on the Home page stands for the real element
	local items = {}
	if window._home and object.Idx and Lib._all[object.Idx] == object then
		local starred = Lib:IsFavorite(object.Idx)
		table.insert(items, { starred and "Remove from favourites" or "Add to favourites", "star", function()
			Lib:SetFavorite(object.Idx, not starred)
		end })
	end
	table.insert(items, { "Reset to default", "rotate-ccw", function()
		ResetElement(object)
	end })
	table.insert(items, { "Copy value", "copy", function()
		contextClipboard = {
			Type = object.Type,
			Value = CloneValue(object.Value),
			Transparency = object.Transparency,
			Mode = object.Mode,
		}
	end })
	local clip = contextClipboard
	if clip and clip.Type == object.Type then
		table.insert(items, { "Paste value", "clipboard", function()
			History.Apply(object, clip)
		end })
	end
	if object.Type == "Toggle" then
		local picker = object._pickers[1]
		table.insert(items, { picker and "Change keybind" or "Add keybind", "keyboard", function()
			if not picker then
				object:AddKeybind(object.Idx and (object.Idx .. "_Keybind") or nil, {})
				picker = object._pickers[#object._pickers]
			end
			task.delay(0.05, function()
				picker.Listening = true
				picker:_render()
			end)
		end })
		if picker and picker._key then
			table.insert(items, { "Clear keybind", "x", function()
				picker:SetValue(nil)
			end })
		end
	end

	local gui = window._gui
	local popup = Create("Frame", {
		Name = "ContextMenu",
		Position = UDim2.fromOffset(position.X + 2, position.Y + 2),
		Size = UDim2.fromOffset(196, 0),
		AutomaticSize = AUTO_Y,
		ZIndex = 300,
		Theme = { BackgroundColor3 = "Section" },
		Parent = gui,
	}, {
		Corner(8),
		Padding(4, 4, 4, 4),
		List(2),
		Create("UIScale", { Scale = window._scale.Scale }),
	})
	Stroke().Parent = popup
	local heading = Label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = tostring(object.Text),
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 301,
		LayoutOrder = 0,
		Theme = { TextColor3 = "TextMuted" },
		Parent = popup,
	})
	Padding(0, 8, 0, 8).Parent = heading

	for index, item in ipairs(items) do
		local option = Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			ZIndex = 301,
			LayoutOrder = index,
			Theme = { BackgroundColor3 = "ElementHover" },
			Parent = popup,
		}, { Corner(5) })
		local icon, setColor = MakeIcon(option, item[2], 14, 9, 1.6)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, 9, 0.5, 0)
		setColor(Lib.Theme.TextDim, 0)
		local text = Label({
			Position = UDim2.fromOffset(31, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Text = item[1],
			TextSize = 13,
			ZIndex = 302,
			Theme = {},
			TextColor3 = Lib.Theme.TextDim,
			Parent = option,
		})
		option.MouseEnter:Connect(function()
			Tween(option, { BackgroundTransparency = 0 }, 0.12)
			Tween(text, { TextColor3 = Lib.Theme.Text }, 0.12)
			setColor(Lib.Theme.Accent, 0.12)
		end)
		option.MouseLeave:Connect(function()
			Tween(option, { BackgroundTransparency = 1 }, 0.12)
			Tween(text, { TextColor3 = Lib.Theme.TextDim }, 0.12)
			setColor(Lib.Theme.TextDim, 0.12)
		end)
		option.Activated:Connect(function()
			ClosePopup()
			SafeCall(item[3])
		end)
	end
	activePopup = popup

	-- keep the menu on screen
	task.defer(function()
		if not popup.Parent then
			return
		end
		local screen = gui.AbsoluteSize
		local corner = ScreenPosition(popup)
		local x = math.min(corner.X, screen.X - popup.AbsoluteSize.X - 6)
		local y = corner.Y
		if y + popup.AbsoluteSize.Y > screen.Y - 6 then
			y = position.Y - popup.AbsoluteSize.Y - 2
		end
		popup.Position = UDim2.fromOffset(math.max(6, x), math.max(6, y))
	end)
end

local function AttachContextMenu(window, object, target)
	if not target then
		return
	end
	HookInput()
	local function allowed()
		return Lib.ContextMenus ~= false and not object.NoContextMenu and not object.Disabled
	end
	Connect(window, target.InputBegan, function(input)
		if input.UserInputType == MB2 and allowed() then
			OpenContextMenu(window, object, UserInputService:GetMouseLocation())
		end
	end)
	Connect(window, target.TouchLongPress, function(positions, state)
		if state == Enum.UserInputState.Begin and allowed() and positions[1] then
			OpenContextMenu(window, object, positions[1] + GuiService:GetGuiInset())
		end
	end)
end

-------------------------------------------------------------------- Dialogs
-- Builds a centred modal dialog. window may be nil (it then goes on the overlay gui).
local function ShowDialog(window, opts)
	opts = opts or {}
	if window and window._dialog then
		window._dialog.Close(nil)
	end
	ClosePopup()
	local gui = window and window._gui or GetOverlay()
	local scale = window and window._baseScale or 1
	local dialog: any = { Buttons = {}, Focus = 1 }

	local backdrop = Create("TextButton", {
		Name = "DialogBackdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 400,
		Parent = gui,
	})
	local card = Create("Frame", {
		Name = "Dialog",
		Active = true, -- keeps clicks on the card from reaching the backdrop
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(opts.Width or 360, 0),
		AutomaticSize = AUTO_Y,
		ZIndex = 401,
		Theme = { BackgroundColor3 = "Section" },
		Parent = gui,
	}, { Corner(12), Padding(18, 18, 16, 18), List(12) })
	Stroke().Parent = card
	local cardScale = Create("UIScale", { Scale = scale * 0.92, Parent = card })

	local kind = opts.Type
	local colorKey = ({ Success = "Success", Warning = "Warning", Error = "Error" })[kind] or "Accent"
	if opts.Risky then
		colorKey = "Error"
	end
	local iconName = opts.Icon
		or ({ Success = "circle-check", Warning = "triangle-alert", Error = "octagon-alert" })[kind]
		or (opts.Risky and "triangle-alert" or "info")

	local header = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = card,
	})
	local badge = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 0.85,
		BackgroundColor3 = Lib.Theme[colorKey],
		Parent = header,
	}, { Round() })
	local icon, setIconColor = MakeIcon(badge, iconName, 16, 10, 2)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	setIconColor(Lib.Theme[colorKey], 0)
	Label({
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -42, 1, 0),
		Text = tostring(opts.Title or "Are you sure?"),
		FontFace = GetFont(W_SEMI),
		TextSize = 16,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	local content = opts.Content or opts.Text or opts.Description
	if content and content ~= "" then
		Label({
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = AUTO_Y,
			Text = tostring(content),
			TextSize = 13,
			TextWrapped = true,
			RichText = true,
			LayoutOrder = 2,
			Theme = { TextColor3 = "TextDim" },
			Parent = card,
		})
	end
	local row = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Parent = card,
	}, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })

	local fade
	local closed = false
	function dialog.Close(value)
		if closed then
			return
		end
		closed = true
		if window and window._dialog == dialog then
			window._dialog = nil
			local object = window._navObject
			window:_navSetTarget(object and object._nav and object._nav.target or nil)
		end
		FadeEntries(fade, false, 0.18)
		Tween(backdrop, { BackgroundTransparency = 1 }, 0.18)
		Tween(cardScale, { Scale = scale * 0.94 }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.2, function()
			backdrop:Destroy()
			card:Destroy()
		end)
		if opts.Callback then
			SafeCall(opts.Callback, value)
		end
	end
	dialog.Destroy = dialog.Close

	local function press(entry)
		if entry.Info.Callback then
			SafeCall(entry.Info.Callback)
		end
		local value = entry.Info.Value
		if value == nil then
			value = entry.Info.Text
		end
		dialog.Close(value)
	end

	local buttons = opts.Buttons or { { Text = "OK", Style = "Primary" } }
	for index, info in ipairs(buttons) do
		if type(info) ~= "table" then
			info = { Text = tostring(info) }
		end
		local style = info.Style
		local filled = style == "Primary" or style == "Danger"
		local button = Create("TextButton", {
			Size = UDim2.fromOffset(0, 34),
			AutomaticSize = AUTO_X,
			Text = tostring(info.Text or "OK"),
			TextSize = 13,
			FontFace = GetFont(W_SEMI),
			LayoutOrder = index,
			Theme = {
				BackgroundColor3 = (style == "Primary" and "Accent") or (style == "Danger" and "Error") or "Element",
				TextColor3 = filled and "Knob" or "Text",
			},
			Parent = row,
		}, {
			Corner(8),
			Padding(0, 16, 0, 16),
			Create("UISizeConstraint", { MinSize = Vector2.new(88, 34) }),
		})
		if not filled then
			Stroke().Parent = button
		end
		local surface = button
		if style == "Primary" then
			surface = GradientButton(button, 8)
		end
		local entry = { Button = button, Info = info }
		button.MouseEnter:Connect(function()
			if filled then
				Tween(surface, { BackgroundTransparency = 0.12 }, 0.15)
			else
				Tween(button, { BackgroundColor3 = Lib.Theme.ElementHover }, 0.15)
			end
		end)
		button.MouseLeave:Connect(function()
			if filled then
				Tween(surface, { BackgroundTransparency = 0 }, 0.15)
			else
				Tween(button, { BackgroundColor3 = Lib.Theme.Element }, 0.15)
			end
		end)
		button.Activated:Connect(function()
			press(entry)
		end)
		table.insert(dialog.Buttons, entry)
	end
	dialog.Focus = #dialog.Buttons

	-- keyboard / gamepad: "left", "right", "accept", "back". Returns the focused entry.
	function dialog.Nav(action)
		local count = #dialog.Buttons
		if action == "left" or action == "right" then
			dialog.Focus = math.clamp(dialog.Focus + (action == "left" and -1 or 1), 1, math.max(count, 1))
		elseif action == "accept" then
			local entry = dialog.Buttons[dialog.Focus]
			if entry then
				press(entry)
			end
			return nil
		elseif action == "back" then
			if opts.Dismissible ~= false then
				dialog.Close(nil)
			end
			return nil
		end
		return dialog.Buttons[dialog.Focus]
	end

	backdrop.Activated:Connect(function()
		if opts.Dismissible ~= false then
			dialog.Close(nil)
		end
	end)

	fade = CaptureFade(card)
	FadeEntries(fade, false, 0)
	FadeEntries(fade, true, 0.22)
	Tween(backdrop, { BackgroundTransparency = opts.Dim or 0.45 }, 0.22)
	Tween(cardScale, { Scale = scale }, 0.3, Enum.EasingStyle.Back)

	if window then
		window._dialog = dialog
		if window._navActive then
			window:_navSetTarget(dialog.Buttons[dialog.Focus] and dialog.Buttons[dialog.Focus].Button)
		end
	end
	return dialog
end

local function ShowConfirm(window, opts)
	opts = opts or {}
	local risky = opts.Risky == true
	return ShowDialog(window, {
		Title = opts.Title or "Are you sure?",
		Content = opts.Content or opts.Text or opts.Description,
		Risky = risky,
		Type = opts.Type,
		Icon = opts.Icon,
		Width = opts.Width,
		Dim = opts.Dim,
		Dismissible = opts.Dismissible,
		Buttons = {
			{ Text = opts.CancelText or "Cancel", Value = false },
			{ Text = opts.ConfirmText or "Confirm", Style = risky and "Danger" or "Primary", Value = true },
		},
		Callback = function(value)
			if opts.Callback then
				opts.Callback(value == true)
			end
		end,
	})
end

--==============================================================================
-- Classes
--==============================================================================

local Window: any = {}
Window.__index = Window

--==============================================================================
-- Seasonal effects: falling snow, snow on the window, string lights, click burst
--==============================================================================

local SNOW_WHITE = Color3.fromRGB(255, 255, 255)
local SNOW_SHADE = Color3.fromRGB(196, 216, 230)
local LIGHT_COLORS = {
	Color3.fromRGB(255, 77, 87), Color3.fromRGB(255, 205, 92),
	Color3.fromRGB(74, 214, 124), Color3.fromRGB(96, 178, 255),
}

local function Random01(low, high)
	return low + math.random() * (high - low)
end

-- one snowflake: a small round dot, or a spinning snowflake icon
local function MakeFlake(parent, size, icon)
	if icon then
		local image, rectOffset, rectSize = ResolveIcon("snowflake")
		if image then
			local flake = Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(size, size),
				BackgroundTransparency = 1,
				Image = image,
				ImageColor3 = SNOW_WHITE,
				ImageTransparency = 1,
				Parent = parent,
			})
			if rectOffset then
				flake.ImageRectOffset = rectOffset
				flake.ImageRectSize = rectSize
			end
			return flake, "ImageTransparency"
		end
	end
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = SNOW_WHITE,
		BackgroundTransparency = 1,
		Parent = parent,
	}, { Round() }), "BackgroundTransparency"
end

-- A layer of falling snow. inside = the faint layer behind the menu's own content.
local function MakeSnow(parent, count, inside)
	local layer: any = { Alpha = 0, Flakes = {}, Inside = inside }
	layer.Frame = Create("Frame", {
		Name = "Snow",
		Position = inside and UDim2.fromOffset(8, 8) or UDim2.new(),
		Size = inside and UDim2.new(1, -16, 1, -16) or UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 0,
		Parent = parent,
	})
	for index = 1, count do
		local depth = Random01(0.35, 1) -- near flakes are bigger, brighter and faster
		local icon = index % 3 == 0
		local size = icon and math.floor(8 + depth * (inside and 6 or 12)) or math.floor(2 + depth * (inside and 2 or 4))
		local object, property = MakeFlake(layer.Frame, size, icon)
		table.insert(layer.Flakes, {
			Object = object,
			Property = property,
			X = math.random(),
			Y = Random01(-1, 0.05), -- starts above the top so the snow falls in
			Speed = (inside and 14 or 30) + depth * (inside and 22 or 60),
			Sway = Random01(6, 22),
			Phase = Random01(0, 6.28),
			Spin = icon and Random01(-50, 50) or 0,
			Opacity = depth * (inside and 0.26 or 0.85),
		})
	end
	return layer
end

local function StepSnow(layer, delta, visible)
	if visible then
		layer.Alpha = math.min(1, layer.Alpha + delta / 0.5)
	else
		layer.Alpha = math.max(0, layer.Alpha - delta / 0.3)
	end
	if layer.Alpha <= 0 then
		if layer.Frame.Visible then
			-- the next time the menu opens the snow falls in from the top again
			layer.Frame.Visible = false
			for _, flake in ipairs(layer.Flakes) do
				flake.Y = Random01(-1, 0.05)
			end
		end
		return
	end
	layer.Frame.Visible = true
	local height = math.max(layer.Frame.AbsoluteSize.Y, 100)
	local now = os.clock()
	for _, flake in ipairs(layer.Flakes) do
		flake.Y = flake.Y + flake.Speed * delta / height
		if flake.Y > 1.03 then
			flake.Y = -0.04
			flake.X = math.random()
		end
		local object = flake.Object
		object.Position = UDim2.new(flake.X, math.sin(now * 0.8 + flake.Phase) * flake.Sway, flake.Y, 0)
		if flake.Spin ~= 0 then
			object.Rotation = (now * flake.Spin) % 360
		end
		-- fades out near the bottom
		local edge = math.clamp((1 - flake.Y) / 0.18, 0, 1)
		object[flake.Property] = 1 - flake.Opacity * layer.Alpha * edge
	end
end

-- soft mounds of snow that build up along the top edge, tucked behind the window
local function MakeSnowCap(holder)
	local cap: any = { Alpha = 0, Grow = 0, Mounds = {} }
	cap.Frame = Create("Frame", {
		Name = "SnowCap",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 0,
		Parent = holder,
	})
	for row = 1, 2 do
		local count = row == 1 and 13 or 15
		for index = 1, count do
			local height = Random01(14, 36) + (row == 1 and 5 or 0)
			local mound = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.07 + 0.86 * (index - 1) / (count - 1), 0, 0, height / 2),
				Size = UDim2.new(Random01(0.062, 0.092), 0, 0, height),
				BackgroundColor3 = row == 1 and SNOW_SHADE or SNOW_WHITE,
				BackgroundTransparency = 1,
				Parent = cap.Frame,
			}, { Round() })
			table.insert(cap.Mounds, { mound, height })
		end
	end
	return cap
end

local function StepSnowCap(cap, delta, visible)
	local alpha = math.clamp(cap.Alpha + (visible and delta / 0.35 or -delta / 0.2), 0, 1)
	if alpha == 0 and cap.Alpha == 0 then
		cap.Grow = 0
		return
	end
	local grow = visible and math.min(1, cap.Grow + delta / 12) or cap.Grow
	if alpha == cap.Alpha and grow == cap.Grow then
		return
	end
	cap.Alpha, cap.Grow = alpha, grow
	local eased = 0.3 + 0.7 * (1 - (1 - grow) * (1 - grow))
	for _, entry in ipairs(cap.Mounds) do
		local mound, height = entry[1], entry[2]
		mound.BackgroundTransparency = 1 - alpha
		mound.Position = UDim2.new(mound.Position.X.Scale, 0, 0, height / 2 - (height / 2 - 1) * eased)
	end
end

-- small bulbs hanging from the top edge of the window; they twinkle in turn
local function MakeLights(holder)
	local lights: any = { Alpha = 0, Bulbs = {} }
	lights.Frame = Create("Frame", {
		Name = "Lights",
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -40, 0, 14),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = holder,
	})
	local count = 18
	for index = 1, count do
		local color = LIGHT_COLORS[(index - 1) % #LIGHT_COLORS + 1]
		local x = (index - 1) / (count - 1)
		local glow = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(x, 0, 0, 7),
			Size = UDim2.fromOffset(17, 17),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			Parent = lights.Frame,
		}, { Round() })
		local socket = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(x, 0, 0, 0),
			Size = UDim2.fromOffset(4, 4),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Theme = { BackgroundColor3 = "TextMuted" },
			Parent = lights.Frame,
		}, { Corner(1) })
		local bulb = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(x, 0, 0, 3),
			Size = UDim2.fromOffset(6, 8),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = lights.Frame,
		}, { Round() })
		table.insert(lights.Bulbs, { Glow = glow, Socket = socket, Bulb = bulb, Phase = index % 3 * 2.09 })
	end
	return lights
end

local function StepLights(lights, delta, visible)
	local alpha = math.clamp(lights.Alpha + (visible and delta / 0.35 or -delta / 0.2), 0, 1)
	if alpha == 0 and lights.Alpha == 0 then
		return
	end
	lights.Alpha = alpha
	local now = os.clock()
	for _, entry in ipairs(lights.Bulbs) do
		local level = 0.5 + 0.5 * math.sin(now * 2.2 + entry.Phase)
		entry.Bulb.BackgroundTransparency = 1 - alpha * (0.45 + 0.55 * level)
		entry.Glow.BackgroundTransparency = 1 - alpha * (Lib.Glow == false and 0 or 0.26 * level)
		entry.Socket.BackgroundTransparency = 1 - alpha
	end
end

-- a few flakes fly out from the pointer
local function ClickBurst(window, position)
	local holder = window._holder
	local origin = (position - ScreenPosition(holder)) / math.max(window._scale.Scale, 0.01)
	for index = 1, 7 do
		local object, property = MakeFlake(holder, index % 2 == 0 and 11 or 4, index % 2 == 0)
		object.ZIndex = 8
		object.Position = UDim2.fromOffset(origin.X, origin.Y)
		object[property] = 0.1
		local angle = index / 7 * 6.28 + Random01(-0.3, 0.3)
		local reach = Random01(16, 34)
		Tween(object, {
			Position = UDim2.fromOffset(origin.X + math.cos(angle) * reach, origin.Y + math.sin(angle) * reach + 10),
			Rotation = Random01(-120, 120),
			[property] = 1,
		}, 0.65, Enum.EasingStyle.Quad)
		task.delay(0.7, function()
			object:Destroy()
		end)
	end
end

-- builds or removes a window's effects so they match RebornUI.Effects
local function SyncEffects(window)
	local fx = window._fx
	local wanted = Lib.LowEffects and {} or Lib.Effects
	local amount = math.clamp(tonumber(Lib.SnowAmount) or 1, 0, 3)
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local function drop(key)
		if fx[key] then
			fx[key].Frame:Destroy()
			fx[key] = nil
		end
	end
	if not wanted.Snow or fx.Amount ~= amount then
		drop("Screen")
		drop("Inside")
	end
	fx.Amount = amount
	if wanted.Snow and amount > 0 and not fx.Screen then
		local share = touch and 0.5 or 1 -- fewer flakes on phones
		fx.Screen = MakeSnow(window._gui, math.floor(80 * amount * share + 0.5), false)
		fx.Inside = MakeSnow(window._main, math.floor(30 * amount * share + 0.5), true)
	end
	if not wanted.SnowCap then
		drop("Cap")
	elseif not fx.Cap then
		fx.Cap = MakeSnowCap(window._holder)
	end
	if not wanted.Lights then
		drop("Lights")
	elseif not fx.Lights then
		fx.Lights = MakeLights(window._holder)
	end
end

local function StepEffects(window, delta)
	local fx = window._fx
	local visible = window.Visible
	delta = math.min(delta, 0.1)
	if fx.Screen then
		StepSnow(fx.Screen, delta, visible)
		StepSnow(fx.Inside, delta, visible)
	end
	if fx.Cap then
		StepSnowCap(fx.Cap, delta, visible)
	end
	if fx.Lights then
		StepLights(fx.Lights, delta, visible)
	end
end

local Tab: any = {}
Tab.__index = Tab

local SubTab: any = {}
SubTab.__index = SubTab

local Section: any = {}
Section.__index = Section

local Tabbox: any = {}
Tabbox.__index = Tabbox

--==============================================================================
-- Window
--==============================================================================

function RebornUI:CreateWindow(opts)
	opts = opts or {}
	local window: any = setmetatable({}, Window)
	window._connections = {}
	window.Tabs = {}
	window.Visible = opts.AutoShow ~= false and not opts.LoadingScreen
	window.Navigation = opts.Navigation ~= false
	window.GamepadToggleKey = nil
	if opts.GamepadToggleKey ~= false then
		window.GamepadToggleKey = ParseKey(opts.GamepadToggleKey) or Enum.KeyCode.ButtonL3
	end
	window._notifications = {}
	window._fx = {} -- seasonal effects, built by SyncEffects
	window._navAction = "RebornUINav_" .. HttpService:GenerateGUID(false)
	window.CommandPalette = opts.CommandPalette ~= false
	-- "Columns" (two columns of groupboxes, default) or "List" (one column, full-width rows)
	window.Layout = string.lower(tostring(opts.Layout or Lib.Layout or "Columns")) == "list" and "List" or "Columns"
	window.ToggleKey = ParseKey(opts.ToggleKey) or Enum.KeyCode.RightShift
	window.SidebarTree = opts.SidebarTree == true -- also list sub-tabs under their tab in the sidebar
	window.TopTabs = opts.TopTabs ~= false         -- sub-tabs of the open tab in the top bar
	window.SidebarDots = opts.SidebarDots ~= false -- a dot on tabs that have something switched on
	window.NotificationHistory = {}                -- newest first, shown by the bell
	window._unread = 0
	local statusHeight = opts.StatusBar == false and 0 or 30
	window.FolderCallback = opts.FolderCallback
	window.AlwaysOnTop = false
	window._notifyOrder = 0
	window._tipToken = 0

	local size = opts.Size or Vector2.new(800, 530)
	if typeof(size) == "UDim2" then
		size = Vector2.new(size.X.Offset, size.Y.Offset)
	end
	window.MinSize = opts.MinSize or Vector2.new(560, 380)

	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	window._fitScale = math.min(1, (viewport.X - 24) / size.X, (viewport.Y - 24) / size.Y)
	window._baseScale = opts.Scale or window._fitScale

	local sidebarWidth = opts.SidebarWidth or 190
	local radius = opts.CornerRadius or Lib.CornerRadius

	-- title: "reborn" + accent "cheats" by default; Obsidian-style Title = "x" shows just x
	if opts.Title == nil and opts.TitleAccent == nil then
		window.Title = "reborn"
		window.TitleAccent = "cheats"
	else
		window.Title = opts.Title or ""
		window.TitleAccent = opts.TitleAccent or ""
	end
	local logoString = opts.LogoText
	if not logoString then
		if opts.Title == nil and opts.TitleAccent == nil then
			logoString = "RC"
		else
			logoString = string.upper(string.sub(window.Title .. window.TitleAccent, 1, 2))
		end
	end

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
	AddOriginProbe(gui)

	local holder = Create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = opts.Position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundTransparency = 1,
		Visible = window.Visible,
		Parent = gui,
	})
	window._holder = holder
	local scale = Create("UIScale", { Scale = window._baseScale * 0.92, Parent = holder })
	window._scale = scale

	local shadow = Create("ImageLabel", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 4),
		Size = UDim2.new(1, 46, 1, 46),
		BackgroundTransparency = 1,
		Image = Lib.ShadowImage,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 0,
		Parent = holder,
	})
	window._shadow = shadow

	-- The window is a plain Frame so it always redraws live. It is moved into the
	-- CanvasGroup below only while the open/close fade plays (a CanvasGroup caches
	-- its contents as an image, which left toggles and other elements stale).
	local fader = Create("CanvasGroup", {
		Name = "Fader",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		ZIndex = 1,
		Parent = holder,
	})
	window._fader = fader
	window._animToken = 0

	local mainCorner = Corner(radius)
	local main = Create("Frame", {
		Name = "Main",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
		Theme = { BackgroundColor3 = "Background" },
		Parent = fader,
	}, { mainCorner })
	window._main = main

	local outlineCorner = Corner(radius)
	local outline = Create("Frame", {
		Name = "Outline",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = holder,
	}, { outlineCorner })
	local outlineStroke = Stroke("Stroke", 1, 1)
	outlineStroke.Parent = outline
	window._outline = outlineStroke

	-- a slow accent shimmer travelling around the outline (a rotating gradient on a stroke)
	local borderCorner = Corner(radius)
	local border = Create("Frame", {
		Name = "Border",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = holder,
	}, { borderCorner })
	local borderStroke = Create("UIStroke", {
		Thickness = 1.4,
		Color = Color3.new(1, 1, 1),
		Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = border,
	})
	local borderGradient = AccentGradient(borderStroke, 0)
	borderGradient.Name = "BorderGradient"
	function window._renderBorderColors()
		local colors = BorderSequence()
		borderGradient.Color = colors or AccentSequence()
		-- a theme's own border colours show all the way round; the accent is a moving light
		borderGradient.Transparency = colors and NumberSequence.new(0.1) or NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.62, 1),
			NumberSequenceKeypoint.new(1, 0.15),
		})
	end
	window._renderBorderColors()
	window.AnimatedBorder = opts.AnimatedBorder ~= false
	function window._renderBorder(time)
		local on = window.Visible and window.AnimatedBorder and Lib.AnimatedBorder ~= false and not Lib.LowEffects
		Animate(borderStroke, { Transparency = on and 0 or 1 }, time)
	end

	------------------------------------------------------------------ sidebar
	-- rounded on the left (the window no longer clips its children), square on the right
	local sidebarCorner = Corner(radius)
	local sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = main,
	}, { sidebarCorner })
	window._sidebar = sidebar
	window._sidebarWidth = sidebarWidth
	window._sidebarOrder = 0
	window.SidebarCollapsed = false
	Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 16, 1, 0),
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = sidebar,
	})
	window._corners = { mainCorner, outlineCorner, sidebarCorner, borderCorner }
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

	local logoText
	local logoIcon = opts.LogoImage or opts.Icon
	local logoImage, logoRect, logoRectSize = ResolveIcon(logoIcon)
	if logoImage then
		local image = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 1,
			Image = logoImage,
			Parent = logo,
		})
		if logoRect then
			image.ImageRectOffset = logoRect
			image.ImageRectSize = logoRectSize
			Bind(image, "ImageColor3", "Accent")
		end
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

	-- the accent part of the title is its own label so it can carry the accent gradient
	local titleFrame = Create("Frame", {
		Position = UDim2.fromOffset(62, 18),
		Size = UDim2.new(1, -70, 0, 20),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = header,
	}, { List(0, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	local titleMain = Label({
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = AUTO_X,
		Text = "",
		FontFace = GetFont(W_BOLD),
		TextSize = 18,
		LayoutOrder = 1,
		Parent = titleFrame,
	})
	local titleAccent = Label({
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = AUTO_X,
		Text = "",
		FontFace = GetFont(W_BOLD),
		TextSize = 18,
		TextColor3 = Color3.new(1, 1, 1),
		LayoutOrder = 2,
		Theme = {},
		Parent = titleFrame,
	})
	AccentGradient(titleAccent, 0)
	local subtitle = Label({
		Position = UDim2.fromOffset(62, 38),
		Size = UDim2.new(1, -70, 0, 16),
		Text = opts.Subtitle or opts.Footer or "Universal",
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "TextDim" },
		Parent = header,
	})
	window._subtitle = subtitle

	local function renderTitle()
		local hex = ToHex(Lib.Theme.Accent)
		titleMain.Text = window.Title
		titleAccent.Text = window.TitleAccent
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
	window._sidebarTexts = { titleMain, titleAccent, subtitle }

	-- tab list
	local tabScroll = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 80),
		Size = UDim2.new(1, -1, 1, -80 - 70 - statusHeight),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = sidebar,
	})
	-- the rounded pill behind the active tab
	local function makePill(parent, y)
		local highlight = Create("Frame", {
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -24, 0, 34),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = parent,
		})
		local pill = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			Theme = { BackgroundColor3 = "Element" },
			Parent = highlight,
		}, { Corner(8) })
		Stroke("Stroke", 1, 0.35).Parent = pill
		-- accent bar on the outside edge
		AccentFill(Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, -8, 0.5, 0),
			Size = UDim2.fromOffset(3, 16),
			Parent = highlight,
		}, { Corner(2) }), 90)
		return highlight
	end
	local tabHighlight = makePill(tabScroll, 6)
	local tabHolder = Create("Frame", {
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = tabScroll,
	}, { List(4), Padding(0, 0, 8, 0) })
	window._tabHighlight = tabHighlight
	window._tabHolder = tabHolder

	-- tabs pinned to the bottom of the sidebar, above the user card (AddTab({ Pinned = "Bottom" }))
	local pinnedArea = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -70 - statusHeight),
		Size = UDim2.new(1, -1, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = sidebar,
	})
	window._pinnedHighlight = makePill(pinnedArea, 0)
	window._pinnedHolder = Create("Frame", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = pinnedArea,
	}, { List(4), Padding(0, 0, 8, 0) })
	window._pinnedArea = pinnedArea
	-- the tab list ends where the pinned tabs start
	local function fitTabList()
		local pinned = pinnedArea.Visible and window:_unscale(pinnedArea.AbsoluteSize.Y) or 0
		tabScroll.Size = UDim2.new(1, -1, 1, -80 - 70 - statusHeight - pinned)
	end
	Connect(window, pinnedArea:GetPropertyChangedSignal("AbsoluteSize"), fitTabList)
	Connect(window, pinnedArea:GetPropertyChangedSignal("Visible"), fitTabList)

	-- user card
	local userCard = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -statusHeight),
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
	window._userName = Label({
		Position = UDim2.fromOffset(60, 15),
		Size = UDim2.new(1, -70, 0, 18),
		Text = opts.UserTitle or LocalPlayer.DisplayName,
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = userCard,
	})
	window._userStatus = Label({
		Position = UDim2.fromOffset(60, 33),
		Size = UDim2.new(1, -70, 0, 16),
		Text = opts.UserSubtitle or ("@" .. LocalPlayer.Name),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "TextDim" },
		Parent = userCard,
	})
	table.insert(window._sidebarTexts, window._userName)
	table.insert(window._sidebarTexts, window._userStatus)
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
	window._content = content

	local topbar = Create("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, Parent = content })
	window._topbar = topbar
	-- square icon button used on the top bar; returns button, icon holder
	local function topButton(iconName, position, onClick)
		local button = Create("TextButton", {
			AnchorPoint = Vector2.new(position.X.Scale, 0.5),
			Position = position,
			Size = UDim2.fromOffset(34, 34),
			Theme = { BackgroundColor3 = "Element" },
			Parent = topbar,
		}, { Corner(8) })
		Stroke().Parent = button
		local icon, setColor = MakeIcon(button, iconName, 16, 10, 1.6)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		setColor(Lib.Theme.TextDim, 0)
		Connect(window, button.MouseEnter, function()
			Tween(button, { BackgroundColor3 = Lib.Theme.ElementHover }, 0.15)
			setColor(Lib.Theme.Accent, 0.15)
		end)
		Connect(window, button.MouseLeave, function()
			Tween(button, { BackgroundColor3 = Lib.Theme.Element }, 0.15)
			setColor(Lib.Theme.TextDim, 0.15)
		end)
		AddHook(window, function()
			setColor(Lib.Theme.TextDim, 0.3)
		end)
		Connect(window, button.Activated, onClick)
		return button
	end
	local foldShown = opts.CollapseButton ~= false
	if foldShown then
		topButton("menu", UDim2.new(0, 16, 0.5, 0), function()
			window:ToggleSidebar()
		end)
	end
	-- the page title (or the sub-tabs) sits between the fold button and the search box
	local titleX = foldShown and 62 or 18
	local rightWidth = 18
	if opts.FolderButton ~= false then
		rightWidth = rightWidth + 42
	end
	local searchRight = rightWidth
	if opts.Search ~= false then
		rightWidth = rightWidth + 164
	end
	if opts.NotificationBell ~= false then
		window._bell = topButton("bell", UDim2.new(1, -rightWidth, 0.5, 0), function()
			window:ToggleNotificationHistory()
		end)
		local badge = Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -3, 0, 3),
			Size = UDim2.fromOffset(16, 16),
			TextSize = 10,
			FontFace = GetFont(W_BOLD),
			Visible = false,
			ZIndex = 3,
			Theme = { BackgroundColor3 = "Accent", TextColor3 = "Knob" },
			Parent = window._bell,
		}, { Round() })
		window._bellBadge = badge
		rightWidth = rightWidth + 42
	end
	window._titleX = titleX + 42
	window._subBarX = titleX
	window._topRight = rightWidth
	local pageIcon = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, titleX, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 0.84,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = topbar,
	}, { Corner(10) })
	window._pageIcon = pageIcon
	-- breadcrumb above the page title ("reborncheats › Combat › Aim Assist"); each part is clickable
	window._crumbs = Create("Frame", {
		Position = UDim2.fromOffset(window._titleX, 11),
		Size = UDim2.new(1, -window._titleX - rightWidth, 0, 14),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = topbar,
	}, { List(5, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	window._pageTitle = Label({
		Position = UDim2.fromOffset(window._titleX, 25),
		Size = UDim2.new(1, -window._titleX - rightWidth, 0, 26),
		Text = "",
		FontFace = GetFont(W_BOLD),
		TextSize = 21,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = topbar,
	})

	-- search
	local search = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -searchRight, 0.5, 0),
		Size = UDim2.fromOffset(156, 34),
		Theme = { BackgroundColor3 = "Element" },
		Parent = topbar,
	}, { Corner(8) })
	local searchStroke = Stroke()
	searchStroke.Parent = search
	if ResolveIcon("search") then
		local icon, setColor = MakeIcon(search, "search", 14)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, 11, 0.5, 0)
		setColor(Lib.Theme.TextMuted, 0)
	else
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
	end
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
	-- a small "Ctrl K" key hint that also opens the command palette
	if window.CommandPalette then
		searchBox.PlaceholderText = opts.SearchPlaceholder or "Search..."
		searchBox.Size = UDim2.new(1, -86, 1, 0)
		local hint = Create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(44, 20),
			Text = "Ctrl K",
			TextSize = 11,
			FontFace = GetFont(W_SEMI),
			AutoButtonColor = false,
			Theme = { BackgroundColor3 = "Background", TextColor3 = "TextDim" },
			Parent = search,
		}, { Corner(6) })
		Stroke().Parent = hint
		Connect(window, hint.Activated, function()
			window:OpenPalette(searchBox.Text ~= "" and searchBox.Text or nil)
		end)
		Connect(window, searchBox:GetPropertyChangedSignal("Text"), function()
			hint.Visible = searchBox.Text == ""
		end)
	end
	Connect(window, searchBox.Focused, function()
		Tween(searchStroke, { Color = Lib.Theme.Accent }, 0.2)
	end)
	Connect(window, searchBox.FocusLost, function(enterPressed)
		Tween(searchStroke, { Color = Lib.Theme.Stroke }, 0.2)
		if enterPressed and searchBox.Text ~= "" and window.CommandPalette then
			window:OpenPalette(searchBox.Text)
		end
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
	local setFolderColor
	if ResolveIcon("folder") then
		local icon, setColor = MakeIcon(folderButton, "folder", 16)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		setColor(Lib.Theme.TextDim, 0)
		setFolderColor = setColor
	else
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
		setFolderColor = function(color, time)
			Animate(folderStroke, { Color = color }, time)
			Animate(folderTab, { BackgroundColor3 = color }, time)
		end
	end
	Connect(window, folderButton.MouseEnter, function()
		Tween(folderButton, { BackgroundColor3 = Lib.Theme.ElementHover }, 0.15)
		setFolderColor(Lib.Theme.Accent, 0.15)
	end)
	Connect(window, folderButton.MouseLeave, function()
		Tween(folderButton, { BackgroundColor3 = Lib.Theme.Element }, 0.15)
		setFolderColor(Lib.Theme.TextDim, 0.15)
	end)
	Connect(window, folderButton.Activated, function()
		if window.FolderCallback then
			SafeCall(window.FolderCallback)
		else
			window:Notify({ Title = "Configs", Content = "Use Window:SetFolderCallback(fn) to use this button.", Duration = 3 })
		end
	end)
	if opts.FolderButton == false then
		folderButton.Visible = false
	end

	-- pages
	local pages = Create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 1, -62 - statusHeight),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = content,
	})
	window._pages = pages
	local coverCorner = Corner(radius)
	window._cover = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Theme = { BackgroundColor3 = "Background" },
		Parent = pages,
	}, { coverCorner })
	table.insert(window._corners, coverCorner)

	-- status bar: menu key | time, game name, FPS and ping
	if statusHeight > 0 then
		local function strip(parent, width)
			local bar = Create("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, width, 0, statusHeight),
				BackgroundTransparency = 1,
				Parent = parent,
			})
			Create("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Theme = { BackgroundColor3 = "Stroke" },
				Parent = bar,
			})
			return bar
		end
		local function text(parent, position, size, align)
			return Label({
				Position = position,
				Size = size,
				Text = "",
				TextSize = 12,
				TextXAlignment = align,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Theme = { TextColor3 = "TextDim" },
				Parent = parent,
			})
		end
		local hint = text(strip(sidebar, -1), UDim2.fromOffset(8, 0), UDim2.new(1, -16, 1, 0), Enum.TextXAlignment.Center)
		table.insert(window._sidebarTexts, hint)
		local bar = strip(content, 0)
		local clock = text(bar, UDim2.fromOffset(18, 0), UDim2.new(0, 80, 1, 0), Enum.TextXAlignment.Left)
		local middle = text(bar, UDim2.fromOffset(104, 0), UDim2.new(1, -254, 1, 0), Enum.TextXAlignment.Center)
		local stats = text(bar, UDim2.new(1, -146, 0, 0), UDim2.new(0, 116, 1, 0), Enum.TextXAlignment.Right)
		window._statusLabel = middle
		middle.Text = tostring(opts.StatusText or game.Name)
		if opts.StatusText == nil then
			task.spawn(function()
				local market: any = MarketplaceService
				local ok, info = pcall(function()
					return market:GetProductInfoAsync(game.PlaceId)
				end)
				if not ok then
					ok, info = pcall(function()
						return market:GetProductInfo(game.PlaceId)
					end)
				end
				if ok and type(info) == "table" and info.Name and middle.Parent and not window._statusSet then
					middle.Text = info.Name
				end
			end)
		end
		local fps = 0
		local function refresh()
			local key = window.ToggleKey
			if Lib.ToggleKeybind then
				key = Lib.ToggleKeybind._key
			end
			hint.Text = key and ("Press " .. string.upper(KeyLabel(key)) .. " to hide") or ""
			clock.Text = os.date("%I:%M %p")
			local ping = GetPing()
			stats.Text = string.format("%d FPS", math.floor(fps + 0.5)) .. (ping and string.format("  ·  %d ms", math.floor(ping + 0.5)) or "")
		end
		refresh()
		local frames, elapsed = 0, 0
		Connect(window, RunService.RenderStepped, function(delta)
			frames = frames + 1
			elapsed = elapsed + delta
			if elapsed >= 0.5 then
				fps = frames / elapsed
				frames, elapsed = 0, 0
				if window.Visible then
					refresh()
				end
			end
		end)
	end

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
		Size = UDim2.new(0, 290, 1, -36),
		BackgroundTransparency = 1,
		Parent = gui,
	}, { List(12, nil, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom) })
	window._notifyHolder = notifyHolder

	-- "+N more" pill shown above the stack when there are too many notifications
	local more = Create("Frame", {
		Name = "More",
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = AUTO_X,
		Visible = false,
		LayoutOrder = -1,
		Theme = { BackgroundColor3 = "Section" },
		Parent = notifyHolder,
	}, { Round(), Padding(0, 4, 0, 4), List(2, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	Stroke().Parent = more
	local moreButton = Create("TextButton", {
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		TextSize = 12,
		FontFace = GetFont(W_SEMI),
		LayoutOrder = 1,
		Theme = { TextColor3 = "Text" },
		Parent = more,
	}, { Padding(0, 8, 0, 8) })
	Create("Frame", {
		Size = UDim2.fromOffset(1, 12),
		LayoutOrder = 2,
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = more,
	})
	local clearButton = Create("TextButton", {
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		Text = "Clear all",
		TextSize = 12,
		LayoutOrder = 3,
		Theme = { TextColor3 = "TextDim" },
		Parent = more,
	}, { Padding(0, 8, 0, 8) })
	window._notifyMore = more
	window._notifyMoreButton = moreButton
	Connect(window, moreButton.Activated, function()
		window._notifyExpanded = not window._notifyExpanded
		window:_layoutNotifications()
	end)
	Connect(window, clearButton.Activated, function()
		for _, entry in ipairs(table.clone(window._notifications)) do
			entry.Close()
		end
	end)

	-- focus ring for keyboard / gamepad navigation
	local navRing = Create("Frame", {
		Name = "NavRing",
		Visible = false,
		BackgroundTransparency = 1,
		ZIndex = 450,
		Parent = gui,
	}, { Corner(9) })
	local navStroke = Create("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = navRing })
	Bind(navStroke, "Color", "Accent")
	local navGlow = MakeGlow(navRing, 6, 0, 9)
	SetHalo(navGlow, GlowAmount(true, 0.55))
	AddHook(window, function()
		SetHalo(navGlow, GlowAmount(true, 0.55))
	end)
	window._navRing = navRing

	local tooltip = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = AUTO_XY,
		Visible = false,
		ZIndex = 200,
		Theme = { BackgroundColor3 = "Section" },
		Parent = gui,
	}, { Corner(6), Padding(6, 9, 6, 9), Create("UISizeConstraint", { MaxSize = Vector2.new(260, 400) }) })
	Stroke().Parent = tooltip
	window._tooltip = tooltip
	window._tooltipLabel = Label({
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = AUTO_XY,
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		ZIndex = 201,
		Theme = { TextColor3 = "TextDim" },
		Parent = tooltip,
	})
	Connect(window, RunService.RenderStepped, function()
		if borderStroke.Transparency < 1 then
			borderGradient.Rotation = (os.clock() * 24) % 360
		end
		if tooltip.Visible then
			local mouse = UserInputService:GetMouseLocation()
			tooltip.Position = UDim2.fromOffset(mouse.X + 14, mouse.Y + 16)
		end
		local target = window._navTarget
		if target then
			if target.Parent and window.Visible then
				local position = ScreenPosition(target)
				local targetSize = target.AbsoluteSize
				navRing.Position = UDim2.fromOffset(position.X - 4, position.Y - 4)
				navRing.Size = UDim2.fromOffset(targetSize.X + 8, targetSize.Y + 8)
				navRing.Visible = true
			else
				navRing.Visible = false
			end
		end
	end)

	-- keybind list (shared by all windows; created once)
	local keybindFrame = Lib.KeybindFrame
	if not keybindFrame or not keybindFrame.Parent then
		keybindFrame = Create("Frame", {
			Name = "Keybinds",
			Position = UDim2.new(0, 18, 0.5, -60),
			Size = UDim2.fromOffset(200, 0),
			AutomaticSize = AUTO_Y,
			Visible = false,
			ZIndex = 120,
			Theme = { BackgroundColor3 = "Section" },
			Parent = gui,
		}, { Corner(10), Padding(10, 12, 10, 12), List(6) })
		Stroke().Parent = keybindFrame
		local keybindHeader = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = keybindFrame,
		})
		local headerIcon, setHeaderColor = MakeIcon(keybindHeader, "keyboard", 14, 10, 2)
		headerIcon.AnchorPoint = Vector2.new(0, 0.5)
		headerIcon.Position = UDim2.fromScale(0, 0.5)
		setHeaderColor(Lib.Theme.Accent, 0)
		Label({
			Position = UDim2.fromOffset(22, 0),
			Size = UDim2.new(1, -22, 1, 0),
			Text = "Keybinds",
			FontFace = GetFont(W_SEMI),
			TextSize = 14,
			Parent = keybindHeader,
		})
		local keybindList = Create("Frame", {
			Name = "List",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = AUTO_Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Parent = keybindFrame,
		}, { List(2) })
		Label({
			Name = "Empty",
			Size = UDim2.new(1, 0, 0, 20),
			Text = "No keybinds set",
			TextSize = 12,
			LayoutOrder = 0,
			Theme = { TextColor3 = "TextMuted" },
			Parent = keybindList,
		})
		local dragFrom, frameFrom
		OnDrag(window, keybindHeader, function(position)
			dragFrom = position
			frameFrom = keybindFrame.Position
		end, function(position)
			local delta = position - dragFrom
			keybindFrame.Position = UDim2.new(frameFrom.X.Scale, frameFrom.X.Offset + delta.X, frameFrom.Y.Scale, frameFrom.Y.Offset + delta.Y)
		end)
		Lib.KeybindFrame = keybindFrame
		RefreshKeybindList()
	end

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
	window._dragHandlers = { beginDrag, moveDrag }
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
		if os.clock() - Lib._lastCapture < 0.1 then
			return
		end
		for _, keybind in ipairs(Keybinds) do
			if keybind.Listening then
				return
			end
		end
		local gamepadKey = window.GamepadToggleKey
		if gamepadKey and input.KeyCode == gamepadKey then
			window:Toggle()
			if window.Visible then
				task.delay(0.15, function()
					if window.Visible and not window._navObject then
						window._navActive = true
						window:_navMove(1)
					end
				end)
			end
			return
		end
		local toggleKey = window.ToggleKey
		local picker = Lib.ToggleKeybind
		if type(picker) == "table" and picker.Type == "KeyPicker" then
			toggleKey = picker._key
		end
		if toggleKey then
			local matches
			if toggleKey.EnumType == Enum.KeyCode then
				matches = input.KeyCode == toggleKey
			else
				matches = input.UserInputType == toggleKey
			end
			if matches then
				window:Toggle()
				return
			end
		end
		local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		if input.KeyCode == Enum.KeyCode.F and window.Visible and search.Visible and ctrl then
			task.delay(0.05, function()
				searchBox:CaptureFocus()
			end)
		elseif input.KeyCode == Enum.KeyCode.K and ctrl and window.CommandPalette and not window._palette then
			task.delay(0.05, function()
				window:OpenPalette()
			end)
		elseif window.Visible and not window._palette and not window._dialog and History.IsShortcut(input) then
			local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
			if input.KeyCode == Enum.KeyCode.Y or shift then
				Lib:Redo()
			else
				Lib:Undo()
			end
		end
	end)

	Connect(window, UserInputService.InputChanged, function(input)
		if window._navActive and not window._dialog and input.UserInputType == MOVE and input.Delta.Magnitude > 2 then
			window:_navFocus(nil)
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
				ToHex(Lib.Theme.Accent),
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

	-- seasonal effects
	Connect(window, RunService.RenderStepped, function(delta)
		StepEffects(window, delta)
	end)
	Connect(window, UserInputService.InputBegan, function(input)
		if not Lib.Effects.ClickBurst or Lib.LowEffects or not window.Visible or not IsClick(input) then
			return
		end
		local position = PointerPosition(input)
		local corner = ScreenPosition(main)
		local far = corner + main.AbsoluteSize
		if position.X > corner.X and position.Y > corner.Y and position.X < far.X and position.Y < far.Y then
			ClickBurst(window, position)
		end
	end)

	AddHook(window, function()
		if window._setPageIconColor then
			window._setPageIconColor(Lib.Theme.Accent, 0.3)
		end
		window:_renderCrumbs()
	end)
	if opts.SidebarCollapsed then
		window:SetSidebarCollapsed(true, true)
	end

	table.insert(Lib.Windows, window)
	SyncEffects(window)
	window:_setNotifySide(opts.NotifySide or Lib.NotifySide)

	if window.Visible then
		window:_animate(true)
	end

	local loading = opts.LoadingScreen
	if loading then
		local loadOpts = type(loading) == "table" and loading or {}
		local loader = Lib:CreateLoader({
			Title = loadOpts.Title or window.Title,
			TitleAccent = loadOpts.TitleAccent or window.TitleAccent,
			LogoText = loadOpts.LogoText or logoString,
			Subtitle = loadOpts.Subtitle,
			Dim = loadOpts.Dim,
			Backdrop = loadOpts.Backdrop,
		})
		window.Loader = loader
		loader:Run(loadOpts.Steps, loadOpts.Duration, function()
			window.Loader = nil
			if opts.AutoShow ~= false and not window._destroyed then
				window:SetVisible(true)
			end
		end)
	end
	return window
end

function Window:_unscale(value)
	return value / math.max(self._scale.Scale, 0.01)
end

function Window:_animate(visible)
	local holder = self._holder
	local main = self._main
	local fader = self._fader
	self._animToken = self._animToken + 1
	local token = self._animToken

	-- fade through the CanvasGroup, then hand the window back to a normal Frame
	if main.Parent ~= fader then
		fader.GroupTransparency = 0
		main.Parent = fader
	end
	fader.Visible = true

	if visible then
		holder.Visible = true
		Tween(self._scale, { Scale = self._baseScale }, 0.4, Enum.EasingStyle.Quint)
		Tween(fader, { GroupTransparency = 0 }, 0.3)
		Tween(self._outline, { Transparency = 0 }, 0.3)
		Tween(self._shadow, { ImageTransparency = Lib.ShadowTransparency }, 0.4)
		self._renderBorder(0.6)
		task.delay(0.32, function()
			if token == self._animToken and self.Visible and holder.Parent then
				main.Parent = holder
				fader.Visible = false
			end
		end)
	else
		Tween(self._scale, { Scale = self._baseScale * 0.94 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		Tween(fader, { GroupTransparency = 1 }, 0.2)
		Tween(self._outline, { Transparency = 1 }, 0.2)
		Tween(self._shadow, { ImageTransparency = 1 }, 0.2)
		self._renderBorder(0.2)
		self._tooltip.Visible = false
		ClosePopup()
		task.delay(0.22, function()
			if token == self._animToken and not self.Visible and holder.Parent then
				holder.Visible = false
			end
		end)
	end
	self:_bindNav(visible)
	if not visible then
		self:ClosePalette()
		self:_navFocus(nil)
		if self._dialog then
			self._dialog.Close(nil)
		end
	end
	if Lib._keybindControl and Lib.KeybindFrame then
		Lib.KeybindFrame.Visible = visible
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

function Window:SetFolderCallback(fn)
	self.FolderCallback = fn
end

function Window:SetTitle(titleText, accentText)
	self.Title = titleText or self.Title
	self.TitleAccent = accentText or self.TitleAccent
	self._renderTitle()
	self:_renderCrumbs()
end

function Window:SetSubtitle(text)
	self._subtitle.Text = tostring(text)
end
Window.SetFooter = Window.SetSubtitle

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

function Window:SetCornerRadius(value)
	for _, corner in ipairs(self._corners) do
		corner.CornerRadius = UDim.new(0, value)
	end
end

function Window:SetAlwaysOnTop(value)
	self.AlwaysOnTop = value and true or false
	self._gui.DisplayOrder = self.AlwaysOnTop and 999 or 50
end

function Window:_setNotifySide(side)
	local left = string.lower(tostring(side)) == "left"
	self._notifyLeft = left
	local holder = self._notifyHolder
	holder.AnchorPoint = left and Vector2.new(0, 1) or Vector2.new(1, 1)
	holder.Position = left and UDim2.new(0, 18, 1, -18) or UDim2.new(1, -18, 1, -18)
	local layout = holder:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.HorizontalAlignment = left and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right
	end
end

function Window:_fadeCover()
	self._cover.BackgroundTransparency = 0
	Tween(self._cover, { BackgroundTransparency = 1 }, 0.35)
end

-- text may be a string or a function returning a string
function Window:_attachTooltip(target, text)
	local hovering = false
	Connect(self, target.MouseEnter, function()
		hovering = true
		self._tipToken = self._tipToken + 1
		local token = self._tipToken
		task.delay(0.35, function()
			local value = text
			if type(text) == "function" then
				value = text()
			end
			if hovering and token == self._tipToken and self.Visible and value then
				self._tooltipLabel.Text = tostring(value)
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
					and (sectionMatch or string.find(string.lower(entry.Object.Text or ""), query, 1, true) ~= nil)
				entry.Frame.Visible = visible
				if visible then
					any = true
				end
			end
			-- a match inside nested settings shows its toggle and opens the group
			for _, entry in ipairs(section.Elements) do
				local nested = entry.Section
				while nested and nested._owner do
					if query == "" or sectionMatch then
						if nested._peeked then
							nested:_peek(false)
						end
					elseif entry.Frame.Visible and not nested._owner.Hidden then
						nested._owner._frame.Visible = true
						if not nested._peeked then
							nested:_peek(true)
						end
					end
					nested = nested._parent
				end
			end
			section.Frame.Visible = (not section.Hidden) and (query == "" or sectionMatch or any)
		end
	end
end

-- groupboxes fade in one after another when a page opens
local function RevealSections(sub)
	if not sub or Lib.StaggerAnimations == false or Lib.LowEffects then
		return
	end
	local delay = 0
	for _, section in ipairs(sub.Sections) do
		local frame = section._card or section.Frame
		if frame and frame.Visible and section.Frame.Visible then
			local cover = Create("Frame", {
				Name = "Reveal",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Lib.Theme.Background,
				ZIndex = 40,
				Parent = frame,
			}, { Corner(10) })
			task.delay(delay, function()
				if cover.Parent then
					Tween(cover, { BackgroundTransparency = 1 }, 0.32)
				end
			end)
			task.delay(delay + 0.34, function()
				cover:Destroy()
			end)
			delay = math.min(delay + 0.045, 0.3)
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

	-- page icon
	for _, child in ipairs(self._pageIcon:GetChildren()) do
		if not child:IsA("UICorner") then
			child:Destroy()
		end
	end
	local icon, setColor = MakeIcon(self._pageIcon, tab.Icon, 16, 10, 2)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	setColor(Lib.Theme.Accent, 0)
	self._setPageIconColor = setColor

	-- pinned tabs have their own pill at the bottom of the sidebar
	local highlight = tab._pinned and self._pinnedHighlight or self._tabHighlight
	local other = tab._pinned and self._tabHighlight or self._pinnedHighlight
	other.Visible = false
	local snap = instant
	if not highlight.Visible then
		highlight.Visible = true
		snap = true
		if not previous then
			instant = true
		end
	end
	self._pillTween = Animate(highlight, { Position = UDim2.fromOffset(12, self:_tabY(tab)) }, snap and 0 or 0.38)
	-- only the open tab shows its sub-tabs in the sidebar
	for _, item in ipairs(self.Tabs) do
		item:_setTree(item == tab, instant)
	end
	for _, sub in ipairs(tab.SubTabs) do
		if sub._render then
			sub._render(instant)
		end
	end
	self:_syncTopbar()

	local pageTitle = self._pageTitle
	pageTitle.Text = tab.Name
	if not instant then
		pageTitle.TextTransparency = 1
		pageTitle.Position = UDim2.fromOffset(self._titleX + 8, 25)
		Tween(pageTitle, { TextTransparency = 0, Position = UDim2.fromOffset(self._titleX, 25) }, 0.35)
		self:_fadeCover()
		tab.Page.Position = UDim2.fromOffset(0, 12)
		Tween(tab.Page, { Position = UDim2.fromOffset(0, 0) }, 0.4)
		RevealSections(tab.ActiveSubTab)
	end
	task.defer(function()
		tab:_snapHighlight(true)
	end)
	self:_applySearch()
	self:_renderCrumbs()
end

-- the top bar shows either the open tab's sub-tabs or its title
function Window:_syncTopbar()
	local active = self.ActiveTab
	local tabs = self.TopTabs and active ~= nil and active._hasSubTabs == true
	if self.TopTabs then
		for _, tab in ipairs(self.Tabs) do
			tab.SubBar.Visible = tabs and tab == active
		end
	end
	self._pageIcon.Visible = not tabs
	self._pageTitle.Visible = not tabs
	self._crumbs.Visible = not tabs
end

-- the text in the middle of the status bar (the game's name by default)
function Window:SetStatus(text)
	self._statusSet = true
	if self._statusLabel then
		self._statusLabel.Text = tostring(text or "")
	end
	return self
end

-- y of a tab button inside the sidebar list (where the pill goes)
function Window:_tabY(tab)
	local container = tab._pinned and self._pinnedArea or self._tabHolder.Parent
	local canvas = container:IsA("ScrollingFrame") and container.CanvasPosition.Y or 0
	return (tab._button.AbsolutePosition.Y - container.AbsolutePosition.Y) * self:_unscale(1) + canvas
end

function Window:_nextSidebarOrder()
	self._sidebarOrder = self._sidebarOrder + 1
	return self._sidebarOrder
end

-- a small heading between tabs in the sidebar ("MAIN", "MISC"); a thin line when folded
function Window:AddSidebarSection(text)
	local collapsed = self.SidebarCollapsed == true
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextSidebarOrder(),
		Parent = self._tabHolder,
	})
	local label = Label({
		Position = UDim2.fromOffset(9, 7),
		Size = UDim2.new(1, -9, 0, 14),
		Text = tostring(text or ""),
		TextSize = 12,
		FontFace = GetFont(W_SEMI),
		TextTransparency = collapsed and 1 or 0,
		Visible = not collapsed,
		Theme = { TextColor3 = "TextMuted" },
		Parent = holder,
	})
	Create("Frame", {
		Position = UDim2.fromOffset(2, 25),
		Size = UDim2.new(1, -4, 0, 1),
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = holder,
	})
	table.insert(self._sidebarTexts, label)
	return {
		Frame = holder,
		Label = label,
		SetText = function(_, value)
			label.Text = tostring(value)
		end,
	}
end
Window.AddTabSection = Window.AddSidebarSection

-- fold the sidebar to icons only (tab names show as tooltips) or open it again
function Window:SetSidebarCollapsed(collapsed, instant)
	collapsed = collapsed and true or false
	self.SidebarCollapsed = collapsed
	local width = collapsed and 68 or self._sidebarWidth
	local time = instant and 0 or 0.38
	Animate(self._sidebar, { Size = UDim2.new(0, width, 1, 0) }, time)
	Animate(self._content, { Position = UDim2.fromOffset(width, 0), Size = UDim2.new(1, -width, 1, 0) }, time)
	self._foldToken = (self._foldToken or 0) + 1
	local token = self._foldToken
	for _, label in ipairs(self._sidebarTexts) do
		if label.Parent then
			if collapsed then
				Animate(label, { TextTransparency = 1 }, instant and 0 or 0.12)
			else
				label.Visible = true
				Animate(label, { TextTransparency = 0 }, instant and 0 or 0.32)
			end
		end
	end
	for _, tab in ipairs(self.Tabs) do
		tab:_setTree(tab.Expanded == true, instant)
	end
	self:_touch()
	local function settle()
		if token == self._foldToken then
			for _, label in ipairs(self._sidebarTexts) do
				if label.Parent then
					label.Visible = not collapsed
				end
			end
		end
	end
	if instant then
		settle()
	elseif collapsed then
		task.delay(0.14, settle)
	end
	return self
end

function Window:ToggleSidebar()
	return self:SetSidebarCollapsed(not self.SidebarCollapsed)
end

-- rebuilds the breadcrumb in the top bar
function Window:_renderCrumbs()
	local holder = self._crumbs
	if not holder then
		return
	end
	for _, child in ipairs(holder:GetChildren()) do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
	local theme = Lib.Theme
	local tab = self.ActiveTab
	local function toTop()
		local sub = tab and tab.ActiveSubTab
		if sub then
			Tween(sub.Page, { CanvasPosition = Vector2.new(0, 0) }, 0.3)
		end
	end
	local parts = {}
	local root = tostring(self.Title or "") .. tostring(self.TitleAccent or "")
	if root ~= "" then
		table.insert(parts, { root, function()
			if self.Tabs[1] then
				self:SelectTab(self.Tabs[1])
			end
		end })
	end
	if tab then
		table.insert(parts, { tab.Name, function()
			local first = tab.SubTabs[1]
			if first and tab.ActiveSubTab ~= first then
				first:Select()
			else
				toTop()
			end
		end })
		local sub = tab.ActiveSubTab
		if sub and sub.Button then
			table.insert(parts, { sub.Name, toTop })
		end
	end
	for index, part in ipairs(parts) do
		if index > 1 then
			Label({
				Size = UDim2.fromOffset(0, 14),
				AutomaticSize = AUTO_X,
				Text = "›",
				TextSize = 13,
				LayoutOrder = index * 2 - 1,
				Theme = { TextColor3 = "TextMuted" },
				Parent = holder,
			})
		end
		local last = index == #parts
		local color = last and theme.TextDim or theme.TextMuted
		local button = Create("TextButton", {
			Size = UDim2.fromOffset(0, 14),
			AutomaticSize = AUTO_X,
			BackgroundTransparency = 1,
			Text = part[1],
			TextSize = 12,
			FontFace = GetFont(last and W_SEMI or W_MED),
			TextColor3 = color,
			LayoutOrder = index * 2,
			Parent = holder,
		})
		button.MouseEnter:Connect(function()
			Tween(button, { TextColor3 = Lib.Theme.Text }, 0.12)
		end)
		button.MouseLeave:Connect(function()
			Tween(button, { TextColor3 = color }, 0.12)
		end)
		button.Activated:Connect(part[2])
	end
end

local NOTIFY_ICONS = { Info = "info", Success = "circle-check", Warning = "triangle-alert", Error = "octagon-alert" }

function Window:_renderBadge()
	local badge = self._bellBadge
	if badge then
		badge.Visible = self._unread > 0
		badge.Text = self._unread > 9 and "9+" or tostring(self._unread)
	end
end

function Window:_pushHistory(title, content, icon, colorKey)
	local text = string.gsub(tostring(content or ""), "<[^>]+>", "")
	table.insert(self.NotificationHistory, 1, {
		Title = tostring(title), Content = text, Icon = icon, Color = colorKey, Time = os.date("%H:%M"),
	})
	if #self.NotificationHistory > 40 then
		table.remove(self.NotificationHistory)
	end
	self._unread = self._unread + 1
	self:_renderBadge()
end

function Window:ClearNotificationHistory()
	self.NotificationHistory = {}
	self._unread = 0
	self:_renderBadge()
end

-- the list behind the bell: everything that was shown this session, newest first
function Window:ToggleNotificationHistory()
	local bell = self._bell
	if self._historyPopup and self._historyPopup.Parent then
		ClosePopup()
		return
	end
	if not bell then
		return
	end
	self._unread = 0
	self:_renderBadge()
	local window = self
	local history = self.NotificationHistory
	local listHeight = math.clamp(#history * 50, 50, 300)
	local popup = Create("Frame", {
		Size = UDim2.fromOffset(290, listHeight + 48),
		BackgroundTransparency = 1,
		ZIndex = 300,
		Parent = self._gui,
	})
	local scale = Create("UIScale", { Parent = popup })
	local shadow = PopupShadow(popup)
	local card = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		Active = true,
		Theme = { BackgroundColor3 = "Section" },
		Parent = popup,
	}, { Corner(10) })
	Stroke().Parent = card
	Label({
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -80, 0, 40),
		Text = "Notifications",
		FontFace = GetFont(W_SEMI),
		Parent = card,
	})
	local clear = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(52, 24),
		Text = "Clear",
		TextSize = 12,
		Visible = #history > 0,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "TextDim" },
		Parent = card,
	}, { Corner(6) })
	clear.Activated:Connect(function()
		window:ClearNotificationHistory()
		ClosePopup()
	end)
	local list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(6, 40),
		Size = UDim2.new(1, -12, 0, listHeight),
		BackgroundTransparency = 1,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.fromOffset(0, #history * 50),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Theme = { ScrollBarImageColor3 = "Stroke" },
		Parent = card,
	}, { List(0) })
	if #history == 0 then
		Label({
			Size = UDim2.new(1, 0, 0, 50),
			Text = "Nothing yet",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Center,
			Theme = { TextColor3 = "TextMuted" },
			Parent = list,
		})
	end
	for index, item in ipairs(history) do
		local row = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 50),
			BackgroundTransparency = 1,
			LayoutOrder = index,
			Parent = list,
		})
		local tile = Create("Frame", {
			Position = UDim2.fromOffset(8, 10),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 0.84,
			Theme = { BackgroundColor3 = item.Color },
			Parent = row,
		}, { Corner(8) })
		local icon, setColor = MakeIcon(tile, item.Icon, 15, 9, 1.6)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		setColor(Lib.Theme[item.Color], 0)
		local hasText = item.Content ~= ""
		Label({
			Position = UDim2.fromOffset(46, hasText and 7 or 16),
			Size = UDim2.new(1, -98, 0, 18),
			Text = item.Title,
			TextSize = 13,
			FontFace = GetFont(W_SEMI),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
		Label({
			Position = UDim2.fromOffset(46, 25),
			Size = UDim2.new(1, -56, 0, 16),
			Text = item.Content,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Theme = { TextColor3 = "TextDim" },
			Parent = row,
		})
		Label({
			Position = UDim2.new(1, -50, 0, 7),
			Size = UDim2.fromOffset(42, 18),
			Text = item.Time,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			Theme = { TextColor3 = "TextMuted" },
			Parent = row,
		})
	end
	local function place()
		local factor = window._scale.Scale
		scale.Scale = factor
		local width = 290 * factor
		local corner = ScreenPosition(bell)
		local x = corner.X + bell.AbsoluteSize.X - width
		local screen = window._gui.AbsoluteSize
		popup.Position = UDim2.fromOffset(math.clamp(x, 8, math.max(8, screen.X - width - 8)), corner.Y + bell.AbsoluteSize.Y + 8)
	end
	self._historyPopup = popup
	local follow
	OpenPopup(popup, function()
		follow:Disconnect()
		popup:Destroy()
	end, { bell })
	place()
	Tween(shadow, { ImageTransparency = 0.45 }, 0.2)
	follow = RunService.RenderStepped:Connect(place)
end

function Window:Notify(opts, duration)
	if type(opts) ~= "table" then
		opts = { Content = tostring(opts), Duration = duration }
	end
	local theme = Lib.Theme
	local kind = opts.Type or "Info"
	local colorKey = ({ Success = "Success", Warning = "Warning", Error = "Error" })[kind] or "Accent"
	local time = opts.Duration or opts.Time or duration
	if type(time) ~= "number" then
		time = 4
	end
	local persist = opts.Persist == true or time <= 0 or time == math.huge
	local content = opts.Content or opts.Description or opts.Text
	if opts.History ~= false then
		self:_pushHistory(opts.Title or "Notification", content, opts.Icon or NOTIFY_ICONS[kind] or "info", colorKey)
	end
	local left = self._notifyLeft
	local offscreen = left and UDim2.new(-1, -30, 0, 0) or UDim2.new(1, 30, 0, 0)

	self._notifyOrder = self._notifyOrder + 1
	local wrapper = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._notifyOrder,
		Parent = self._notifyHolder,
	})
	-- faint cards peeking out behind this one when older notifications are folded away
	local ghosts = {}
	for index = 2, 1, -1 do
		local ghost = Create("Frame", {
			Position = UDim2.fromOffset(8 * index, -5 * index),
			Size = UDim2.new(1, -16 * index, 0, 18),
			BackgroundTransparency = 0.1 + 0.25 * index,
			Visible = false,
			ZIndex = 3 - index,
			Theme = { BackgroundColor3 = "Section" },
			Parent = wrapper,
		}, { Corner(10) })
		Stroke("Stroke", 1, 0.3).Parent = ghost
		ghosts[index] = ghost
	end
	local card = Create("TextButton", {
		Position = offscreen,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		ZIndex = 3,
		Theme = { BackgroundColor3 = "Section" },
		Parent = wrapper,
	}, { Corner(12) })
	Stroke().Parent = card
	local body = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = card,
	}, { Padding(12, 14, 14, 12), List(10) })

	-- icon tile + title / text
	local header = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = body,
	})
	local tile = Create("Frame", {
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = theme[colorKey],
		BackgroundTransparency = 0.84,
		Parent = header,
	}, { Corner(9) })
	local icon, setIconColor = MakeIcon(tile, opts.Icon or NOTIFY_ICONS[kind] or "info", 16, 10, 2)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	setIconColor(theme[colorKey], 0)
	local column = Create("Frame", {
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -42, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = header,
	}, { List(3), Padding(content and content ~= "" and 0 or 6, 0, 0, 0) })
	Label({
		Size = UDim2.new(1, 0, 0, 18),
		Text = opts.Title or "Notification",
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 1,
		Parent = column,
	})
	if content and content ~= "" then
		Label({
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = AUTO_Y,
			Text = tostring(content),
			TextSize = 13,
			TextWrapped = true,
			RichText = true,
			LayoutOrder = 2,
			Theme = { TextColor3 = "TextDim" },
			Parent = column,
		})
	end

	local close
	local buttons = opts.Buttons
	if type(buttons) == "table" and #buttons > 0 then
		local row = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			Parent = body,
		}, { List(6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center), Padding(0, 0, 0, 42) })
		for index, info in ipairs(buttons) do
			if type(info) ~= "table" then
				info = { Text = tostring(info) }
			end
			local primary = info.Style == "Primary" or (info.Style == nil and index == 1)
			local button = Create("TextButton", {
				Size = UDim2.fromOffset(0, 26),
				AutomaticSize = AUTO_X,
				Text = tostring(info.Text or "OK"),
				TextSize = 12,
				FontFace = GetFont(W_SEMI),
				LayoutOrder = index,
				Theme = {
					BackgroundColor3 = primary and "Accent" or "Element",
					TextColor3 = primary and "Knob" or "Text",
				},
				Parent = row,
			}, { Corner(7), Padding(0, 11, 0, 11) })
			local surface = button
			if primary then
				surface = GradientButton(button, 7)
			else
				Stroke().Parent = button
			end
			button.MouseEnter:Connect(function()
				Tween(surface, { BackgroundTransparency = 0.15 }, 0.12)
			end)
			button.MouseLeave:Connect(function()
				Tween(surface, { BackgroundTransparency = 0 }, 0.12)
			end)
			button.Activated:Connect(function()
				SafeCall(info.Callback or info.Func)
				if not info.KeepOpen then
					close()
				end
			end)
		end
	end

	-- thin timer line along the bottom edge
	local track = Create("Frame", {
		Position = UDim2.new(0, 14, 1, -2),
		Size = UDim2.new(1, -28, 0, 2),
		BackgroundTransparency = 0.4,
		Visible = not persist,
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Element" },
		Parent = card,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = theme[colorKey],
		Parent = track,
	}, { Round() })
	if colorKey == "Accent" then
		AccentFill(fill, 0)
	end

	Tween(card, { Position = UDim2.fromScale(0, 0) }, 0.45, Enum.EasingStyle.Quint)
	if not persist then
		Tween(fill, { Size = UDim2.fromScale(0, 1) }, time, Enum.EasingStyle.Linear)
	end

	local entry = { Wrapper = wrapper, Ghosts = ghosts }
	local closed = false
	close = function()
		if closed then
			return
		end
		closed = true
		local index = table.find(self._notifications, entry)
		if index then
			table.remove(self._notifications, index)
			self:_layoutNotifications()
		end
		if not wrapper.Visible then
			wrapper:Destroy()
			return
		end
		for _, ghost in pairs(ghosts) do
			ghost.Visible = false
		end
		Tween(card, { Position = offscreen }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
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
	entry.Close = close
	table.insert(self._notifications, entry)
	self:_layoutNotifications()

	card.Activated:Connect(close)
	if not persist then
		task.delay(time, close)
	end

	return { Close = close, Destroy = close }
end

function Window:Dialog(opts)
	return ShowDialog(self, opts)
end

function Window:Confirm(opts)
	return ShowConfirm(self, opts)
end

function Window:_layoutNotifications()
	local list = self._notifications
	local max = math.max(1, tonumber(Lib.MaxNotifications) or 4)
	local hidden = math.max(0, #list - max)
	if hidden == 0 then
		self._notifyExpanded = false
	end
	for index, entry in ipairs(list) do
		entry.Wrapper.Visible = self._notifyExpanded or index > hidden
		-- the oldest card still shown gets the folded ones peeking out behind it
		local top = not self._notifyExpanded and index == hidden + 1
		for depth, ghost in pairs(entry.Ghosts) do
			ghost.Visible = top and hidden >= depth
		end
	end
	self._notifyMore.Visible = hidden > 0
	self._notifyMoreButton.Text = self._notifyExpanded and "Show less" or ("+" .. hidden .. " more")
end

--==============================================================================
-- Command palette (Ctrl+K): search every element in every tab and jump to it
--==============================================================================

local PALETTE_ICONS = {
	SubTab = "panels-top-left", Toggle = "toggle-right", Slider = "sliders-horizontal",
	RangeSlider = "sliders-horizontal", Dropdown = "list", Button = "mouse-pointer-click",
	KeyPicker = "keyboard", ColorPicker = "palette", Input = "pencil", Segmented = "layout-list",
	ProgressBar = "gauge", Viewport = "box", Stages = "activity",
}
local PALETTE_KINDS = {
	Tab = "Tab", SubTab = "Page", KeyPicker = "Keybind", ColorPicker = "Colour",
	RangeSlider = "Range", ProgressBar = "Progress", Segmented = "Picker", Viewport = "Preview",
}
local PALETTE_SKIP = { Stats = true, Label = true, Paragraph = true, Divider = true, Image = true }
local PALETTE_ROWS = 8

-- every tab, page and element of the window, with a readable path
function Window:_paletteIndex()
	local items = {}
	for _, tab in ipairs(self.Tabs) do
		table.insert(items, { Kind = "Tab", Name = tab.Name, Path = "", Icon = tab.Icon, Tab = tab })
		for _, sub in ipairs(tab.SubTabs) do
			local named = sub.Button ~= nil
			if named then
				table.insert(items, { Kind = "SubTab", Name = sub.Name, Path = tab.Name, Icon = sub.Icon or "panels-top-left", Tab = tab, Sub = sub })
			end
			for _, group in ipairs(sub.Sections) do
				local seen = {}
				for _, entry in ipairs(group.Elements) do
					local objects = entry.Object._navGroup or { entry.Object }
					for _, object in ipairs(objects) do
						local text = string.gsub(tostring(object.Text or ""), "<[^>]+>", "")
						if not seen[object] and not object._mirrorOf and not PALETTE_SKIP[object.Type] and not object.Hidden and text ~= "" then
							seen[object] = true
							local owner = entry.Section or group
							local path = { tab.Name }
							if named then
								table.insert(path, sub.Name)
							end
							table.insert(path, group.Name)
							if owner ~= group and owner.Name then
								table.insert(path, owner.Name)
							end
							table.insert(items, {
								Kind = object.Type,
								Name = text,
								Path = table.concat(path, "  ›  "),
								Icon = PALETTE_ICONS[object.Type] or "circle-dot",
								Tab = tab,
								Sub = named and sub or nil,
								Group = group,
								Owner = owner,
								Object = object,
								Frame = entry.Frame,
							})
						end
					end
				end
			end
		end
	end
	return items
end

-- higher is better; 0 means no match
local function PaletteScore(item, query)
	if query == "" then
		return (item.Kind == "Tab" or item.Kind == "SubTab") and 1 or 0
	end
	local name = string.lower(item.Name)
	local bonus = (item.Kind == "Tab" or item.Kind == "SubTab") and 5 or 0
	if string.sub(name, 1, #query) == query then
		return 100 + bonus
	end
	local at = string.find(name, query, 1, true)
	if at then
		local before = string.sub(name, at - 1, at - 1)
		return (before == " " or before == "-" or before == "_") and 80 + bonus or 60 + bonus
	end
	if string.find(string.lower(item.Path), query, 1, true) then
		return 30
	end
	-- every letter in order ("inf jmp" finds "Infinite Jump")
	local position = 1
	for index = 1, #query do
		local char = string.sub(query, index, index)
		if char ~= " " then
			local found = string.find(name, char, position, true)
			if not found then
				return 0
			end
			position = found + 1
		end
	end
	return 15
end

-- a short live value for the right side of a result
local function PaletteValue(item)
	local object = item.Object
	if not object then
		return PALETTE_KINDS[item.Kind] or item.Kind
	end
	local value = object.Value
	if object.Type == "Toggle" then
		return value and "On" or "Off"
	elseif object.Type == "Slider" then
		return tostring(value)
	elseif object.Type == "Dropdown" and not object.Multi and value ~= nil then
		return tostring(value)
	elseif object.Type == "Segmented" then
		return tostring(value)
	elseif object.Type == "KeyPicker" then
		return tostring(value)
	end
	return PALETTE_KINDS[object.Type] or object.Type
end

function Window:ClosePalette()
	local palette = self._palette
	if not palette then
		return
	end
	self._palette = nil
	palette.Close()
end

function Window:TogglePalette()
	if self._palette then
		self:ClosePalette()
	else
		self:OpenPalette()
	end
end

function Window:OpenPalette(query)
	if self._palette or self.CommandPalette == false then
		return
	end
	if not self.Visible then
		self:SetVisible(true)
	end
	ClosePopup()
	local window = self
	local theme = Lib.Theme
	local index = self:_paletteIndex()
	local connections = {}

	local backdrop = Create("TextButton", {
		Name = "Palette",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 500,
		Parent = self._gui,
	})
	local card = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.16, 0),
		Size = UDim2.fromOffset(540, 0),
		AutomaticSize = AUTO_Y,
		Active = true,
		ZIndex = 501,
		Theme = { BackgroundColor3 = "Section" },
		Parent = backdrop,
	}, { Corner(14), Create("UIScale", { Scale = self._scale.Scale }) })
	Stroke().Parent = card
	local cardScale = Create("UIScale", { Scale = 1 })
	local inner = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		ZIndex = 502,
		Parent = card,
	}, { List(0), cardScale })

	-- search row
	local searchRow = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 502,
		Parent = inner,
	})
	local searchIcon, setSearchColor = MakeIcon(searchRow, "search", 17, 11, 2)
	searchIcon.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Position = UDim2.new(0, 18, 0.5, 0)
	searchIcon.ZIndex = 503
	setSearchColor(theme.Accent, 0)
	local box = Create("TextBox", {
		Position = UDim2.fromOffset(48, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Text = query or "",
		PlaceholderText = "Search every tab, page and setting...",
		ClearTextOnFocus = false,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 503,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" },
		Parent = searchRow,
	})
	local escChip = Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(38, 22),
		Text = "Esc",
		TextSize = 11,
		FontFace = GetFont(W_SEMI),
		ZIndex = 503,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "TextDim" },
		Parent = searchRow,
	}, { Corner(6) })
	Stroke().Parent = escChip
	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		LayoutOrder = 2,
		ZIndex = 502,
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = inner,
	})

	-- results
	local list = Create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		LayoutOrder = 3,
		ZIndex = 502,
		Theme = { ScrollBarImageColor3 = "Stroke" },
		Parent = inner,
	}, { List(2), Padding(6, 8, 6, 8) })
	local empty = Label({
		Size = UDim2.new(1, 0, 0, 44),
		Text = "Nothing matches",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		LayoutOrder = 4,
		ZIndex = 502,
		Theme = { TextColor3 = "TextMuted" },
		Parent = inner,
	})
	local footer = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		LayoutOrder = 5,
		ZIndex = 502,
		Parent = inner,
	})
	Label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -36, 1, 0),
		Text = "Up / Down to move   ·   Enter to open   ·   Esc to close",
		TextSize = 11,
		ZIndex = 503,
		Theme = { TextColor3 = "TextMuted" },
		Parent = footer,
	})

	local rows, results, selected = {}, {}, 1
	local function renderSelection(scroll)
		local current = Lib.Theme
		for position, row in ipairs(rows) do
			local on = position == selected
			Tween(row.Button, { BackgroundTransparency = on and 0 or 1 }, 0.1)
			Tween(row.Bar, { BackgroundTransparency = on and 0 or 1 }, 0.1)
			row.SetIcon(on and current.Knob or current.TextDim, 0.1)
			Tween(row.Tile, { BackgroundTransparency = on and 1 or 0 }, 0.1)
			Tween(row.TileFill, { BackgroundTransparency = on and 0 or 1 }, 0.1)
		end
		local row = rows[selected]
		if scroll and row then
			local factor = window:_unscale(1)
			local canvas = list.CanvasPosition.Y
			local top = (row.Button.AbsolutePosition.Y - list.AbsolutePosition.Y) * factor + canvas
			local height = row.Button.AbsoluteSize.Y * factor
			local view = list.AbsoluteSize.Y * factor
			if top < canvas then
				list.CanvasPosition = Vector2.new(0, math.max(0, top - 6))
			elseif top + height > canvas + view then
				list.CanvasPosition = Vector2.new(0, top + height - view + 6)
			end
		end
	end

	local function rebuild()
		for _, row in ipairs(rows) do
			row.Button:Destroy()
		end
		rows = {}
		local text = string.lower(box.Text or "")
		text = string.gsub(text, "^%s+", "")
		text = string.gsub(text, "%s+$", "")
		local scored = {}
		for order, item in ipairs(index) do
			local score = PaletteScore(item, text)
			if score > 0 then
				table.insert(scored, { Item = item, Score = score, Order = order })
			end
		end
		table.sort(scored, function(a, b)
			if a.Score ~= b.Score then
				return a.Score > b.Score
			end
			return a.Order < b.Order
		end)
		results = {}
		for position = 1, math.min(#scored, 50) do
			table.insert(results, scored[position].Item)
		end
		local current = Lib.Theme
		for position, item in ipairs(results) do
			local button = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 44),
				BackgroundTransparency = 1,
				LayoutOrder = position,
				ZIndex = 503,
				Theme = { BackgroundColor3 = "Element" },
				Parent = list,
			}, { Corner(9) })
			local bar = Create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(3, 18),
				BackgroundTransparency = 1,
				ZIndex = 504,
				Parent = button,
			}, { Corner(2) })
			AccentFill(bar, 90)
			local tile = Create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(28, 28),
				ZIndex = 504,
				Theme = { BackgroundColor3 = "Element" },
				Parent = button,
			}, { Corner(8) })
			local tileFill = Create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(28, 28),
				BackgroundTransparency = 1,
				ZIndex = 505,
				Parent = button,
			}, { Corner(8) })
			AccentFill(tileFill, 45)
			local icon, setIcon = MakeIcon(button, item.Icon, 14, 9, 1.6)
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.new(0, 26, 0.5, 0)
			icon.ZIndex = 506
			setIcon(current.TextDim, 0)
			Label({
				Position = UDim2.fromOffset(52, item.Path ~= "" and 6 or 0),
				Size = UDim2.new(1, -150, 0, item.Path ~= "" and 18 or 44),
				Text = item.Name,
				TextSize = 14,
				FontFace = GetFont(W_SEMI),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 506,
				Parent = button,
			})
			if item.Path ~= "" then
				Label({
					Position = UDim2.fromOffset(52, 24),
					Size = UDim2.new(1, -150, 0, 14),
					Text = item.Path,
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 506,
					Theme = { TextColor3 = "TextMuted" },
					Parent = button,
				})
			end
			Label({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(90, 18),
				Text = PaletteValue(item),
				TextSize = 11,
				FontFace = MonoFont(),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 506,
				Theme = { TextColor3 = "TextDim" },
				Parent = button,
			})
			local row = { Button = button, Bar = bar, Tile = tile, TileFill = tileFill, SetIcon = setIcon }
			button.MouseEnter:Connect(function()
				if selected ~= position then
					selected = position
					renderSelection(false)
				end
			end)
			button.Activated:Connect(function()
				window:_jumpTo(item)
			end)
			table.insert(rows, row)
		end
		local shown = math.min(#rows, PALETTE_ROWS)
		list.Size = UDim2.new(1, 0, 0, shown > 0 and (shown * 46 + 10) or 0)
		list.CanvasPosition = Vector2.new(0, 0)
		empty.Visible = #rows == 0
		selected = 1
		renderSelection(false)
	end

	local closed = false
	local palette = {}
	function palette.Close()
		if closed then
			return
		end
		closed = true
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		if box:IsFocused() then
			box:ReleaseFocus()
		end
		Tween(backdrop, { BackgroundTransparency = 1 }, 0.15)
		Tween(cardScale, { Scale = 0.97 }, 0.15)
		card.Visible = false
		task.delay(0.16, function()
			backdrop:Destroy()
		end)
	end
	self._palette = palette

	table.insert(connections, box:GetPropertyChangedSignal("Text"):Connect(rebuild))
	table.insert(connections, backdrop.Activated:Connect(function()
		window:ClosePalette()
	end))
	table.insert(connections, UserInputService.InputBegan:Connect(function(input)
		local key = input.KeyCode
		local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		if key == Enum.KeyCode.Escape or key == Enum.KeyCode.ButtonB or (key == Enum.KeyCode.K and ctrl) then
			window:ClosePalette()
		elseif key == Enum.KeyCode.Down or key == Enum.KeyCode.DPadDown or key == Enum.KeyCode.Tab then
			if #rows > 0 then
				selected = selected % #rows + 1
				renderSelection(true)
			end
		elseif key == Enum.KeyCode.Up or key == Enum.KeyCode.DPadUp then
			if #rows > 0 then
				selected = (selected - 2) % #rows + 1
				renderSelection(true)
			end
		elseif key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter or key == Enum.KeyCode.ButtonA then
			local item = results[selected]
			if item then
				window:_jumpTo(item)
			end
		end
	end))
	-- the text box loses focus on Enter; keep it focused while the palette is open
	table.insert(connections, box.FocusLost:Connect(function()
		task.defer(function()
			if not closed and backdrop.Parent then
				box:CaptureFocus()
			end
		end)
	end))

	rebuild()
	Tween(backdrop, { BackgroundTransparency = 0.45 }, 0.2)
	cardScale.Scale = 0.96
	Tween(cardScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
	task.defer(function()
		if not closed then
			box:CaptureFocus()
			box.CursorPosition = #box.Text + 1
		end
	end)
end

-- a brief accent ring over an element (used after jumping to it)
function Window:_flash(target)
	if not target or not target.Parent then
		return
	end
	local ring = Create("Frame", {
		BackgroundTransparency = 0.88,
		ZIndex = 449,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = self._gui,
	}, { Corner(9) })
	local stroke = Create("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring })
	Bind(stroke, "Color", "Accent")
	local follow = RunService.RenderStepped:Connect(function()
		if target.Parent then
			local position, size = ScreenPosition(target), target.AbsoluteSize
			ring.Position = UDim2.fromOffset(position.X - 4, position.Y - 4)
			ring.Size = UDim2.fromOffset(size.X + 8, size.Y + 8)
		end
	end)
	task.delay(0.7, function()
		Tween(ring, { BackgroundTransparency = 1 }, 0.6)
		Tween(stroke, { Transparency = 1 }, 0.6)
	end)
	task.delay(1.35, function()
		follow:Disconnect()
		ring:Destroy()
	end)
end

-- opens the tab / page / groupbox an item lives in, scrolls to it and highlights it
function Window:_jumpTo(item)
	self:ClosePalette()
	if self._searchBox.Text ~= "" then
		self._searchBox.Text = ""
	end
	self:SelectTab(item.Tab)
	if item.Sub then
		item.Sub:Select()
	end
	local owner = item.Owner
	while owner and owner._owner do
		owner:SetExpanded(true, true)
		owner = owner._parent
	end
	if owner and owner.Tabbox and owner.Select then
		owner:Select()
	end
	local group = item.Group
	if group and group.Collapsed and group.SetCollapsed then
		group:SetCollapsed(false, true)
	end
	local object = item.Object
	if not object then
		return
	end
	local target = (object._nav and object._nav.target) or item.Frame
	task.delay(0.05, function()
		if not target or not target.Parent then
			return
		end
		local scroll = target:FindFirstAncestorWhichIsA("ScrollingFrame")
		if scroll then
			local factor = self:_unscale(1)
			local canvas = scroll.CanvasPosition.Y
			local top = (target.AbsolutePosition.Y - scroll.AbsolutePosition.Y) * factor + canvas
			local height = target.AbsoluteSize.Y * factor
			local view = scroll.AbsoluteSize.Y * factor
			local goal = math.max(0, top - (view - height) / 2)
			Tween(scroll, { CanvasPosition = Vector2.new(scroll.CanvasPosition.X, goal) }, 0.3)
		end
		if self._navActive and object._nav then
			self:_navFocus(object)
		else
			task.delay(0.12, function()
				self:_flash(target)
			end)
		end
	end)
end

--==============================================================================
-- Keyboard / gamepad navigation
--==============================================================================

local K = Enum.KeyCode
local NAV_KEYS = {
	K.Up, K.Down, K.Left, K.Right, K.Return, K.KeypadEnter, K.Backspace, K.PageUp, K.PageDown,
	K.DPadUp, K.DPadDown, K.DPadLeft, K.DPadRight,
	K.ButtonA, K.ButtonB, K.ButtonL1, K.ButtonR1, K.ButtonL2, K.ButtonR2,
}
local NAV_REPEAT = {
	[K.Up] = true, [K.Down] = true, [K.Left] = true, [K.Right] = true,
	[K.DPadUp] = true, [K.DPadDown] = true, [K.DPadLeft] = true, [K.DPadRight] = true,
}

local function IsShown(object, stopAt)
	local current = object
	while current and current ~= stopAt do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		current = current.Parent
	end
	return current == stopAt
end

-- every element on the open page that can be focused, in reading order (column by column)
function Window:_navItems()
	local tab = self.ActiveTab
	local sub = tab and (tab.ActiveSubTab or tab.SubTabs[1])
	if not sub then
		return {}
	end
	local entries = {}
	local function push(object, section)
		local nav = object._nav
		if nav and nav.target and not object.Disabled and IsShown(nav.target, sub.Page) then
			local position = nav.target.AbsolutePosition
			table.insert(entries, {
				Object = object,
				A = section.Frame.AbsolutePosition.X,
				B = position.Y,
				C = position.X,
			})
		end
	end
	for _, section in ipairs(sub.Sections) do
		for _, entry in ipairs(section.Elements) do
			local object = entry.Object
			if object._navGroup then
				for _, item in ipairs(object._navGroup) do
					push(item, section)
				end
			else
				push(object, section)
			end
		end
	end
	table.sort(entries, function(x, y)
		if x.A ~= y.A then
			return x.A < y.A
		end
		if x.B ~= y.B then
			return x.B < y.B
		end
		return x.C < y.C
	end)
	local items = {}
	for _, entry in ipairs(entries) do
		table.insert(items, entry.Object)
	end
	return items
end

function Window:_navSetTarget(target)
	self._navTarget = target
	if not target then
		self._navRing.Visible = false
	end
end

function Window:_navFocus(object)
	self._navObject = object
	self._navActive = object ~= nil
	if not object then
		self:_navSetTarget(nil)
		return
	end
	local target = object._nav.target
	self:_navSetTarget(target)
	-- scroll the page so the focused element is in view
	local scroll = target:FindFirstAncestorWhichIsA("ScrollingFrame")
	if scroll then
		local factor = self:_unscale(1)
		local canvas = scroll.CanvasPosition.Y
		local top = (target.AbsolutePosition.Y - scroll.AbsolutePosition.Y) * factor + canvas
		local height = target.AbsoluteSize.Y * factor
		local view = scroll.AbsoluteSize.Y * factor
		local goal = canvas
		if top < canvas + 10 then
			goal = top - 10
		elseif top + height > canvas + view - 10 then
			goal = top + height - view + 10
		end
		goal = math.max(0, goal)
		if math.abs(goal - canvas) > 0.5 then
			Tween(scroll, { CanvasPosition = Vector2.new(scroll.CanvasPosition.X, goal) }, 0.2)
		end
	end
end

function Window:_navMove(direction)
	local items = self:_navItems()
	if #items == 0 then
		self:_navFocus(nil)
		return
	end
	local index = self._navObject and table.find(items, self._navObject)
	if not index then
		self:_navFocus(items[direction > 0 and 1 or #items])
		return
	end
	index = index + direction
	if index < 1 then
		index = #items
	elseif index > #items then
		index = 1
	end
	self:_navFocus(items[index])
end

function Window:_navAfterPage()
	if not self._navActive then
		return
	end
	self._navObject = nil
	task.delay(0.06, function()
		if self._navActive and not self._navObject then
			self:_navMove(1)
		end
	end)
end

function Window:_navCycleTab(direction)
	local count = #self.Tabs
	if count < 2 then
		return
	end
	local index = table.find(self.Tabs, self.ActiveTab) or 1
	self:SelectTab(self.Tabs[((index - 1 + direction) % count) + 1])
	self:_navAfterPage()
end

function Window:_navCycleSub(direction)
	local tab = self.ActiveTab
	if not tab or #tab.SubTabs < 2 then
		return
	end
	local index = table.find(tab.SubTabs, tab.ActiveSubTab) or 1
	tab.SubTabs[((index - 1 + direction) % #tab.SubTabs) + 1]:Select()
	self:_navAfterPage()
end

-- returns true when the key was used (it is then kept from the game)
function Window:_navHandle(key)
	History.Time = os.clock() -- held arrow keys stay one undo step
	if self._palette then
		return true
	end
	local name = key.Name
	local gamepad = string.sub(name, 1, 6) == "Button" or string.sub(name, 1, 4) == "DPad"
	local up = key == K.Up or key == K.DPadUp
	local down = key == K.Down or key == K.DPadDown
	local left = key == K.Left or key == K.DPadLeft
	local right = key == K.Right or key == K.DPadRight
	local accept = key == K.Return or key == K.KeypadEnter or key == K.ButtonA
	local back = key == K.Backspace or key == K.ButtonB
	local shift = UserInputService:IsKeyDown(K.LeftShift) or UserInputService:IsKeyDown(K.RightShift)
	local prevTab = (key == K.PageUp and not shift) or key == K.ButtonL1
	local nextTab = (key == K.PageDown and not shift) or key == K.ButtonR1
	local prevSub = (key == K.PageUp and shift) or key == K.ButtonL2
	local nextSub = (key == K.PageDown and shift) or key == K.ButtonR2

	local dialog = self._dialog
	if dialog then
		local action = nil
		if left or up then
			action = "left"
		elseif right or down then
			action = "right"
		elseif accept then
			action = "accept"
		elseif back then
			action = "back"
		end
		if action then
			self._navActive = true
			local entry = dialog.Nav(action)
			if self._dialog == dialog then
				self:_navSetTarget(entry and entry.Button)
			end
		end
		return true
	end

	if prevTab or nextTab then
		self:_navCycleTab(prevTab and -1 or 1)
		return true
	end
	if prevSub or nextSub then
		self:_navCycleSub(prevSub and -1 or 1)
		return true
	end

	local object = self._navObject
	if not self._navActive or not object or not object._nav or not object._nav.target.Parent then
		if back and gamepad then
			self:SetVisible(false)
			return true
		end
		if up or down or gamepad then
			self._navActive = true
			self:_navMove(up and -1 or 1)
			return true
		end
		return false
	end

	local nav = object._nav
	if nav.captures and nav.captures() then
		if (up or down) and nav.move then
			nav.move(up and -1 or 1)
		elseif accept and nav.activate then
			nav.activate()
		elseif back and nav.cancel then
			nav.cancel()
		end
		return true
	end
	if up or down then
		self:_navMove(up and -1 or 1)
		return true
	end
	if left or right then
		if nav.adjust then
			nav.adjust(left and -1 or 1, shift)
		end
		return true
	end
	if accept then
		if nav.activate then
			nav.activate()
		end
		return true
	end
	if back then
		if nav.cancel then
			nav.cancel()
		end
		self:_navFocus(nil)
		return true
	end
	return false
end

function Window:_bindNav(enabled)
	local actionName = self._navAction
	if enabled and Lib.Navigation ~= false and self.Navigation ~= false then
		if self._navBound then
			return
		end
		self._navBound = true
		ContextActionService:BindActionAtPriority(actionName, function(_, state, input)
			local key = input.KeyCode
			if state ~= Enum.UserInputState.Begin then
				if self._navRepeatKey == key then
					self._navRepeatKey = nil
				end
				return Enum.ContextActionResult.Pass
			end
			if UserInputService:GetFocusedTextBox() or not self.Visible then
				return Enum.ContextActionResult.Pass
			end
			for _, keybind in ipairs(Keybinds) do
				if keybind.Listening then
					return Enum.ContextActionResult.Pass
				end
			end
			if not self:_navHandle(key) then
				return Enum.ContextActionResult.Pass
			end
			if NAV_REPEAT[key] then
				self._navRepeatKey = key
				self._navRepeatToken = (self._navRepeatToken or 0) + 1
				local token = self._navRepeatToken
				task.delay(0.38, function()
					while self._navRepeatKey == key and self._navRepeatToken == token and self.Visible do
						self:_navHandle(key)
						task.wait(0.06)
					end
				end)
			end
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value + 50, table.unpack(NAV_KEYS))
	elseif self._navBound then
		self._navBound = false
		self._navRepeatKey = nil
		ContextActionService:UnbindAction(actionName)
	end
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
	for index, other in ipairs(Lib.Windows) do
		if other == self then
			table.remove(Lib.Windows, index)
			break
		end
	end
	ClosePopup()
	self.Visible = false
	self:_animate(false)
	-- its connections are gone, so the effects can't fade out on their own
	for _, effect in pairs(self._fx) do
		if type(effect) == "table" then
			effect.Frame:Destroy()
		end
	end
	self._fx = {}
	self._destroyed = true
	if self.Loader then
		self.Loader:Destroy()
		self.Loader = nil
	end
	task.delay(0.25, function()
		self._gui:Destroy()
	end)
end
Window.Unload = Window.Destroy

--==============================================================================
-- Tabs
--==============================================================================

function Window:AddTab(a, b)
	local opts = NameOpts(a, b)
	local window = self
	local tab: any = setmetatable({
		Window = window,
		Name = opts.Name or opts.Title or "Tab",
		Icon = opts.Icon or opts.IconName,
		SubTabs = {},
		Index = #self.Tabs + 1,
		_hover = false,
	}, Tab)
	-- Pinned = "Bottom" (or true) puts the tab at the bottom of the sidebar, e.g. Settings
	local pinned = opts.Pinned
	tab._pinned = pinned == true or (type(pinned) == "string" and string.lower(pinned) == "bottom")
	tab.Pinned = tab._pinned
	if tab._pinned then
		self._pinnedArea.Visible = true
	end

	-- AddTab({ Name, Icon, Section = "Main" }) starts a sidebar heading when Section changes
	if not tab._pinned and opts.Section and opts.Section ~= self._lastSidebarSection then
		self._lastSidebarSection = opts.Section
		self:AddSidebarSection(opts.Section)
	end

	local button = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		ZIndex = 3,
		LayoutOrder = self:_nextSidebarOrder(),
		Parent = tab._pinned and self._pinnedHolder or self._tabHolder,
	})
	tab._button = button
	tab._treeOrder = self:_nextSidebarOrder()
	local icon, setIconColor = MakeIcon(button, tab.Icon, 17, 11, 1.6)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.new(0, 22, 0.5, 0)
	local collapsed = window.SidebarCollapsed == true
	local label = Label({
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -66, 1, 0),
		Text = tab.Name,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextTransparency = collapsed and 1 or 0,
		Visible = not collapsed,
		Theme = {},
		Parent = button,
	})
	table.insert(window._sidebarTexts, label)
	-- lit while something in the category is switched on
	local dot = Create("Frame", {
		Name = "OnDot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(6, 6),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = button,
	}, { Round() })
	tab.OnDot = opts.OnDot
	if tab.OnDot == nil then
		tab.OnDot = not tab._pinned
	end
	tab.OnCount = 0
	function tab._renderDot(count)
		tab.OnCount = count
		local shown = count > 0 and tab.OnDot and window.SidebarDots
		dot.Position = window.SidebarCollapsed and UDim2.fromOffset(33, 9) or UDim2.new(1, tab._tree and -36 or -16, 0.5, 0)
		Animate(dot, { BackgroundTransparency = shown and 0 or 1 }, 0.2)
	end
	window:_attachTooltip(button, function()
		return window.SidebarCollapsed and tab.Name or nil
	end)

	function tab._render(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.22
		local selected = window.ActiveTab == tab
		local textColor = theme.TextDim
		local iconColor = theme.TextDim
		if selected then
			textColor = theme.Text
			iconColor = theme.Accent
		elseif tab._hover then
			textColor = theme.TextDim:Lerp(theme.Text, 0.6)
			iconColor = textColor
		end
		Animate(label, { TextColor3 = textColor }, time)
		setIconColor(iconColor, time)
	end
	-- keep the pill on the active tab when the list moves (headings added, window resized)
	Connect(window, button:GetPropertyChangedSignal("AbsolutePosition"), function()
		if window.ActiveTab == tab then
			local highlight = tab._pinned and window._pinnedHighlight or window._tabHighlight
			if window._pillTween then
				window._pillTween:Cancel()
				window._pillTween = nil
			end
			highlight.Position = UDim2.fromOffset(12, window:_tabY(tab))
		end
	end)

	-- page
	tab.Page = Create("Frame", {
		Name = tab.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self._pages,
	})
	if window.TopTabs then
		-- sub-tabs live in the top bar and scroll sideways when they don't fit
		tab.SubBar = Create("ScrollingFrame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, window._subBarX, 0.5, 0),
			Size = UDim2.new(1, -window._subBarX - window._topRight - 8, 0, 36),
			BackgroundTransparency = 1,
			ScrollBarThickness = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = AUTO_X,
			ScrollingDirection = Enum.ScrollingDirection.X,
			Visible = false,
			Parent = window._topbar,
		}, { Padding(1, 1, 1, 1) })
		-- the strip covers the top bar, so its empty part still drags the window
		OnDrag(window, tab.SubBar, window._dragHandlers[1], window._dragHandlers[2])
	else
		tab.SubBar = Create("Frame", {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -36, 0, 34),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = tab.Page,
		})
	end
	tab.SubHighlight = Create("Frame", {
		Size = UDim2.fromOffset(0, 34),
		Theme = { BackgroundColor3 = "Element" },
		Parent = tab.SubBar,
	}, { Corner(8) })
	Stroke("Stroke", 1, 0.4).Parent = tab.SubHighlight
	AccentFill(Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(2, 14),
		Parent = tab.SubHighlight,
	}, { Corner(1) }), 90)
	tab.SubList = Create("Frame", {
		Size = UDim2.fromOffset(0, 34),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		Parent = tab.SubBar,
	}, { List(6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	tab.SubPages = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = tab.Page,
	})
	local subCoverCorner = Corner(window._corners[1].CornerRadius.Offset)
	tab.SubCover = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Theme = { BackgroundColor3 = "Background" },
		Parent = tab.SubPages,
	}, { subCoverCorner })
	table.insert(window._corners, subCoverCorner)

	Connect(window, button.MouseEnter, function()
		tab._hover = true
		tab._render(false)
	end)
	Connect(window, button.MouseLeave, function()
		tab._hover = false
		tab._render(false)
	end)
	Connect(window, button.Activated, function()
		if window.ActiveTab == tab and tab._tree and not window.SidebarCollapsed then
			tab:_setTree(not tab.Expanded)
		else
			window:SelectTab(tab)
		end
	end)
	AddHook(window, function()
		tab._render(false)
	end)

	table.insert(self.Tabs, tab)
	tab._render(true)
	if not self.ActiveTab then
		self:SelectTab(tab, true)
	end
	return tab
end

-- A tab whose content is one centred column (Obsidian's key tab)
function Window:AddKeyTab(a, b)
	local opts = NameOpts(a, b)
	opts.Icon = opts.Icon or "key-round"
	local tab = self:AddTab(opts)
	local sub = tab:_default()
	sub.Columns.Size = UDim2.new(1, 0, 0, 0)
	sub.Left.Size = UDim2.new(1, 0, 0, 0)
	sub.Right.Visible = false
	sub._single = true
	tab._keySection = sub:AddSection({ Name = opts.Name or "Key System", Side = "Left", Icon = "key-round" })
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
	local offset = sub.Button.AbsolutePosition - self.SubList.AbsolutePosition
	local width = sub.Button.AbsoluteSize.X
	Animate(self.SubHighlight, {
		Position = UDim2.fromOffset(window:_unscale(offset.X), 0),
		Size = UDim2.fromOffset(window:_unscale(width), 34),
	}, instant and 0 or 0.35)
end

-- opens or folds the sub-tab list under a sidebar tab
function Tab:_setTree(open, instant)
	self.Expanded = open and true or false
	local tree = self._tree
	if not tree then
		return
	end
	local shown = self.Expanded and not self.Window.SidebarCollapsed
	self._treeChevron.Visible = not self.Window.SidebarCollapsed
	self._setTreeChevron(self.Expanded)
	self._treeToken = (self._treeToken or 0) + 1
	local token = self._treeToken
	if shown then
		tree.Visible = true
	end
	Animate(tree, { Size = UDim2.new(1, 0, 0, shown and #self._treeRows * 30 + 2 or 0) }, instant and 0 or 0.28)
	if not shown then
		task.delay(instant and 0 or 0.28, function()
			if token == self._treeToken then
				tree.Visible = false
			end
		end)
	end
end

function Tab:_addTreeRow(sub)
	local tab, window = self, self.Window
	if not window.SidebarTree then
		return
	end
	if not self._tree then
		self._treeRows = {}
		self._tree = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Visible = false,
			ZIndex = 3,
			LayoutOrder = self._treeOrder,
			Parent = self._button.Parent,
		})
		Create("Frame", {
			Position = UDim2.fromOffset(21, 2),
			Size = UDim2.new(0, 1, 1, -6),
			Theme = { BackgroundColor3 = "Stroke" },
			Parent = self._tree,
		})
		self._treeList = Create("Frame", {
			Position = UDim2.fromOffset(30, 1),
			Size = UDim2.new(1, -31, 1, 0),
			BackgroundTransparency = 1,
			Parent = self._tree,
		}, { List(2) })
		self._treeChevron = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = self._button,
		})
		self._setTreeChevron = Chevron(self._treeChevron)
	end
	local row = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = sub.Index,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = self._treeList,
	}, { Corner(7) })
	local stroke = Create("UIStroke", { Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = row })
	Bind(stroke, "Color", "Accent")
	local icon, setIconColor = MakeIcon(row, sub.Icon, 14, 8, 1.5)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.new(0, 15, 0.5, 0)
	local label = Label({
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = sub.Name,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = {},
		Parent = row,
	})
	table.insert(self._treeRows, row)

	-- the row and the top-bar button always show the same state
	local renderButton = sub._render
	function sub._render(instant)
		renderButton(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.2
		local selected = tab.ActiveSubTab == sub and window.ActiveTab == tab
		Animate(row, { BackgroundTransparency = selected and 0.86 or 1 }, time)
		Animate(stroke, { Transparency = selected and 0.5 or 1 }, time)
		Animate(label, { TextColor3 = (selected or sub._hover) and theme.Text or theme.TextDim }, time)
		setIconColor(selected and theme.Accent or theme.TextDim, time)
	end
	Connect(window, row.MouseEnter, function()
		sub._hover = true
		sub._render(false)
	end)
	Connect(window, row.MouseLeave, function()
		sub._hover = false
		sub._render(false)
	end)
	Connect(window, row.Activated, function()
		window:SelectTab(tab)
		sub:Select()
	end)
	self:_setTree(window.ActiveTab == self, true)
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

-- section used when elements are added straight to a tab (key tabs, quick scripts)
function Tab:_section()
	if not self._keySection then
		self._keySection = self:_default():AddSection({ Name = self.Name, Side = "Left", Icon = self.Icon })
	end
	return self._keySection
end

function Tab:AddSubTab(a, b)
	local opts = NameOpts(a, b)
	local tab = self
	local window = self.Window
	local sub: any = setmetatable({
		Tab = tab,
		Window = window,
		Name = opts.Name or "SubTab",
		Icon = opts.Icon,
		Sections = {},
		Index = #self.SubTabs + 1,
		_autoSide = 0,
		_hover = false,
	}, SubTab)

	if not opts._implicit then
		tab._hasSubTabs = true
		if window.TopTabs then
			window:_syncTopbar()
		else
			tab.SubBar.Visible = true
			tab.SubPages.Position = UDim2.fromOffset(0, 46)
			tab.SubPages.Size = UDim2.new(1, 0, 1, -46)
		end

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
		local icon, setIconColor = MakeIcon(button, sub.Icon, 14, 10, 1.5)
		icon.LayoutOrder = 1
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
			local theme = Lib.Theme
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
			setIconColor(iconColor, time)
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
		tab:_addTreeRow(sub)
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
	}, { Padding(2, 18, 18, 18), List(12) })
	sub.Page = page

	-- warning box (hidden until UpdateWarningBox)
	local warning = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Visible = false,
		LayoutOrder = 1,
		Theme = { BackgroundColor3 = "Section" },
		Parent = page,
	}, { Corner(10), Padding(12, 16, 12, 20), List(4) })
	local warningStroke = Stroke("Warning", 1, 0.5)
	warningStroke.Parent = warning
	local warningTitle = Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Text = "",
		RichText = true,
		TextWrapped = true,
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		LayoutOrder = 1,
		Theme = { TextColor3 = "Warning" },
		Parent = warning,
	})
	local warningText = Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Text = "",
		RichText = true,
		TextWrapped = true,
		TextSize = 13,
		LayoutOrder = 2,
		Theme = { TextColor3 = "TextDim" },
		Parent = warning,
	})
	sub._warning = { Frame = warning, Title = warningTitle, Text = warningText, Stroke = warningStroke }

	local columns = Create("Frame", {
		Name = "Columns",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = page,
	})
	sub.Columns = columns
	sub.Left = Create("Frame", {
		Name = "Left",
		Size = UDim2.new(0.5, -7, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = columns,
	}, { DenseList(14, 8) })
	sub.Right = Create("Frame", {
		Name = "Right",
		Position = UDim2.new(0.5, 7, 0, 0),
		Size = UDim2.new(0.5, -7, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = columns,
	}, { DenseList(14, 8) })
	-- List layout: every groupbox goes into one full-width column, in the order it was added
	if window.Layout == "List" then
		sub._single = true
		sub.Left.Size = UDim2.new(1, 0, 0, 0)
		sub.Right.Visible = false
	end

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
	if self.Button and self.Window.TopTabs then
		-- keep the selected sub-tab in view when the row scrolls
		local bar, window = tab.SubBar, self.Window
		local x = window:_unscale(self.Button.AbsolutePosition.X - tab.SubList.AbsolutePosition.X)
		local width, view = window:_unscale(self.Button.AbsoluteSize.X), window:_unscale(bar.AbsoluteSize.X)
		local canvas = bar.CanvasPosition.X
		if x < canvas or x + width > canvas + view then
			Animate(bar, { CanvasPosition = Vector2.new(math.max(0, x - (view - width) / 2), 0) }, instant and 0 or 0.3)
		end
	end
	if not instant then
		tab.SubCover.BackgroundTransparency = 0
		Tween(tab.SubCover, { BackgroundTransparency = 1 }, 0.3)
		self.Page.Position = UDim2.fromOffset(0, 10)
		Tween(self.Page, { Position = UDim2.fromOffset(0, 0) }, 0.35)
		RevealSections(self)
	end
	self.Window:_applySearch()
	if self.Window.ActiveTab == tab then
		self.Window:_renderCrumbs()
	end
end

-- UpdateWarningBox({ Visible = true, Title = "Warning", Text = "...", IsNormal = false })
function SubTab:UpdateWarningBox(info)
	local warning = self._warning
	info = info or {}
	if info.Title ~= nil then
		warning.Title.Text = tostring(info.Title)
	end
	if info.Text ~= nil then
		warning.Text.Text = tostring(info.Text)
	end
	local key = info.IsNormal and "Accent" or "Warning"
	warning.Title.TextColor3 = Lib.Theme[key]
	warning.Stroke.Color = Lib.Theme[key]
	if info.Visible ~= nil then
		warning.Frame.Visible = info.Visible and true or false
	end
end

local function PickColumn(sub, side)
	if side == nil then
		sub._autoSide = sub._autoSide + 1
		side = (sub._autoSide % 2 == 1) and "Left" or "Right"
	end
	if sub._single then
		return sub.Left
	end
	return (string.lower(tostring(side)) == "right") and sub.Right or sub.Left
end

--==============================================================================
-- Sections (Groupboxes)
--==============================================================================

local function BuildSectionFrame(sub, column, layoutOrder)
	local frame = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		LayoutOrder = layoutOrder,
		Theme = { BackgroundColor3 = "Section" },
		Parent = column,
	}, {
		-- a flat fill: Roblox dithers gradients, which looks speckled on dark colours
		Corner(10),
	})
	local stroke = Stroke()
	stroke.Parent = frame
	-- a faint light line along the top edge
	Create("Frame", {
		Name = "Sheen",
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.9,
		ZIndex = 3,
		Parent = frame,
	}, {
		Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	-- the border brightens a little under the mouse
	local window = sub.Window
	Connect(window, frame.MouseEnter, function()
		local theme = Lib.Theme
		Tween(stroke, { Color = theme.Stroke:Lerp(theme.TextMuted, 0.45) }, 0.2)
	end)
	Connect(window, frame.MouseLeave, function()
		Tween(stroke, { Color = Lib.Theme.Stroke }, 0.25)
	end)
	return frame
end

local function HeaderText(name)
	if Lib.UppercaseHeaders ~= false then
		return string.upper(tostring(name))
	end
	return tostring(name)
end

local function BuildBody(frame, top, window)
	local list = window and window.Layout == "List"
	return Create("Frame", {
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = frame,
	}, { DenseList(6, list and 3 or 0), Padding(0, 16, 10, 16) })
end

function SubTab:AddSection(a, b)
	local opts = NameOpts(a, b)
	local column = PickColumn(self, opts.Side)
	local name = opts.Name or opts.Title or "Section"

	local section: any = setmetatable({
		SubTab = self,
		Window = self.Window,
		Name = name,
		NameLower = string.lower(name),
		Elements = {},
		Hidden = false,
		_order = 0,
	}, Section)

	-- one card with the title inside it
	local description = opts.Description
	local headerHeight = description and 58 or 40
	local card = BuildSectionFrame(self, column, #self.Sections + 1)
	card.Name = name
	local header = Create("TextButton", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, headerHeight),
		BackgroundTransparency = 1,
		Parent = card,
	})
	local icon, setIconColor = MakeIcon(header, opts.Icon or opts.IconName, 15, 10, 1.8)
	icon.Position = UDim2.fromOffset(16, 13)
	setIconColor(Lib.Theme.TextDim, 0)
	AddHook(self.Window, function()
		setIconColor(Lib.Theme.TextDim, 0.3)
	end)
	local upper = Lib.UppercaseHeaders == true
	section._headerLabel = Label({
		Position = UDim2.fromOffset(39, 10),
		Size = UDim2.new(1, -75, 0, 21),
		Text = HeaderText(name),
		FontFace = GetFont(W_BOLD),
		TextSize = upper and 12 or 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	if description then
		section._descriptionLabel = Label({
			Position = UDim2.fromOffset(16, 33),
			Size = UDim2.new(1, -32, 0, 16),
			Text = tostring(description),
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Theme = { TextColor3 = "TextMuted" },
			Parent = header,
		})
	end
	section.Frame = card
	section._card = card
	section._bodyTop = headerHeight - 2
	section._foldHeight = headerHeight
	section.Body = BuildBody(card, section._bodyTop, self.Window)
	section.Collapsed = false

	-- Collapsible = true (or RebornUI.CollapsibleGroupboxes) lets the title fold the card
	local collapsible = opts.Collapsible
	if collapsible == nil then
		collapsible = Lib.CollapsibleGroupboxes == true or opts.Collapsed == true
	end
	if collapsible then
		section.Collapsible = true
		local slot = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 1,
			Parent = header,
		})
		section._setChevron = Chevron(slot)
		section._setChevron(true)
		Connect(self.Window, header.Activated, function()
			section:SetCollapsed(not section.Collapsed)
		end)
		if opts.Collapsed then
			section:SetCollapsed(true, true)
		end
	end
	table.insert(self.Sections, section)
	return section
end

SubTab.AddGroupbox = SubTab.AddSection

function SubTab:AddLeftGroupbox(a, b)
	local opts = NameOpts(a, b)
	opts.Side = "Left"
	return self:AddSection(opts)
end

function SubTab:AddRightGroupbox(a, b)
	local opts = NameOpts(a, b)
	opts.Side = "Right"
	return self:AddSection(opts)
end

--==============================================================================
-- Tabboxes (a section with its own small tabs)
--==============================================================================

function SubTab:AddTabbox(opts)
	opts = NameOpts(opts)
	local column = PickColumn(self, opts.Side)
	local tabbox: any = setmetatable({
		SubTab = self,
		Window = self.Window,
		Name = opts.Name or "Tabbox",
		NameLower = string.lower(opts.Name or "tabbox"),
		Elements = {},
		Hidden = false,
		Tabs = {},
	}, Tabbox)

	local frame = BuildSectionFrame(self, column, #self.Sections + 1)
	tabbox.Frame = frame
	local bar = Create("Frame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 30),
		Theme = { BackgroundColor3 = "Background" },
		Parent = frame,
	}, { Corner(8), Padding(3, 3, 3, 3) })
	tabbox._highlight = Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		Theme = { BackgroundColor3 = "Element" },
		Parent = bar,
	}, { Corner(6) })
	tabbox._buttons = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = bar,
	}, { List(0, Enum.FillDirection.Horizontal) })
	table.insert(self.Sections, tabbox)
	return tabbox
end

function SubTab:AddLeftTabbox(name)
	return self:AddTabbox({ Name = name, Side = "Left" })
end

function SubTab:AddRightTabbox(name)
	return self:AddTabbox({ Name = name, Side = "Right" })
end

function Tabbox:_layout()
	local count = #self.Tabs
	for index, tab in ipairs(self.Tabs) do
		tab._button.Size = UDim2.new(1 / count, 0, 1, 0)
		tab._button.LayoutOrder = index
	end
	local active = self.ActiveTab
	if active then
		local index = table.find(self.Tabs, active) or 1
		Tween(self._highlight, {
			Size = UDim2.new(1 / count, 0, 1, 0),
			Position = UDim2.new((index - 1) / count, 0, 0, 0),
		}, 0.3)
	end
end

function Tabbox:AddTab(name)
	local tabbox = self
	local window = self.Window
	local tab: any = setmetatable({
		SubTab = self.SubTab,
		Window = window,
		Tabbox = tabbox,
		Name = tostring(name or "Tab"),
		NameLower = string.lower(tostring(name or "tab")),
		Elements = self.Elements,
		Hidden = false,
		_order = 0,
	}, Section)
	tab.Frame = self.Frame

	local button = Create("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = tab.Name,
		TextSize = 13,
		ZIndex = 2,
		Theme = {},
		Parent = self._buttons,
	})
	tab._button = button
	tab.Body = BuildBody(self.Frame, 46, window)
	tab.Body.Visible = false

	function tab._render()
		local selected = tabbox.ActiveTab == tab
		Tween(button, { TextColor3 = selected and Lib.Theme.Text or Lib.Theme.TextDim }, 0.2)
	end

	function tab:Select()
		local previous = tabbox.ActiveTab
		tabbox.ActiveTab = self
		if previous and previous ~= self then
			previous.Body.Visible = false
			previous._render()
		end
		self.Body.Visible = true
		self._render()
		tabbox:_layout()
	end

	Connect(window, button.Activated, function()
		tab:Select()
	end)
	AddHook(window, function()
		tab._render()
	end)

	table.insert(self.Tabs, tab)
	button.TextColor3 = Lib.Theme.TextDim
	if not self.ActiveTab then
		tab:Select()
	else
		self:_layout()
	end
	return tab
end

function Tabbox:SetVisible(visible)
	self.Hidden = not visible
	self.Frame.Visible = visible
end

--==============================================================================
-- Forwarding: tabs act like their first sub-tab, and elements added straight to
-- a tab go into an automatic section.
--==============================================================================

for _, method in ipairs({
	"AddSection", "AddGroupbox", "AddLeftGroupbox", "AddRightGroupbox",
	"AddTabbox", "AddLeftTabbox", "AddRightTabbox", "UpdateWarningBox",
}) do
	Tab[method] = function(self, ...)
		local sub = self:_default()
		return sub[method](sub, ...)
	end
end

for _, method in ipairs({
	"AddToggle", "AddCheckbox", "AddSlider", "AddDropdown", "AddButton", "AddKeybind", "AddKeyPicker",
	"AddColorPicker", "AddInput", "AddTextbox", "AddLabel", "AddParagraph", "AddDivider", "AddViewport",
	"AddKeyBox", "AddProgressBar", "AddRangeSlider", "AddSegmented", "AddImage", "AddStages", "AddStats",
}) do
	Tab[method] = function(self, ...)
		local section = self:_section()
		return section[method](section, ...)
	end
end

function Section:SetName(name)
	self.Name = tostring(name)
	self.NameLower = string.lower(self.Name)
	if self._headerLabel then
		self._headerLabel.Text = HeaderText(self.Name)
	end
end

-- fold a collapsible groupbox to its header, or open it again
function Section:SetCollapsed(collapsed, instant)
	if not self.Collapsible then
		return self
	end
	collapsed = collapsed and true or false
	if self.Collapsed == collapsed and not instant then
		return self
	end
	self.Collapsed = collapsed
	self._setChevron(not collapsed)
	local frame, body, window = self._card, self.Body, self.Window
	self._foldToken = (self._foldToken or 0) + 1
	local token = self._foldToken
	local folded = UDim2.new(1, 0, 0, self._foldHeight)
	local function settle()
		body.Visible = not collapsed
		frame.ClipsDescendants = false
		frame.AutomaticSize = collapsed and Enum.AutomaticSize.None or AUTO_Y
		frame.Size = collapsed and folded or UDim2.new(1, 0, 0, 0)
	end
	if instant then
		settle()
		return self
	end
	local height = window:_unscale(frame.AbsoluteSize.Y)
	frame.AutomaticSize = Enum.AutomaticSize.None
	frame.Size = UDim2.new(1, 0, 0, height)
	frame.ClipsDescendants = true
	body.Visible = true
	task.spawn(function()
		RunService.Heartbeat:Wait()
		if token ~= self._foldToken then
			return
		end
		Tween(frame, {
			Size = collapsed and folded or UDim2.new(1, 0, 0, self._bodyTop + window:_unscale(body.AbsoluteSize.Y)),
		}, 0.3)
		task.wait(0.31)
		if token == self._foldToken then
			settle()
		end
	end)
	return self
end

function Section:SetDescription(text)
	if self._descriptionLabel then
		self._descriptionLabel.Text = tostring(text)
	end
end

function Section:SetVisible(visible)
	self.Hidden = not visible
	self.Frame.Visible = visible
end

-- steps of 2 so the List layout can put a divider line (order - 1) before each element
function Section:_nextOrder()
	self._order = self._order + 2
	return self._order
end

-- in the List layout a thin line separates rows; hidden before the first visible row
function Section:_refreshDividers()
	local seen, previousType = false, nil
	for _, entry in ipairs(self._dividers or {}) do
		local shown = entry.Frame.Visible
		entry.Line.Visible = shown and seen and previousType ~= "Divider" and entry.Type ~= "Divider"
		if shown then
			seen = true
			previousType = entry.Type
		end
	end
end

function Section:_addDivider(object, frame)
	if self.Window.Layout ~= "List" or frame.Parent ~= self.Body then
		return
	end
	self._dividers = self._dividers or {}
	local line = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.35,
		LayoutOrder = frame.LayoutOrder - 1,
		Visible = false,
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = self.Body,
	})
	table.insert(self._dividers, { Line = line, Frame = frame, Type = object.Type })
	Connect(self.Window, frame:GetPropertyChangedSignal("Visible"), function()
		self:_refreshDividers()
	end)
	frame.Destroying:Connect(function()
		line:Destroy()
	end)
	self:_refreshDividers()
end

function Section:_register(object, frame, hoverTarget)
	object._frame = frame
	object._entries = self.Elements
	History.Track(object)
	if object.Type == "Toggle" then
		self.Window:_touch()
	end
	frame.Visible = object.Visible ~= false
	table.insert(self.Elements, { Frame = frame, Object = object, Section = self })
	self:_addDivider(object, frame)
	if object.Help and object._titleLabel then
		self:_addHelp(object._titleLabel, tostring(object.Help))
	end
	local descLabel = object._descLabel
	if object.Tooltip or object.DisabledTooltip or descLabel then
		self.Window:_attachTooltip(hoverTarget or frame, function()
			if object.Disabled and object.DisabledTooltip then
				return object.DisabledTooltip
			end
			if object.Tooltip then
				return object.Tooltip
			end
			-- a description cut off with "..." shows in full on hover
			if descLabel and not descLabel.TextFits then
				return object.Description
			end
			return nil
		end)
	end
	if CONTEXT_TYPES[object.Type] then
		object._hasDefault = true
		object._default = CloneValue(object.Value)
		object._defaultTransparency = object.Transparency
		object._defaultMode = object.Mode
		for _, target in ipairs(object._contextTargets or { hoverTarget or frame }) do
			AttachContextMenu(self.Window, object, target)
		end
	end
	return object
end

-- a small "?" right after a label; hovering it shows the help text (Help = "...")
function Section:_addHelp(label, text)
	local window = self.Window
	local top = label.TextYAlignment == Enum.TextYAlignment.Top
	-- an invisible copy of the text is as wide as the label, so the icon sits right behind it
	local sizer = Label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = AUTO_X,
		Text = label.Text,
		TextSize = label.TextSize,
		TextTransparency = 1,
		Theme = {},
		Parent = label,
	})
	local icon = Create("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, 7, top and 0 or 0.5, top and 8 or 0),
		Size = UDim2.fromOffset(15, 15),
		Text = "?",
		TextSize = 10,
		FontFace = GetFont(W_BOLD),
		ZIndex = 3,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "TextDim" },
		Parent = sizer,
	}, { Corner(5) })
	window:_attachTooltip(icon, text)
	Connect(window, label:GetPropertyChangedSignal("Text"), function()
		sizer.Text = label.Text
	end)
end

-- the grey line under an element's label (Description = "...")
local function DescriptionLabel(parent, text, x, y, props)
	local label = Label({
		Position = UDim2.fromOffset(x or 0, y or 0),
		Size = UDim2.new(1, -(x or 0), 0, 15),
		Text = tostring(text),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "TextMuted" },
		Parent = parent,
	})
	for key, value in pairs(props or {}) do
		label[key] = value
	end
	return label
end

-- A transparent element row with a label on the left and a right-aligned addon strip.
-- With a description the label moves up and the description sits under it.
function Section:_row(text, height, labelOffset, description)
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(0) })
	local rowHeight = height or 30
	if description then
		rowHeight = math.max(rowHeight, 42)
	end
	local row = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, rowHeight),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = holder,
	})
	if not description and rowHeight == 30 then
		Dense(row, "Size", UDim2.new(1, 0, 0, 30), UDim2.new(1, 0, 0, 26))
	end
	local offset = labelOffset or 0
	local label = Label({
		Position = UDim2.fromOffset(offset, description and 4 or 0),
		Size = UDim2.new(1, -60 - offset, description and 0 or 1, description and 18 or 0),
		Text = text,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = {},
		Parent = row,
	})
	local descLabel = description and DescriptionLabel(row, description, offset, 22) or nil
	local addons = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		Parent = row,
	}, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	local window = self.Window
	local function fit()
		local width = -(window:_unscale(addons.AbsoluteSize.X) + 10 + offset)
		if descLabel then
			label.Size = UDim2.new(1, width, 0, 18)
			descLabel.Size = UDim2.new(1, width, 0, 15)
		else
			label.Size = UDim2.new(1, width, 1, 0)
		end
	end
	Connect(window, addons:GetPropertyChangedSignal("AbsoluteSize"), fit)
	-- moves the label right (makes room for the fold arrow of nested settings)
	local function setOffset(value)
		offset = value
		label.Position = UDim2.fromOffset(offset, description and 4 or 0)
		if descLabel then
			descLabel.Position = UDim2.fromOffset(offset, 22)
		end
		fit()
	end
	return holder, row, label, addons, descLabel, setOffset
end

-- settings nested under a toggle: indented, with a guide line, folded by an arrow
local function BuildNested(section, owner, holder, row, opts)
	local window = section.Window
	local group: any = setmetatable({
		SubTab = section.SubTab,
		Window = window,
		Name = owner.Text,
		NameLower = string.lower(owner.Text),
		Elements = section.Elements,
		Hidden = false,
		Frame = section.Frame,
		_order = 0,
		_owner = owner,
		_parent = section,
	}, Section)
	group._auto = opts.Auto ~= false
	group.Expanded = opts.Expanded
	if group.Expanded == nil then
		group.Expanded = not group._auto or owner.Value == true
	end

	local clip = Create("Frame", {
		Size = UDim2.new(1, 8, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 50,
		Parent = holder,
	})
	Create("Frame", {
		Position = UDim2.fromOffset(5, 2),
		Size = UDim2.new(0, 1, 1, -8),
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = clip,
	})
	local body = Create("Frame", {
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -28, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = clip,
	}, { DenseList(6, window.Layout == "List" and 3 or 0), Padding(4, 0, 2, 0) })
	group.Body = body

	local arrow = Create("TextButton", {
		Size = UDim2.new(0, 18, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = row,
	})
	local setChevron = Chevron(arrow)
	arrow:GetChildren()[1].Position = UDim2.new(0, 12, 0.5, 0)

	local token, moving, shown = 0, false, false
	local function fullSize()
		return UDim2.new(1, 8, 0, window:_unscale(body.AbsoluteSize.Y))
	end
	local function show(open, instant)
		if open == shown then
			return
		end
		shown = open
		token = token + 1
		local mine = token
		moving = true
		setChevron(open)
		if open then
			body.Visible = true
			task.spawn(function()
				RunService.Heartbeat:Wait() -- let the rows lay out so the height is known
				if mine ~= token then
					return
				end
				Animate(clip, { Size = fullSize() }, instant and 0 or 0.28)
				if not instant then
					task.wait(0.3)
				end
				if mine == token and clip.Parent then
					moving = false
					clip.Size = fullSize()
				end
			end)
		else
			Animate(clip, { Size = UDim2.new(1, 8, 0, 0) }, instant and 0 or 0.24)
			task.delay(instant and 0 or 0.25, function()
				if mine == token then
					moving = false
					body.Visible = false
				end
			end)
		end
	end
	Connect(window, body:GetPropertyChangedSignal("AbsoluteSize"), function()
		if shown and not moving then
			clip.Size = fullSize()
		end
	end)

	function group:SetExpanded(open, instant)
		self.Expanded = open and true or false
		show(self.Expanded or self._peeked == true, instant)
		return self
	end
	-- the search opens folded settings while they match
	function group:_peek(open)
		self._peeked = open
		show(self.Expanded or open, true)
	end
	Connect(window, arrow.Activated, function()
		group:SetExpanded(not group.Expanded)
	end)
	group:SetExpanded(group.Expanded, true)
	return group
end

--==============================================================================
-- Elements
--==============================================================================

-------------------------------------------------------------------- Toggle / Checkbox
local function BuildToggle(section, idx, opts, checkbox)
	local window = section.Window
	local toggle: any = NewElement("Toggle", idx, opts)
	toggle.Value = opts.Default == true
	toggle.Checkbox = checkbox
	toggle._window = window
	toggle._hover = false
	toggle._pressed = false
	toggle._addonOrder = 0
	toggle._panelOrder = 1
	toggle._pickers = {}

	local holder, row, label, addons, descLabel, setOffset = section:_row(toggle.Text, 30, 0, opts.Description)
	toggle._descLabel = descLabel
	toggle._titleLabel = label

	local renderVisual
	if checkbox then
		local slot = Create("Frame", {
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			LayoutOrder = 1000,
			Parent = addons,
		})
		local glow = MakeGlow(slot, 5, 1, 6)
		local box = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			Parent = slot,
		}, { Corner(6) })
		local boxStroke = Create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box })
		local boxFill = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = box,
		}, { Corner(6) })
		AccentFill(boxFill, 45)
		local check = Create("Frame", {
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = box,
		})
		local checkScale = Create("UIScale", { Scale = 0, Parent = check })
		local short = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(6.2, 10.4),
			Size = UDim2.fromOffset(5, 2),
			Rotation = 45,
			Parent = check,
		}, { Corner(1) })
		local long = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(10.6, 8.6),
			Size = UDim2.fromOffset(9, 2),
			Rotation = -48,
			Parent = check,
		}, { Corner(1) })
		renderVisual = function(theme, time, on)
			Animate(box, { BackgroundColor3 = theme.Element }, time)
			Animate(boxFill, { BackgroundTransparency = on and 0 or 1 }, time)
			Animate(boxStroke, { Color = on and theme.Accent or theme.Stroke, Transparency = on and 1 or 0 }, time)
			SetHalo(glow, GlowAmount(on, 0.5), time)
			Animate(short, { BackgroundColor3 = theme.Knob }, time)
			Animate(long, { BackgroundColor3 = theme.Knob }, time)
			Animate(checkScale, { Scale = on and 1 or 0 }, time == 0 and 0 or 0.25, Enum.EasingStyle.Back)
		end
	else
		-- the glow sits behind the track, so both live in a slot frame
		local slot = Create("Frame", {
			Size = UDim2.fromOffset(34, 18),
			BackgroundTransparency = 1,
			LayoutOrder = 1000,
			Parent = addons,
		})
		local glow = MakeGlow(slot, 5, 1)
		local track = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			Parent = slot,
		}, { Round() })
		local trackStroke = Create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = track })
		local trackFill = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = track,
		}, { Round() })
		AccentFill(trackFill, 0)
		local knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 9, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			ZIndex = 2,
			Parent = track,
		}, { Round() })
		renderVisual = function(theme, time, on)
			Animate(track, { BackgroundColor3 = theme.Element }, time)
			Animate(trackFill, { BackgroundTransparency = on and 0 or 1 }, time)
			Animate(trackStroke, { Color = on and theme.Accent or theme.Stroke, Transparency = on and 1 or 0 }, time)
			SetHalo(glow, GlowAmount(on, 0.45), time)
			Animate(knob, { BackgroundColor3 = on and theme.Knob or theme.TextMuted }, time)
			-- the knob springs across (Back easing overshoots a little, then settles)
			local width = toggle._pressed and 15 or 12
			Animate(knob, {
				Position = on and UDim2.new(0, 25, 0.5, 0) or UDim2.new(0, 9, 0.5, 0),
				Size = UDim2.fromOffset(width, 12),
			}, time == 0 and 0 or 0.42, Enum.EasingStyle.Back)
		end
	end

	function toggle._render(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.25
		local on = toggle.Value
		renderVisual(theme, time, on)
		local base = toggle.Risky and theme.Error or theme.Text
		local textColor
		if toggle.Disabled then
			textColor = theme.TextMuted
		elseif on then
			textColor = base
		elseif toggle._hover then
			textColor = theme.TextDim:Lerp(base, 0.8)
		else
			textColor = theme.TextDim:Lerp(base, toggle.Risky and 0.6 or 0.4)
		end
		Animate(label, { TextColor3 = textColor }, time)
	end

	function toggle._setText(text)
		label.Text = text
	end

	function toggle:SetValue(value, silent)
		self.Value = value and true or false
		SyncFlag(self)
		for _, picker in ipairs(self._pickers) do
			if picker.SyncToggleState then
				picker.Toggled = self.Value
			end
		end
		self._render(false)
		if self.Group and self.Group._auto then
			self.Group:SetExpanded(self.Value)
		end
		if not silent then
			self:_emit(self.Value)
		end
		RefreshKeybindList()
		return self
	end

	-- toggle:AddGroup() -> a group nested under the toggle that takes every Add... element.
	-- It opens and folds with the toggle; Auto = false leaves it to the arrow.
	function toggle:AddGroup(groupOpts)
		if not self.Group then
			setOffset(20)
			self.Group = BuildNested(section, self, holder, row, groupOpts or {})
		end
		return self.Group
	end

	function toggle:Toggle()
		return self:SetValue(not self.Value)
	end

	-- toggle:AddKeyPicker("Idx", { Default = "Q", Mode = "Toggle", SyncToggleState = true })  -> returns the toggle
	function toggle:AddKeyPicker(a, b)
		local pickerIdx, pickerOpts = ParseArgs(a, b)
		if type(a) == "string" and b == nil then
			pickerOpts = { Default = a }
		end
		self._addonOrder = self._addonOrder + 1
		local picker = BuildKeyPicker(window, addons, pickerIdx, pickerOpts, self._addonOrder, self, false)
		table.insert(self._pickers, picker)
		return self
	end

	-- RebornUI-style: keybind that flips the toggle by default
	function toggle:AddKeybind(a, b)
		local pickerIdx, pickerOpts = ParseArgs(a, b)
		if type(a) == "string" and b == nil then
			pickerOpts = { Default = a }
		end
		self._addonOrder = self._addonOrder + 1
		local picker = BuildKeyPicker(window, addons, pickerIdx, pickerOpts, self._addonOrder, self, true)
		table.insert(self._pickers, picker)
		return self
	end

	-- toggle:AddColorPicker("Idx", { Default = Color3 }) -> returns the toggle
	function toggle:AddColorPicker(a, b)
		local pickerIdx, pickerOpts = ParseArgs(a, b)
		self._addonOrder = self._addonOrder + 1
		self._panelOrder = self._panelOrder + 1
		BuildColorPicker(window, addons, holder, pickerIdx, pickerOpts, self._addonOrder, self._panelOrder)
		return self
	end

	Connect(window, row.Activated, function()
		if not toggle.Disabled then
			toggle:SetValue(not toggle.Value)
		end
	end)
	Connect(window, row.MouseButton1Down, function()
		toggle._pressed = true
		toggle._render(false)
	end)
	Connect(window, row.MouseButton1Up, function()
		toggle._pressed = false
		toggle._render(false)
	end)
	Connect(window, row.MouseEnter, function()
		toggle._hover = true
		toggle._render(false)
	end)
	Connect(window, row.MouseLeave, function()
		toggle._hover = false
		toggle._pressed = false
		toggle._render(false)
	end)
	AddHook(window, function()
		toggle._render(false)
	end)
	toggle._render(true)

	toggle._nav = {
		target = row,
		activate = function()
			toggle:SetValue(not toggle.Value)
		end,
	}

	RegisterIdx(toggle, "Toggles")
	section:_register(toggle, holder, row)
	-- Master = true: everything added to the groupbox after this toggle folds away with it
	if opts.Master then
		toggle.Master = true
		section._master = toggle:AddGroup()
	end
	return toggle
end

function Section:AddToggle(a, b)
	local idx, opts = ParseArgs(a, b)
	-- Checkbox = true / false picks the look for one toggle; ForceCheckbox is the default
	local checkbox = opts.Checkbox
	if checkbox == nil then
		checkbox = Lib.ForceCheckbox == true
	end
	return BuildToggle(self, idx, opts, checkbox == true)
end

function Section:AddCheckbox(a, b)
	local idx, opts = ParseArgs(a, b)
	return BuildToggle(self, idx, opts, true)
end

-------------------------------------------------------------------- Slider
function Section:AddSlider(a, b)
	local idx, opts = ParseArgs(a, b)
	local window = self.Window
	local slider: any = NewElement("Slider", idx, opts)
	slider.Min = opts.Min or 0
	slider.Max = opts.Max or 100
	slider.Suffix = opts.Suffix or ""
	slider.Prefix = opts.Prefix or ""
	slider.Compact = opts.Compact == true
	slider.FormatDisplayValue = opts.FormatDisplayValue

	-- Rounding = number of decimal places (Obsidian); Increment = step size
	local decimals = opts.Rounding
	local increment = opts.Increment
	if increment == nil then
		increment = 10 ^ -(decimals or 0)
	end
	if decimals == nil then
		decimals = 0
		local text = tostring(increment)
		local dot = string.find(text, ".", 1, true)
		if dot then
			decimals = #text - dot
		end
	end
	slider.Increment = increment
	slider.Rounding = decimals

	local function round(value)
		value = math.clamp(value, slider.Min, slider.Max)
		value = math.floor((value - slider.Min) / increment + 0.5) * increment + slider.Min
		value = math.clamp(value, slider.Min, slider.Max)
		return tonumber(string.format("%." .. decimals .. "f", value)) or value
	end

	local function display(value)
		if slider.FormatDisplayValue then
			local ok, result = pcall(slider.FormatDisplayValue, slider, value)
			if ok and result ~= nil then
				return tostring(result)
			end
		end
		return slider.Prefix .. string.format("%." .. decimals .. "f", value) .. slider.Suffix
	end

	slider.Value = round(opts.Default or slider.Min)

	local top = 0
	local descShift = (opts.Description and not slider.Compact) and 16 or 0
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, (slider.Compact and 35 or 46) + descShift),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local title = Label({
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, -90, 0, 22),
		Text = slider.Compact and "" or slider.Text,
		TextSize = 14,
		Theme = {},
		Parent = holder,
	})
	local valueBox = ValueBox(window, holder, slider)
	if descShift > 0 then
		slider._descLabel = DescriptionLabel(holder, opts.Description, 0, 20, { Size = UDim2.new(1, -90, 0, 15) })
	end
	local trackY = (slider.Compact and 22 or 33) + descShift
	local track = Create("Frame", {
		Position = UDim2.fromOffset(0, trackY),
		Size = UDim2.new(1, 0, 0, 4),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Parent = track,
	}, { Round() })
	AccentFill(fill, 0)
	AddTicks(track, opts.Ticks, (slider.Max - slider.Min) / increment)
	local knob = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(12, 12),
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, { Round() })
	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		Theme = { BackgroundColor3 = "Section" },
		Parent = knob,
	}, { Round() })
	local glow = Create("UIStroke", { Thickness = 4, Transparency = 1, Parent = knob })
	Bind(glow, "Color", "Accent")
	local bubbleLabel, setBubble = MakeBubble(knob)
	local showBubble = opts.ValueBubble ~= false
	local hit = Create("TextButton", {
		Position = UDim2.fromOffset(0, trackY - 9),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = holder,
	})

	local dragging, hovering = false, false
	local function renderKnob()
		local active = (dragging or hovering) and not slider.Disabled
		Tween(knob, { Size = active and UDim2.fromOffset(14, 14) or UDim2.fromOffset(12, 12) }, 0.2)
		Tween(glow, { Transparency = active and 0.65 or 1 }, 0.2)
		Tween(fill, { BackgroundTransparency = active and 0 or (slider.Disabled and 0.7 or 0.35) }, 0.2)
		setBubble(showBubble and dragging and not slider.Disabled)
	end

	function slider._render(instant)
		local percent = 0
		if slider.Max > slider.Min then
			percent = (slider.Value - slider.Min) / (slider.Max - slider.Min)
		end
		local time = instant and 0 or 0.12
		Animate(fill, { Size = UDim2.fromScale(percent, 1) }, time)
		Animate(knob, { Position = UDim2.fromScale(percent, 0.5) }, time)
		bubbleLabel.Text = display(slider.Value)
		if not valueBox:IsFocused() then
			valueBox.Text = display(slider.Value)
		end
		local theme = Lib.Theme
		local textColor = slider.Disabled and theme.TextMuted or (slider.Risky and theme.Error or theme.Text)
		Animate(title, { TextColor3 = textColor }, instant and 0 or 0.2)
		Animate(fill, { BackgroundTransparency = slider.Disabled and 0.7 or ((hovering or dragging) and 0 or 0.35) }, instant and 0 or 0.2)
	end

	function slider._setText(text)
		if not slider.Compact then
			title.Text = text
		end
	end

	function slider:SetValue(value, silent)
		value = tonumber(value)
		if not value then
			return self
		end
		value = round(value)
		local changed = value ~= self.Value
		self.Value = value
		SyncFlag(self)
		self._render(false)
		if changed and not silent then
			self:_emit(value)
		end
		return self
	end

	function slider:SetMin(value)
		self.Min = value
		return self:SetValue(self.Value)
	end

	function slider:SetMax(value)
		self.Max = value
		return self:SetValue(self.Value)
	end

	function slider:SetPrefix(text)
		self.Prefix = tostring(text)
		self._render(true)
	end

	function slider:SetSuffix(text)
		self.Suffix = tostring(text)
		self._render(true)
	end

	local function setFromPosition(position)
		if slider.Disabled then
			return
		end
		local relative = (position.X - ScreenPosition(track).X) / math.max(track.AbsoluteSize.X, 1)
		slider:SetValue(slider.Min + (slider.Max - slider.Min) * math.clamp(relative, 0, 1))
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
		if slider.Disabled then
			valueBox:ReleaseFocus()
			return
		end
		valueBox.Text = string.format("%." .. decimals .. "f", slider.Value)
	end)
	Connect(window, valueBox.FocusLost, function()
		local number = tonumber(string.match(valueBox.Text, "%-?[%d%.]+") or "")
		if number then
			slider:SetValue(number)
			History.Cut()
		end
		valueBox.Text = display(slider.Value)
	end)
	AddHook(window, function()
		slider._render(false)
	end)

	slider._nav = {
		target = holder,
		adjust = function(direction, big)
			local step = increment
			local span = slider.Max - slider.Min
			if span / increment > 100 then
				step = math.max(increment, math.floor(span / 100 / increment + 0.5) * increment)
			end
			if big then
				step = step * 10
			end
			slider:SetValue(slider.Value + step * direction)
		end,
		activate = function()
			task.defer(function()
				valueBox:CaptureFocus()
			end)
		end,
	}

	slider._render(true)
	RegisterIdx(slider, "Options")
	slider._titleLabel = title
	return self:_register(slider, holder, hit)
end

-------------------------------------------------------------------- Dropdown
function Section:AddDropdown(a, b)
	local idx, opts = ParseArgs(a, b)
	local window = self.Window
	local dropdown: any = NewElement("Dropdown", idx, opts)
	dropdown.Multi = opts.Multi == true
	dropdown.Searchable = opts.Searchable == true
	dropdown.SpecialType = opts.SpecialType
	dropdown.AllowNull = opts.AllowNull == true
	dropdown.FormatDisplayValue = opts.FormatDisplayValue
	dropdown.Open = false
	dropdown.DisabledValues = {}
	local maxVisible = opts.MaxVisibleDropdownItems or opts.MaxVisible or 8
	local keys, labels = {}, {}

	local function specialValues()
		local list = {}
		if dropdown.SpecialType == "Player" then
			for _, player in ipairs(Players:GetPlayers()) do
				if not (opts.ExcludeLocalPlayer and player == LocalPlayer) then
					table.insert(list, player.Name)
				end
			end
		elseif dropdown.SpecialType == "Team" then
			for _, team in ipairs(Teams:GetTeams()) do
				table.insert(list, team.Name)
			end
		end
		table.sort(list, function(x, y)
			return string.lower(x) < string.lower(y)
		end)
		return list
	end

	-- accepts an array {"a","b"} or a dictionary {key = "Label"}
	local function setSource(values)
		dropdown.Values = values or {}
		keys, labels = {}, {}
		if #dropdown.Values > 0 or next(dropdown.Values) == nil then
			for _, value in ipairs(dropdown.Values) do
				table.insert(keys, value)
				labels[value] = tostring(value)
			end
		else
			for key, labelText in pairs(dropdown.Values) do
				table.insert(keys, key)
				labels[key] = tostring(labelText)
			end
			table.sort(keys, function(x, y)
				return labels[x] < labels[y]
			end)
		end
		dropdown.Options = keys
	end

	local function toKey(value)
		if value == nil then
			return nil
		end
		if labels[value] ~= nil then
			return value
		end
		for _, key in ipairs(keys) do
			if labels[key] == value then
				return key
			end
		end
		return nil
	end

	local function displayOf(key)
		if dropdown.FormatDisplayValue then
			local ok, result = pcall(dropdown.FormatDisplayValue, key)
			if ok and result ~= nil then
				return tostring(result)
			end
		end
		return labels[key] or tostring(key)
	end

	if dropdown.SpecialType then
		setSource(specialValues())
	else
		setSource(opts.Values or opts.Options or {})
	end

	local function setDisabledValues(list)
		dropdown.DisabledValues = {}
		for _, value in ipairs(list or {}) do
			local key = toKey(value)
			if key ~= nil then
				dropdown.DisabledValues[key] = true
			end
		end
	end
	setDisabledValues(opts.DisabledValues)

	-- normalise a value for this dropdown (index, key, label, array or dictionary)
	local function normalise(value)
		if dropdown.Multi then
			local result = {}
			if type(value) == "table" then
				if #value > 0 then
					for _, item in ipairs(value) do
						local key = toKey(item)
						if key ~= nil then
							result[key] = true
						end
					end
				else
					for item, enabled in pairs(value) do
						local key = toKey(item)
						if key ~= nil and enabled then
							result[key] = true
						end
					end
				end
			elseif type(value) == "number" and keys[value] ~= nil then
				result[keys[value]] = true
			elseif value ~= nil then
				local key = toKey(value)
				if key ~= nil then
					result[key] = true
				end
			end
			return result
		end
		if type(value) == "number" and keys[value] ~= nil and labels[value] == nil then
			return keys[value]
		end
		return toKey(value)
	end

	dropdown.Value = normalise(opts.Default)

	-- UI
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(0), Padding(4, 0, 5, 0) })
	local title = Label({
		Size = UDim2.new(1, 0, 0, opts.Description and 20 or 22),
		Text = dropdown.Text,
		TextSize = 14,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = 1,
		Theme = {},
		Parent = holder,
	})
	if opts.Description then
		dropdown._descLabel = DescriptionLabel(holder, opts.Description, 0, 0, {
			Size = UDim2.new(1, 0, 0, 22),
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 2,
		})
	end
	local box = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 3,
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
		Theme = {},
		Parent = box,
	})
	local setChevron = Chevron(box)

	-- multi-select values show as small tags in the box
	local tagStrip = nil
	if dropdown.Multi then
		tagStrip = Create("Frame", {
			Position = UDim2.fromOffset(7, 0),
			Size = UDim2.new(1, -40, 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Visible = false,
			Parent = box,
		}, { List(4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	end

	-- the list opens as a floating card over the page (it lives in the window's ScreenGui)
	local popup = Create("Frame", {
		Name = "DropdownList",
		Size = UDim2.fromOffset(200, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 300,
		Parent = window._gui,
	})
	local popupScale = Create("UIScale", { Parent = popup })
	local popupShadow = PopupShadow(popup)
	local listClip = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = popup,
	})
	local listBox = Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, 0),
		Theme = { BackgroundColor3 = "Section" },
		Parent = listClip,
	}, { Corner(8) })
	Stroke().Parent = listBox
	holder.Destroying:Connect(function()
		popup:Destroy()
	end)

	local searchBox
	local searchHeight = 0
	if dropdown.Searchable then
		searchHeight = 34
		local searchFrame = Create("Frame", {
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 0, 28),
			Theme = { BackgroundColor3 = "Element" },
			Parent = listBox,
		}, { Corner(6) })
		searchBox = Create("TextBox", {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			BackgroundTransparency = 1,
			PlaceholderText = "Search...",
			ClearTextOnFocus = false,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" },
			Parent = searchFrame,
		})
	end

	local scroll = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, searchHeight),
		Size = UDim2.new(1, 0, 1, -searchHeight),
		BackgroundTransparency = 1,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Theme = { ScrollBarImageColor3 = "TextMuted" },
		Parent = listBox,
	}, { List(2), Padding(4, 4, 4, 4) })

	local optionButtons = {}

	local function isSelected(key)
		if dropdown.Multi then
			return dropdown.Value[key] == true
		end
		return dropdown.Value == key
	end

	local function displayText()
		if dropdown.Multi then
			local parts = {}
			for _, key in ipairs(keys) do
				if dropdown.Value[key] then
					table.insert(parts, displayOf(key))
				end
			end
			if #parts == 0 then
				return "None"
			end
			return table.concat(parts, ", ")
		end
		if dropdown.Value == nil then
			return "None"
		end
		return displayOf(dropdown.Value)
	end

	local function visibleCount()
		local count = 0
		for _, entry in ipairs(optionButtons) do
			if entry.Button.Visible then
				count = count + 1
			end
		end
		return count
	end

	local function openHeight()
		local count = math.max(1, math.min(visibleCount(), maxVisible))
		return searchHeight + count * 28 + (count - 1) * 2 + 8
	end

	local tagToken = 0
	local function renderTags()
		if not tagStrip then
			return
		end
		tagToken = tagToken + 1
		local token = tagToken
		for _, child in ipairs(tagStrip:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end
		local theme = Lib.Theme
		local selected = {}
		for _, key in ipairs(keys) do
			if dropdown.Value[key] then
				table.insert(selected, key)
			end
		end
		tagStrip.Visible = #selected > 0
		valueLabel.Visible = #selected == 0
		local function makeTag(text, order, muted)
			local tag = Create("Frame", {
				Size = UDim2.fromOffset(0, 22),
				AutomaticSize = AUTO_X,
				BackgroundColor3 = muted and theme.ElementHover or theme.Accent,
				BackgroundTransparency = muted and 0 or 0.8,
				LayoutOrder = order,
				Parent = tagStrip,
			}, { Corner(6), Padding(0, 7, 0, 7) })
			Label({
				Name = "Text",
				Size = UDim2.fromOffset(0, 22),
				AutomaticSize = AUTO_X,
				Text = text,
				TextSize = 12,
				FontFace = GetFont(W_SEMI),
				TextColor3 = muted and theme.TextDim or theme.Text,
				Theme = {},
				Parent = tag,
			})
			return tag
		end
		local tags = {}
		for index, key in ipairs(selected) do
			table.insert(tags, makeTag(displayOf(key), index, false))
		end
		if #tags == 0 then
			return
		end
		local more = makeTag("", #tags + 1, true)
		more.Visible = false
		-- after layout: hide the tags that don't fit and show "+N" instead
		task.spawn(function()
			RunService.Heartbeat:Wait()
			if token ~= tagToken or not tagStrip.Parent then
				return
			end
			local right = tagStrip.AbsolutePosition.X + tagStrip.AbsoluteSize.X
			local last = tags[#tags]
			if last.AbsolutePosition.X + last.AbsoluteSize.X <= right + 0.5 then
				return
			end
			local limit = right - 40 * window._scale.Scale
			local hidden = 0
			for _, tag in ipairs(tags) do
				if tag.AbsolutePosition.X + tag.AbsoluteSize.X > limit then
					tag.Visible = false
					hidden = hidden + 1
				end
			end
			more.Text.Text = "+" .. hidden
			more.Visible = true
		end)
	end

	-- keeps the card under the box (or above it when there is no room below)
	local function placePopup(resize)
		local factor = window._scale.Scale
		popupScale.Scale = factor
		local height = openHeight()
		local boxPosition, boxSize = ScreenPosition(box), box.AbsoluteSize
		popup.Size = UDim2.fromOffset(boxSize.X / math.max(factor, 0.01), height + 2)
		listBox.Size = UDim2.new(1, -2, 0, height)
		local screen = window._gui.AbsoluteSize
		local scaled = (height + 2) * factor
		local below = boxPosition.Y + boxSize.Y + 6
		local flipped = below + scaled > screen.Y - 8 and boxPosition.Y - 6 - scaled > 8
		popup.Position = UDim2.fromOffset(boxPosition.X, flipped and (boxPosition.Y - 6 - scaled) or below)
		local edge = flipped and 1 or 0
		listClip.AnchorPoint = Vector2.new(0, edge)
		listClip.Position = UDim2.fromScale(0, edge)
		listBox.AnchorPoint = Vector2.new(0, edge)
		listBox.Position = UDim2.new(0, 1, edge, flipped and -1 or 1)
		if resize then
			Tween(listClip, { Size = UDim2.new(1, 0, 0, height + 2) }, 0.2)
		end
	end

	function dropdown._render(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.18
		for _, entry in ipairs(optionButtons) do
			local selected = isSelected(entry.Key)
			local disabled = dropdown.DisabledValues[entry.Key] == true
			local color = theme.TextDim
			if disabled then
				color = theme.TextMuted
			elseif selected then
				color = theme.Text
			end
			Animate(entry.Label, { TextColor3 = color }, time)
			Animate(entry.Dot, {
				Size = selected and UDim2.fromOffset(6, 6) or UDim2.fromOffset(0, 0),
				BackgroundTransparency = selected and 0 or 1,
			}, time)
		end
		valueLabel.Text = displayText()
		renderTags()
		local textColor = dropdown.Disabled and theme.TextMuted or (dropdown.Risky and theme.Error or theme.Text)
		Animate(title, { TextColor3 = textColor }, time)
		Animate(valueLabel, { TextColor3 = dropdown.Disabled and theme.TextMuted or theme.Text }, time)
	end

	function dropdown._setText(text)
		title.Text = text
	end

	local popupToken = 0
	local follow = nil
	function dropdown:SetOpen(open)
		open = (open and not self.Disabled) and true or false
		if open == self.Open then
			if open then
				placePopup(true)
			end
			return self
		end
		self.Open = open
		setChevron(open)
		Tween(boxStroke, { Color = open and Lib.Theme.Accent or Lib.Theme.Stroke }, 0.2)
		popupToken = popupToken + 1
		local token = popupToken
		if follow then
			follow:Disconnect()
			follow = nil
		end
		if open then
			OpenPopup(popup, function()
				dropdown:SetOpen(false)
			end, { box })
			placePopup(false)
			popup.Visible = true
			listClip.Size = UDim2.new(1, 0, 0, 0)
			Tween(listClip, { Size = UDim2.new(1, 0, 0, openHeight() + 2) }, 0.28)
			popupShadow.ImageTransparency = 1
			Tween(popupShadow, { ImageTransparency = 0.5 }, 0.28)
			follow = RunService.RenderStepped:Connect(function()
				if not AnchorVisible(window, box) then
					dropdown:SetOpen(false)
					return
				end
				placePopup(false)
			end)
		else
			ForgetPopup(popup)
			Tween(listClip, { Size = UDim2.new(1, 0, 0, 0) }, 0.18)
			Tween(popupShadow, { ImageTransparency = 1 }, 0.18)
			task.delay(0.19, function()
				if token == popupToken then
					popup.Visible = false
				end
			end)
		end
		return self
	end

	function dropdown:SetValue(value, silent)
		self.Value = normalise(value)
		SyncFlag(self)
		self._render(false)
		if not silent then
			self:_emit(self.Value)
		end
		return self
	end

	function dropdown:GetActiveValues()
		if self.Multi then
			local list = {}
			for _, key in ipairs(keys) do
				if self.Value[key] then
					table.insert(list, key)
				end
			end
			return list
		end
		return self.Value
	end

	local function choose(key)
		if dropdown.DisabledValues[key] then
			return
		end
		if dropdown.Multi then
			local copy = table.clone(dropdown.Value)
			if copy[key] then
				copy[key] = nil
			else
				copy[key] = true
			end
			dropdown:SetValue(copy)
		else
			if dropdown.Value == key and dropdown.AllowNull then
				dropdown:SetValue(nil)
			else
				dropdown:SetValue(key)
			end
			dropdown:SetOpen(false)
		end
	end

	local function applySearch()
		local query = searchBox and string.lower(searchBox.Text) or ""
		for _, entry in ipairs(optionButtons) do
			entry.Button.Visible = query == "" or string.find(string.lower(displayOf(entry.Key)), query, 1, true) ~= nil
		end
		if dropdown.Open then
			placePopup(true)
		end
	end

	local function build()
		for _, entry in ipairs(optionButtons) do
			entry.Button:Destroy()
		end
		optionButtons = {}
		for index, key in ipairs(keys) do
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
				Text = displayOf(key),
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
				if not dropdown.DisabledValues[key] then
					Tween(button, { BackgroundTransparency = 0 }, 0.15)
				end
			end)
			Connect(window, button.MouseLeave, function()
				Tween(button, { BackgroundTransparency = 1 }, 0.15)
			end)
			Connect(window, button.Activated, function()
				choose(key)
			end)
			table.insert(optionButtons, { Key = key, Button = button, Label = optionLabel, Dot = dot })
		end
		applySearch()
		dropdown._render(true)
	end

	-- replace the option list (keeps the current selection when it still exists)
	function dropdown:SetValues(values)
		setSource(values)
		for _, mirror in ipairs(self._mirrors or {}) do
			mirror:SetValues(values)
		end
		setDisabledValues(nil)
		self.Value = normalise(self.Value)
		SyncFlag(self)
		build()
		if self.Open then
			self:SetOpen(true)
		end
		return self
	end

	function dropdown:Refresh(values, keepSelection)
		self:SetValues(values)
		if not keepSelection then
			self:SetValue(self.Multi and {} or nil, true)
		end
		return self
	end

	function dropdown:AddValues(values)
		local list = table.clone(keys)
		for _, value in ipairs(type(values) == "table" and values or { values }) do
			if not table.find(list, value) then
				table.insert(list, value)
			end
		end
		return self:SetValues(list)
	end

	function dropdown:SetDisabledValues(list)
		setDisabledValues(list)
		self._render(false)
		return self
	end

	Connect(window, box.Activated, function()
		dropdown:SetOpen(not dropdown.Open)
	end)
	Connect(window, box.MouseEnter, function()
		if not dropdown.Disabled then
			Tween(box, { BackgroundColor3 = Lib.Theme.ElementHover }, 0.15)
		end
	end)
	Connect(window, box.MouseLeave, function()
		Tween(box, { BackgroundColor3 = Lib.Theme.Element }, 0.15)
	end)
	if searchBox then
		Connect(window, searchBox:GetPropertyChangedSignal("Text"), applySearch)
	end
	if dropdown.SpecialType then
		local function refreshSpecial()
			task.defer(function()
				if holder.Parent then
					dropdown:SetValues(specialValues())
				end
			end)
		end
		if dropdown.SpecialType == "Player" then
			Connect(window, Players.PlayerAdded, refreshSpecial)
			Connect(window, Players.PlayerRemoving, refreshSpecial)
		else
			Connect(window, Teams.ChildAdded, refreshSpecial)
			Connect(window, Teams.ChildRemoved, refreshSpecial)
		end
	end
	AddHook(window, function()
		dropdown._render(false)
	end)

	-- keyboard / gamepad: Enter opens the list, arrows move, Enter picks, Backspace / B closes
	local navIndex = 0
	local function navOptions()
		local list = {}
		for _, entry in ipairs(optionButtons) do
			if entry.Button.Visible and not dropdown.DisabledValues[entry.Key] then
				table.insert(list, entry)
			end
		end
		return list
	end
	local function navHighlight(list)
		for _, entry in ipairs(optionButtons) do
			Tween(entry.Button, { BackgroundTransparency = 1 }, 0.12)
		end
		local entry = list[navIndex]
		if not entry then
			return
		end
		Tween(entry.Button, { BackgroundTransparency = 0 }, 0.12)
		local factor = window:_unscale(1)
		local canvas = scroll.CanvasPosition.Y
		local top = (entry.Button.AbsolutePosition.Y - scroll.AbsolutePosition.Y) * factor + canvas
		local height = entry.Button.AbsoluteSize.Y * factor
		local view = scroll.AbsoluteSize.Y * factor
		if top < canvas then
			scroll.CanvasPosition = Vector2.new(0, math.max(0, top - 4))
		elseif top + height > canvas + view then
			scroll.CanvasPosition = Vector2.new(0, top + height - view + 4)
		end
	end
	dropdown._nav = {
		target = box,
		captures = function()
			return dropdown.Open
		end,
		activate = function()
			if not dropdown.Open then
				dropdown:SetOpen(true)
				local list = navOptions()
				navIndex = 1
				for index, entry in ipairs(list) do
					if isSelected(entry.Key) then
						navIndex = index
						break
					end
				end
				task.delay(0.05, function()
					navHighlight(list)
				end)
				return
			end
			local entry = navOptions()[navIndex]
			if entry then
				choose(entry.Key)
			end
			navHighlight(dropdown.Open and navOptions() or {})
		end,
		move = function(direction)
			local list = navOptions()
			if #list == 0 then
				return
			end
			navIndex = math.clamp(navIndex + direction, 1, #list)
			navHighlight(list)
		end,
		cancel = function()
			dropdown:SetOpen(false)
			navHighlight({})
		end,
		adjust = function(direction)
			if dropdown.Multi then
				return
			end
			local list = navOptions()
			if #list == 0 then
				return
			end
			local current = 0
			for index, entry in ipairs(list) do
				if entry.Key == dropdown.Value then
					current = index
					break
				end
			end
			local nextIndex
			if current == 0 then
				nextIndex = direction > 0 and 1 or #list
			else
				nextIndex = math.clamp(current + direction, 1, #list)
			end
			dropdown:SetValue(list[nextIndex].Key)
		end,
	}

	build()
	RegisterIdx(dropdown, "Options")
	dropdown._titleLabel = title
	return self:_register(dropdown, holder, box)
end

-------------------------------------------------------------------- Button
local function ButtonOpts(a, b)
	if type(a) == "table" then
		return a
	end
	if type(b) == "table" then
		b.Text = b.Text or a
		return b
	end
	return { Text = a, Func = b }
end

function Section:AddButton(a, b)
	local window = self.Window
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	local group = {}

	local function relayout()
		local count = #group
		for index, item in ipairs(group) do
			item._slot.Size = UDim2.new(1 / count, -(8 * (count - 1)) / count, 0, 34)
			item._slot.LayoutOrder = index
		end
	end

	local function makeButton(opts)
		local primary = opts.Style == "Primary"
		local button: any = NewElement("Button", opts.Idx, opts)
		button.DoubleClick = opts.DoubleClick == true
		button.Confirm = opts.Confirm
		button._armed = false

		-- the button lifts off a soft shadow when hovered and presses down when clicked
		local slot = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			Parent = holder,
		})
		local lift = MakeHalo(slot, 5, 1, 8, nil, 3)
		local instance = Create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			Text = button.Text,
			TextSize = 13,
			FontFace = GetFont(W_SEMI),
			ClipsDescendants = true,
			ZIndex = 2,
			Theme = { BackgroundColor3 = primary and "Accent" or "Element" },
			Parent = slot,
		}, { Corner(8) })
		button._slot = slot
		local stroke = Stroke(primary and "Accent" or "Stroke")
		stroke.Parent = instance
		local fill = nil
		if primary then
			fill = GradientButton(instance, 8)
			stroke.Transparency = 1
		end
		local scale = Create("UIScale", { Parent = instance })
		button._instance = instance

		function button._render(instant)
			local theme = Lib.Theme
			local color = primary and theme.Knob or theme.Text
			if button.Risky then
				color = theme.Error
			end
			if button._armed then
				color = primary and theme.Knob or theme.Accent
			end
			if button.Disabled then
				color = theme.TextMuted
			end
			Animate(instance, { TextColor3 = color }, instant and 0 or 0.15)
			if fill then
				Animate(fill, { BackgroundTransparency = button.Disabled and 0.6 or 0 }, instant and 0 or 0.15)
			end
		end

		function button._setText(text)
			instance.Text = text
		end

		function button:Fire()
			self:_emit()
		end

		-- sub button next to this one: button:AddButton(text, func) | ({ Text, Func })
		function button:AddButton(c, d)
			local sub = makeButton(ButtonOpts(c, d))
			table.insert(group, sub)
			relayout()
			return sub
		end

		Connect(window, instance.MouseEnter, function()
			if button.Disabled then
				return
			end
			if fill then
				Tween(fill, { BackgroundTransparency = 0.12 }, 0.15)
			else
				Tween(instance, { BackgroundColor3 = Lib.Theme.ElementHover }, 0.15)
			end
			Tween(instance, { Position = UDim2.fromOffset(0, -1) }, 0.18)
			SetHalo(lift, 0.7, 0.18)
		end)
		Connect(window, instance.MouseLeave, function()
			if fill then
				Tween(fill, { BackgroundTransparency = button.Disabled and 0.6 or 0 }, 0.15)
			else
				Tween(instance, { BackgroundColor3 = Lib.Theme.Element }, 0.15)
			end
			Tween(scale, { Scale = 1 }, 0.15)
			Tween(instance, { Position = UDim2.fromOffset(0, 0) }, 0.2)
			SetHalo(lift, 1, 0.2)
		end)
		Connect(window, instance.MouseButton1Down, function()
			if not button.Disabled then
				Tween(scale, { Scale = 0.97 }, 0.08)
				Tween(instance, { Position = UDim2.fromOffset(0, 1) }, 0.08)
				SetHalo(lift, 0.88, 0.08)
			end
		end)
		Connect(window, instance.MouseButton1Up, function()
			Tween(scale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
			Tween(instance, { Position = UDim2.fromOffset(0, -1) }, 0.3, Enum.EasingStyle.Back)
			SetHalo(lift, 0.7, 0.2)
		end)
		local function fire()
			if button.Confirm then
				local info = type(button.Confirm) == "table" and button.Confirm or {}
				local risky = info.Risky
				if risky == nil then
					risky = button.Risky
				end
				window:Confirm({
					Title = info.Title or "Are you sure?",
					Content = info.Content or info.Text or ('This will run "' .. Escape(button.Text) .. '".'),
					ConfirmText = info.ConfirmText or button.Text,
					CancelText = info.CancelText,
					Risky = risky,
					Callback = function(confirmed)
						if confirmed then
							button:_emit()
						end
					end,
				})
				return
			end
			button:_emit()
		end

		local function press(ripple)
			if button.Disabled then
				return
			end
			if ripple then
				Ripple(window, instance)
			end
			if button.DoubleClick and not button._armed then
				button._armed = true
				instance.Text = "Are you sure?"
				button._render(false)
				task.delay(2, function()
					if button._armed then
						button._armed = false
						instance.Text = button.Text
						button._render(false)
					end
				end)
				return
			end
			if button._armed then
				button._armed = false
				instance.Text = button.Text
				button._render(false)
			end
			fire()
		end
		Connect(window, instance.Activated, function()
			press(true)
		end)
		button._nav = {
			target = instance,
			activate = function()
				press(false)
			end,
		}
		AddHook(window, function()
			button._render(false)
		end)
		button._render(true)
		if button.Tooltip or button.DisabledTooltip then
			window:_attachTooltip(instance, function()
				if button.Disabled and button.DisabledTooltip then
					return button.DisabledTooltip
				end
				return button.Tooltip
			end)
		end
		if button.Idx then
			Lib.Buttons[button.Idx] = button
		end
		return button
	end

	local opts = ButtonOpts(a, b)
	local first = makeButton(opts)
	first._navGroup = group
	table.insert(group, first)
	relayout()
	table.insert(self.Elements, { Frame = holder, Object = first, Section = self })
	first._frame = holder
	holder.Visible = first.Visible ~= false
	return first
end

-------------------------------------------------------------------- Keybind (standalone row)
function Section:AddKeybind(a, b)
	local idx, opts = ParseArgs(a, b)
	local holder, row, label, addons, descLabel = self:_row(opts.Text or opts.Name or "Keybind", 30, 0, opts.Description)
	Bind(label, "TextColor3", "Text")
	local picker: any = BuildKeyPicker(self.Window, addons, idx, opts, 1, nil, false)
	picker._descLabel = descLabel
	picker._titleLabel = label
	picker._setText = function(text)
		label.Text = text
	end
	picker._nav = {
		target = row,
		activate = function()
			task.delay(0.05, function()
				if not picker.Disabled then
					picker.Listening = true
					picker:_render()
				end
			end)
		end,
	}
	return self:_register(picker, holder, row)
end
Section.AddKeyPicker = Section.AddKeybind

-------------------------------------------------------------------- ColorPicker (standalone row)
function Section:AddColorPicker(a, b)
	local idx, opts = ParseArgs(a, b)
	local holder, row, label, addons, descLabel = self:_row(opts.Text or opts.Name or "Color", 30, 0, opts.Description)
	Bind(label, "TextColor3", "Text")
	local picker: any = BuildColorPicker(self.Window, addons, holder, idx, opts, 1, 2)
	picker._descLabel = descLabel
	picker._titleLabel = label
	table.insert(picker._anchors, row)
	picker._setText = function(text)
		label.Text = text
	end
	Connect(self.Window, row.Activated, function()
		picker:SetOpen(not picker.Open)
	end)
	picker._nav = {
		target = row,
		activate = function()
			picker:SetOpen(not picker.Open)
		end,
	}
	return self:_register(picker, holder, row)
end

-------------------------------------------------------------------- Input
function Section:AddInput(a, b)
	local idx, opts = ParseArgs(a, b)
	local window = self.Window
	local input: any = NewElement("Input", idx, opts)
	input.Value = tostring(opts.Default or "")
	input.Numeric = opts.Numeric == true
	input.Finished = opts.Finished == true
	input.MaxLength = opts.MaxLength

	local descShift = opts.Description and 18 or 0
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 65 + descShift),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local title = Label({
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 0, 22),
		Text = input.Text,
		TextSize = 14,
		Theme = {},
		Parent = holder,
	})
	if opts.Description then
		input._descLabel = DescriptionLabel(holder, opts.Description, 0, 21)
	end
	local box = Create("Frame", {
		Position = UDim2.fromOffset(0, 26 + descShift),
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
		ClearTextOnFocus = opts.ClearTextOnFocus == true or opts.ClearOnFocus == true,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { PlaceholderColor3 = "TextMuted" },
		Parent = box,
	})

	local function sanitize(text)
		if input.Numeric and text ~= "" and text ~= "-" and tonumber(text) == nil then
			return input.Value
		end
		if input.MaxLength and #text > input.MaxLength then
			return string.sub(text, 1, input.MaxLength)
		end
		return text
	end

	local function outValue()
		if input.Numeric then
			return tonumber(input.Value) or 0
		end
		return input.Value
	end

	function input._render(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.2
		Animate(title, { TextColor3 = input.Disabled and theme.TextMuted or (input.Risky and theme.Error or theme.Text) }, time)
		Animate(textBox, { TextColor3 = input.Disabled and theme.TextMuted or theme.Text }, time)
		textBox.TextEditable = not input.Disabled
	end

	function input._setText(text)
		title.Text = text
	end

	function input:SetValue(text, silent)
		self.Value = sanitize(tostring(text or ""))
		textBox.Text = self.Value
		SyncFlag(self)
		if not silent then
			self:_emit(outValue())
		end
		return self
	end

	Connect(window, textBox.Focused, function()
		Tween(stroke, { Color = Lib.Theme.Accent }, 0.2)
	end)
	Connect(window, textBox.FocusLost, function(enterPressed)
		Tween(stroke, { Color = Lib.Theme.Stroke }, 0.2)
		if input.Finished then
			input.Value = sanitize(textBox.Text)
			textBox.Text = input.Value
			SyncFlag(input)
			if enterPressed then
				input:_emit(outValue())
			end
		end
	end)
	Connect(window, textBox:GetPropertyChangedSignal("Text"), function()
		if input.Finished then
			return
		end
		local clean = sanitize(textBox.Text)
		if clean ~= textBox.Text then
			textBox.Text = clean
			return
		end
		if clean == input.Value then
			return
		end
		input.Value = clean
		SyncFlag(input)
		input:_emit(outValue())
	end)
	AddHook(window, function()
		input._render(false)
	end)

	input._nav = {
		target = box,
		activate = function()
			task.defer(function()
				if not input.Disabled then
					textBox:CaptureFocus()
				end
			end)
		end,
	}
	input._contextTargets = { box, textBox }

	input._render(true)
	RegisterIdx(input, "Options")
	input._titleLabel = title
	return self:_register(input, holder, box)
end
Section.AddTextbox = Section.AddInput

-------------------------------------------------------------------- Key box (Obsidian key tabs)
function Section:AddKeyBox(a, b)
	local callback = type(a) == "function" and a or b
	local opts = type(a) == "table" and a or {}
	local input = self:AddInput({
		Text = opts.Text or "Key",
		Placeholder = opts.Placeholder or "Enter your key...",
		Finished = true,
	})
	self:AddButton({
		Text = opts.ButtonText or "Submit",
		Style = "Primary",
		Func = function()
			SafeCall(callback or opts.Callback, input.Value)
		end,
	})
	return input
end

-------------------------------------------------------------------- Label
-- AddLabel("text") | AddLabel("text", doesWrap, idx) | AddLabel(idx, { Text = ... }) | AddLabel({ Text = ... })
function Section:AddLabel(a, b, c)
	local idx, opts
	if type(a) == "table" then
		opts = a
	elseif type(b) == "table" then
		idx = a
		opts = b
	else
		opts = { Text = a, DoesWrap = b }
		idx = c
	end
	local window = self.Window
	local labelObject: any = NewElement("Label", idx, opts)
	labelObject.Text = tostring(opts.Text or "")
	labelObject.Name = labelObject.Text
	labelObject._addonOrder = 0
	labelObject._panelOrder = 1
	labelObject._hasAddons = false

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(0) })
	local row = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = holder,
	}, { Create("UISizeConstraint", { MinSize = Vector2.new(0, 28) }) })
	local text = Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Text = labelObject.Text,
		TextSize = opts.Size or opts.TextSize or 13,
		TextWrapped = opts.DoesWrap ~= false,
		TextTruncate = opts.DoesWrap == false and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None,
		RichText = true,
		Theme = {},
		Parent = row,
	})
	Padding(6, 0, 6, 0).Parent = text
	local addons = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0, 14),
		Size = UDim2.new(0, 0, 0, 28),
		AutomaticSize = AUTO_X,
		BackgroundTransparency = 1,
		Parent = row,
	}, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	Connect(window, addons:GetPropertyChangedSignal("AbsoluteSize"), function()
		text.Size = UDim2.new(1, -(window:_unscale(addons.AbsoluteSize.X) + (labelObject._hasAddons and 10 or 0)), 0, 0)
	end)

	function labelObject._render(instant)
		local theme = Lib.Theme
		local color = theme.TextDim
		if labelObject._hasAddons then
			color = theme.Text
		end
		if opts.Color and theme[opts.Color] then
			color = theme[opts.Color]
		end
		if labelObject.Risky then
			color = theme.Error
		end
		Animate(text, { TextColor3 = color }, instant and 0 or 0.2)
	end

	function labelObject._setText(value)
		text.Text = value
	end

	function labelObject:AddColorPicker(d, e)
		local pickerIdx, pickerOpts = ParseArgs(d, e)
		self._hasAddons = true
		self._addonOrder = self._addonOrder + 1
		self._panelOrder = self._panelOrder + 1
		BuildColorPicker(window, addons, holder, pickerIdx, pickerOpts, self._addonOrder, self._panelOrder)
		self._render(true)
		return self
	end

	function labelObject:AddKeyPicker(d, e)
		local pickerIdx, pickerOpts = ParseArgs(d, e)
		self._hasAddons = true
		self._addonOrder = self._addonOrder + 1
		pickerOpts.Text = pickerOpts.Text or self.Text
		BuildKeyPicker(window, addons, pickerIdx, pickerOpts, self._addonOrder, nil, false)
		self._render(true)
		return self
	end
	labelObject.AddKeybind = labelObject.AddKeyPicker

	function labelObject:SetValue(value)
		return self:SetText(value)
	end

	AddHook(window, function()
		labelObject._render(false)
	end)
	labelObject._render(true)
	if labelObject.Idx then
		Lib.Labels[labelObject.Idx] = labelObject
	end
	return self:_register(labelObject, holder)
end

-------------------------------------------------------------------- Paragraph
function Section:AddParagraph(a, b)
	local _, opts = ParseArgs(a, b)
	if type(a) == "string" and type(b) == "string" then
		opts = { Title = a, Content = b }
	end
	local paragraph: any = NewElement("Paragraph", nil, opts)
	paragraph.Text = tostring(opts.Title or opts.Text or "")
	paragraph.Name = paragraph.Text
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
		Text = paragraph.Text,
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextWrapped = true,
		LayoutOrder = 1,
		Parent = holder,
	})
	local contentLabel = Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Text = tostring(opts.Content or ""),
		FontFace = GetFont(W_REG),
		TextSize = 13,
		TextWrapped = true,
		RichText = true,
		LayoutOrder = 2,
		Theme = { TextColor3 = "TextDim" },
		Parent = holder,
	})

	function paragraph._setText(value)
		titleLabel.Text = value
	end

	function paragraph:SetContent(value)
		contentLabel.Text = tostring(value)
		return self
	end

	function paragraph:SetValue(titleText, contentText)
		if titleText then
			self:SetText(titleText)
		end
		if contentText then
			self:SetContent(contentText)
		end
		return self
	end

	return self:_register(paragraph, holder)
end

-------------------------------------------------------------------- Divider
function Section:AddDivider(a)
	local opts = type(a) == "table" and a or { Text = a }
	local divider: any = NewElement("Divider", nil, { Text = opts.Text or "" })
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
	return self:_register(divider, holder)
end

-------------------------------------------------------------------- Progress bar
function Section:AddProgressBar(a, b)
	local idx, opts = ParseArgs(a, b)
	local window = self.Window
	local bar: any = NewElement("ProgressBar", idx, opts)
	bar.Max = tonumber(opts.Max) or 100
	bar.Value = math.clamp(tonumber(opts.Default) or 0, 0, bar.Max)
	bar.Suffix = opts.Suffix
	bar.ShowValue = opts.ShowValue ~= false
	bar.FormatDisplayValue = opts.FormatDisplayValue
	bar.Color = opts.Color
	local titleText = opts.Text or opts.Name or opts.Title
	bar.Text = titleText or ""

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, titleText and 42 or 22),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local title = Label({
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, -70, 0, 20),
		Text = bar.Text,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = titleText ~= nil,
		Theme = {},
		Parent = holder,
	})
	local valueLabel = Label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.fromOffset(70, 20),
		Text = "",
		FontFace = MonoFont(),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Visible = titleText ~= nil and bar.ShowValue,
		Theme = { TextColor3 = "TextDim" },
		Parent = holder,
	})
	local track = Create("Frame", {
		Position = UDim2.fromOffset(0, titleText and 28 or 8),
		Size = UDim2.new(1, 0, 0, 6),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Parent = track,
	}, { Round() })
	local fillGradient = AccentGradient(fill, 0)
	if opts.Animated ~= false then
		AddShine(fill)
	end

	local function display()
		if bar.FormatDisplayValue then
			local ok, result = pcall(bar.FormatDisplayValue, bar, bar.Value, bar.Max)
			if ok and result ~= nil then
				return tostring(result)
			end
		end
		if bar.Suffix then
			return tostring(math.floor(bar.Value * 100 + 0.5) / 100) .. bar.Suffix
		end
		return string.format("%d%%", math.floor(bar.Value / math.max(bar.Max, 1e-9) * 100 + 0.5))
	end

	function bar._render(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.35
		local percent = bar.Max > 0 and math.clamp(bar.Value / bar.Max, 0, 1) or 0
		local color = bar.Color
		if type(color) == "string" then
			color = theme[color]
		end
		-- the default (accent) colour uses the accent gradient; any other colour is flat
		local accent = typeof(color) ~= "Color3" or bar.Color == "Accent"
		if accent then
			color = Color3.new(1, 1, 1)
		end
		fillGradient.Enabled = accent
		Animate(fill, { Size = UDim2.fromScale(percent, 1), BackgroundColor3 = color }, time)
		Animate(title, { TextColor3 = bar.Disabled and theme.TextMuted or theme.Text }, instant and 0 or 0.2)
		valueLabel.Text = display()
	end

	function bar._setText(text)
		title.Text = text
	end

	function bar:SetValue(value, silent)
		value = tonumber(value)
		if not value then
			return self
		end
		value = math.clamp(value, 0, self.Max)
		local changed = value ~= self.Value
		self.Value = value
		SyncFlag(self)
		self._render(false)
		if changed and not silent then
			self:_emit(value)
		end
		return self
	end

	function bar:Increment(amount)
		return self:SetValue(self.Value + (tonumber(amount) or 1))
	end

	function bar:SetMax(value)
		self.Max = math.max(tonumber(value) or 100, 0)
		return self:SetValue(self.Value)
	end

	function bar:SetColor(color)
		self.Color = color
		self._render(false)
		return self
	end

	AddHook(window, function()
		bar._render(false)
	end)
	bar._render(true)
	RegisterIdx(bar, "Options")
	bar._titleLabel = title
	return self:_register(bar, holder)
end

-------------------------------------------------------------------- Stages (Ready > Cast > Lure > Reel > Caught)
-- Value is the current stage number. 0 = not started, #Stages + 1 = all complete.
function Section:AddStages(a, b)
	local idx, opts = ParseArgs(a, b)
	local window = self.Window
	local stages: any = NewElement("Stages", idx, opts)
	stages.Stages = opts.Stages or opts.Values or {}
	local titleText = opts.Text or opts.Name or opts.Title
	local top = titleText and 36 or 8

	local function toIndex(value)
		if type(value) == "string" then
			return table.find(stages.Stages, value)
		end
		value = tonumber(value)
		return value and math.clamp(math.floor(value), 0, #stages.Stages + 1) or nil
	end
	stages.Value = toIndex(opts.Default) or 1

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, top + 68),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local panel = Create("Frame", {
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.new(1, 0, 1, -6),
		Theme = { BackgroundColor3 = "Background" },
		Parent = holder,
	}, { Corner(8) })
	Stroke("Stroke", 1, 0.4).Parent = panel
	local title, chip
	if titleText then
		local icon, setIconColor = MakeIcon(panel, opts.Icon or "activity", 15, 9, 1.6)
		icon.Position = UDim2.fromOffset(12, 10)
		setIconColor(Lib.Theme.Accent, 0)
		AddHook(window, function()
			setIconColor(Lib.Theme.Accent, 0.3)
		end)
		title = Label({
			Position = UDim2.fromOffset(34, 8),
			Size = UDim2.new(1, -130, 0, 20),
			Text = stages.Text,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = panel,
		})
		-- the name of the current stage
		chip = Create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 8),
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = AUTO_X,
			TextSize = 11,
			FontFace = GetFont(W_SEMI),
			Theme = { BackgroundColor3 = "Element", TextColor3 = "Accent" },
			Parent = panel,
		}, { Corner(6), Padding(0, 8, 0, 8) })
	end
	local strip = Create("Frame", {
		Position = UDim2.fromOffset(4, top),
		Size = UDim2.new(1, -8, 0, 56),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	local nodes = {}

	local function build()
		for _, child in ipairs(strip:GetChildren()) do
			child:Destroy()
		end
		nodes = {}
		local count = #stages.Stages
		for index, name in ipairs(stages.Stages) do
			local center = (index - 0.5) / count
			local node: any = {}
			node.Circle = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(center, 0, 0, 16),
				Size = UDim2.fromOffset(22, 22),
				ZIndex = 2,
				BackgroundColor3 = Lib.Theme.Element,
				Parent = strip,
			}, { Round() })
			node.Stroke = Create("UIStroke", { Color = Lib.Theme.Stroke, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = node.Circle })
			node.Fill = Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Parent = node.Circle,
			}, { Round() })
			AccentFill(node.Fill, 45)
			node.Number = Label({
				Size = UDim2.fromScale(1, 1),
				Text = tostring(index),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 2,
				Theme = { TextColor3 = "TextMuted" },
				Parent = node.Circle,
			})
			node.Dot = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(0, 0),
				ZIndex = 2,
				Parent = node.Circle,
			}, { Round() })
			AccentFill(node.Dot, 45)
			node.Check, node.SetCheck = MakeIcon(node.Circle, "check", 13, 6, 2)
			node.Check.AnchorPoint = Vector2.new(0.5, 0.5)
			node.Check.Position = UDim2.fromScale(0.5, 0.5)
			node.Check.ZIndex = 3
			-- outer ring around the current stage
			local ring = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 7, 1, 7),
				BackgroundTransparency = 1,
				Parent = node.Circle,
			}, { Round() })
			node.Ring = Create("UIStroke", { Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring })
			Bind(node.Ring, "Color", "Accent")
			node.Label = Label({
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(center, 0, 0, 34),
				Size = UDim2.new(1 / count, -2, 0, 16),
				Text = tostring(name),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Theme = {},
				Parent = strip,
			})
			if index < count then
				local line = Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(center, 16, 0, 16),
					Size = UDim2.new(1 / count, -32, 0, 2),
					Theme = { BackgroundColor3 = "Stroke" },
					Parent = strip,
				}, { Round() })
				node.Line = Create("Frame", { Size = UDim2.fromScale(0, 1), Parent = line }, { Round() })
				AccentFill(node.Line, 0)
			end
			nodes[index] = node
		end
	end

	function stages._render(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.3
		for index, node in ipairs(nodes) do
			local done = index < stages.Value
			local current = index == stages.Value
			Animate(node.Circle, { BackgroundColor3 = theme.Element }, time)
			Animate(node.Fill, { BackgroundTransparency = done and 0 or 1 }, time)
			Animate(node.Stroke, { Color = current and theme.Accent or theme.Stroke, Transparency = done and 1 or 0 }, time)
			Animate(node.Ring, { Transparency = current and 0.55 or 1 }, time)
			Animate(node.Dot, { Size = current and UDim2.fromOffset(8, 8) or UDim2.fromOffset(0, 0) }, time)
			node.Number.Visible = not done and not current
			node.Check.Visible = done
			node.SetCheck(theme.Knob, 0)
			Animate(node.Label, { TextColor3 = current and theme.Text or (done and theme.TextDim or theme.TextMuted) }, time)
			if node.Line then
				Animate(node.Line, { Size = UDim2.fromScale(done and 1 or 0, 1) }, time)
			end
		end
		if chip then
			local name = stages.Stages[stages.Value]
			chip.Text = name and tostring(name) or (stages.Value > #nodes and "Done" or "Waiting")
		end
	end

	function stages._setText(text)
		if title then
			title.Text = text
		end
	end

	-- SetValue(3) | SetValue("Reel")
	function stages:SetValue(value, silent)
		local index = toIndex(value)
		if not index then
			return self
		end
		local changed = index ~= self.Value
		self.Value = index
		SyncFlag(self)
		self._render(false)
		if changed and not silent then
			self:_emit(index)
		end
		return self
	end
	stages.SetStage = stages.SetValue

	function stages:GetStage()
		return self.Stages[self.Value]
	end

	function stages:Next()
		return self:SetValue(self.Value + 1)
	end

	function stages:Complete()
		return self:SetValue(#self.Stages + 1)
	end

	function stages:Reset()
		return self:SetValue(1)
	end

	function stages:SetStages(list)
		self.Stages = list or {}
		self.Value = toIndex(self.Value) or 1
		SyncFlag(self)
		build()
		self._render(true)
		return self
	end

	build()
	AddHook(window, function()
		stages._render(false)
	end)
	stages._render(true)
	RegisterIdx(stages, "Options")
	return self:_register(stages, holder)
end

-------------------------------------------------------------------- Stats (a grid of name / value cards)
-- AddStats({ Columns = 3, Stats = { { Name = "Cash", Value = 3030, Accent = true }, { "Level", 9 } } })
function Section:AddStats(a, b)
	local idx, opts = ParseArgs(a, b)
	local stats: any = NewElement("Stats", idx, opts)
	local columns = math.max(1, math.floor(tonumber(opts.Columns) or 3))
	stats.Value = {}
	local cards = {}
	local count = 0
	local gap = 6

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, {
		Padding(3, 0, 3, 0),
		Create("UIGridLayout", {
			CellPadding = UDim2.fromOffset(gap, gap),
			CellSize = UDim2.new(1 / columns, -math.ceil(gap * (columns - 1) / columns) - 1, 0, 50),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	-- adds a card, or updates the one with the same name
	function stats:AddStat(info)
		local name = tostring(info.Name or info[1] or "Stat")
		local value = info.Value
		if value == nil then
			value = info[2]
		end
		if not cards[name] then
			count = count + 1
			local card = Create("Frame", {
				LayoutOrder = count,
				Theme = { BackgroundColor3 = "Background" },
				Parent = holder,
			}, { Corner(8) })
			Stroke("Stroke", 1, 0.4).Parent = card
			Label({
				Position = UDim2.fromOffset(10, 7),
				Size = UDim2.new(1, -16, 0, 14),
				Text = name,
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Theme = { TextColor3 = "TextDim" },
				Parent = card,
			})
			local color = info.Color
			local themed = typeof(color) ~= "Color3"
			local label = Label({
				Position = UDim2.fromOffset(10, 23),
				Size = UDim2.new(1, -16, 0, 18),
				TextSize = 15,
				FontFace = GetFont(W_SEMI),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Theme = themed and { TextColor3 = color or (info.Accent and "Accent" or "Text") } or {},
				Parent = card,
			})
			if not themed then
				label.TextColor3 = color
			end
			cards[name] = label
		end
		cards[name].Text = value == nil and "-" or tostring(value)
		self.Value[name] = value
		return self
	end

	-- Set("Cash", 3030)
	function stats:Set(name, value)
		return self:AddStat({ Name = name, Value = value })
	end

	-- SetValue({ Cash = 3030, Level = 9 }) | SetValue("Cash", 3030)
	function stats:SetValue(values, value)
		if type(values) ~= "table" then
			return self:Set(values, value)
		end
		for name, item in pairs(values) do
			self:Set(name, item)
		end
		return self
	end

	for _, info in ipairs(opts.Stats or opts.Items or {}) do
		stats:AddStat(info)
	end
	RegisterIdx(stats, "Options")
	return self:_register(stats, holder)
end

-------------------------------------------------------------------- Range slider (two handles)
function Section:AddRangeSlider(a, b)
	local idx, opts = ParseArgs(a, b)
	local window = self.Window
	local range: any = NewElement("RangeSlider", idx, opts)
	range.Min = opts.Min or 0
	range.Max = opts.Max or 100
	range.Suffix = opts.Suffix or ""
	range.Prefix = opts.Prefix or ""
	range.Compact = opts.Compact == true
	range.MinGap = math.max(tonumber(opts.MinGap) or 0, 0)
	range.FormatDisplayValue = opts.FormatDisplayValue

	local decimals = opts.Rounding
	local increment = opts.Increment
	if increment == nil then
		increment = 10 ^ -(decimals or 0)
	end
	if decimals == nil then
		decimals = 0
		local text = tostring(increment)
		local dot = string.find(text, ".", 1, true)
		if dot then
			decimals = #text - dot
		end
	end
	range.Increment = increment
	range.Rounding = decimals

	local function round(value)
		value = math.clamp(value, range.Min, range.Max)
		value = math.floor((value - range.Min) / increment + 0.5) * increment + range.Min
		value = math.clamp(value, range.Min, range.Max)
		return tonumber(string.format("%." .. decimals .. "f", value)) or value
	end

	-- accepts { 10, 40 } or { Min = 10, Max = 40 }
	local function normalise(value)
		local low, high = range.Min, range.Max
		if type(value) == "table" then
			low = tonumber(value.Min or value[1]) or low
			high = tonumber(value.Max or value[2]) or high
		end
		low, high = round(low), round(high)
		if low > high then
			low, high = high, low
		end
		if high - low < range.MinGap then
			high = round(math.min(range.Max, low + range.MinGap))
			low = round(math.max(range.Min, high - range.MinGap))
		end
		return { Min = low, Max = high }
	end

	local function number(value)
		return range.Prefix .. string.format("%." .. decimals .. "f", value) .. range.Suffix
	end

	local function display()
		if range.FormatDisplayValue then
			local ok, result = pcall(range.FormatDisplayValue, range, range.Value.Min, range.Value.Max)
			if ok and result ~= nil then
				return tostring(result)
			end
		end
		return number(range.Value.Min) .. "  –  " .. number(range.Value.Max)
	end

	range.Value = normalise(opts.Default)

	local descShift = (opts.Description and not range.Compact) and 16 or 0
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, (range.Compact and 35 or 46) + descShift),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local title = Label({
		Size = UDim2.new(1, -130, 0, 22),
		Text = range.Compact and "" or range.Text,
		TextSize = 14,
		Theme = {},
		Parent = holder,
	})
	local valueBox = ValueBox(window, holder, range)
	if descShift > 0 then
		range._descLabel = DescriptionLabel(holder, opts.Description, 0, 20, { Size = UDim2.new(1, -130, 0, 15) })
	end
	local trackY = (range.Compact and 22 or 33) + descShift
	local track = Create("Frame", {
		Position = UDim2.fromOffset(0, trackY),
		Size = UDim2.new(1, 0, 0, 4),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Parent = track,
	}, { Round() })
	AccentFill(fill, 0)
	AddTicks(track, opts.Ticks, (range.Max - range.Min) / increment)

	local function makeKnob()
		local knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(12, 12),
			ZIndex = 4,
			Theme = { BackgroundColor3 = "Accent" },
			Parent = track,
		}, { Round() })
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -4, 1, -4),
			Theme = { BackgroundColor3 = "Section" },
			Parent = knob,
		}, { Round() })
		local glow = Create("UIStroke", { Thickness = 4, Transparency = 1, Parent = knob })
		Bind(glow, "Color", "Accent")
		local bubbleLabel, setBubble = MakeBubble(knob)
		return knob, glow, bubbleLabel, setBubble
	end
	local lowKnob, lowGlow, lowBubble, setLowBubble = makeKnob()
	local highKnob, highGlow, highBubble, setHighBubble = makeKnob()
	local showBubble = opts.ValueBubble ~= false
	local hit = Create("TextButton", {
		Position = UDim2.fromOffset(0, trackY - 9),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = holder,
	})

	local dragging, hovering = nil, false
	local navHandle = "Min"
	local function renderKnobs()
		local focused = window._navObject == range
		for handle, parts in pairs({ Min = { lowKnob, lowGlow }, Max = { highKnob, highGlow } }) do
			local active = not range.Disabled and (dragging == handle or (dragging == nil and hovering) or (focused and navHandle == handle))
			Tween(parts[1], { Size = active and UDim2.fromOffset(14, 14) or UDim2.fromOffset(12, 12) }, 0.2)
			Tween(parts[2], { Transparency = active and 0.65 or 1 }, 0.2)
		end
		Tween(fill, { BackgroundTransparency = range.Disabled and 0.7 or ((dragging or hovering or focused) and 0 or 0.35) }, 0.2)
		setLowBubble(showBubble and dragging == "Min" and not range.Disabled)
		setHighBubble(showBubble and dragging == "Max" and not range.Disabled)
	end

	local function percentOf(value)
		if range.Max <= range.Min then
			return 0
		end
		return (value - range.Min) / (range.Max - range.Min)
	end

	function range._render(instant)
		local low, high = percentOf(range.Value.Min), percentOf(range.Value.Max)
		local time = instant and 0 or 0.12
		Animate(fill, { Position = UDim2.fromScale(low, 0), Size = UDim2.fromScale(high - low, 1) }, time)
		Animate(lowKnob, { Position = UDim2.fromScale(low, 0.5) }, time)
		Animate(highKnob, { Position = UDim2.fromScale(high, 0.5) }, time)
		lowBubble.Text = number(range.Value.Min)
		highBubble.Text = number(range.Value.Max)
		if not valueBox:IsFocused() then
			valueBox.Text = display()
		end
		local theme = Lib.Theme
		local textColor = range.Disabled and theme.TextMuted or (range.Risky and theme.Error or theme.Text)
		Animate(title, { TextColor3 = textColor }, instant and 0 or 0.2)
		Animate(fill, { BackgroundTransparency = range.Disabled and 0.7 or ((hovering or dragging) and 0 or 0.35) }, instant and 0 or 0.2)
	end

	function range._setText(text)
		if not range.Compact then
			title.Text = text
		end
	end

	function range:SetValue(value, silent)
		local nextValue = normalise(value)
		local changed = nextValue.Min ~= self.Value.Min or nextValue.Max ~= self.Value.Max
		self.Value = nextValue
		SyncFlag(self)
		self._render(false)
		if changed and not silent then
			self:_emit(self.Value)
		end
		return self
	end

	function range:SetMin(value)
		self.Min = value
		return self:SetValue(self.Value)
	end

	function range:SetMax(value)
		self.Max = value
		return self:SetValue(self.Value)
	end

	-- "10 to 50", "10-50" and "10, 50" all work
	Connect(window, valueBox.Focused, function()
		if range.Disabled then
			valueBox:ReleaseFocus()
			return
		end
		local pattern = "%." .. decimals .. "f"
		valueBox.Text = string.format(pattern .. " to " .. pattern, range.Value.Min, range.Value.Max)
	end)
	Connect(window, valueBox.FocusLost, function()
		local first, rest = string.match(valueBox.Text, "(%-?[%d%.]+)(.*)")
		if first then
			local joined, words = string.gsub(rest, "^.-to", "")
			if words == 0 then
				joined = string.gsub(rest, "^%s*%-", "")
			end
			local low, high = tonumber(first), tonumber(string.match(joined, "%-?[%d%.]+") or "")
			if low and high then
				range:SetValue({ Min = math.min(low, high), Max = math.max(low, high) })
				History.Cut()
			end
		end
		valueBox.Text = display()
	end)

	local function valueAt(position)
		local relative = (position.X - ScreenPosition(track).X) / math.max(track.AbsoluteSize.X, 1)
		return range.Min + (range.Max - range.Min) * math.clamp(relative, 0, 1)
	end

	local function moveHandle(handle, value)
		local nextValue = { Min = range.Value.Min, Max = range.Value.Max }
		if handle == "Min" then
			nextValue.Min = math.min(value, range.Value.Max - range.MinGap)
		else
			nextValue.Max = math.max(value, range.Value.Min + range.MinGap)
		end
		range:SetValue(nextValue)
	end

	OnDrag(window, hit, function(position)
		if range.Disabled then
			return
		end
		local value = valueAt(position)
		local toLow = math.abs(value - range.Value.Min)
		local toHigh = math.abs(value - range.Value.Max)
		if toLow < toHigh or (toLow == toHigh and value < range.Value.Min) then
			dragging = "Min"
		else
			dragging = "Max"
		end
		renderKnobs()
		moveHandle(dragging, value)
	end, function(position)
		if dragging then
			moveHandle(dragging, valueAt(position))
		end
	end, function()
		dragging = nil
		renderKnobs()
	end)
	Connect(window, hit.MouseEnter, function()
		hovering = true
		renderKnobs()
	end)
	Connect(window, hit.MouseLeave, function()
		hovering = false
		renderKnobs()
	end)

	range._nav = {
		target = holder,
		activate = function()
			navHandle = navHandle == "Min" and "Max" or "Min"
			renderKnobs()
		end,
		adjust = function(direction, big)
			local step = increment
			local span = range.Max - range.Min
			if span / increment > 100 then
				step = math.max(increment, math.floor(span / 100 / increment + 0.5) * increment)
			end
			if big then
				step = step * 10
			end
			moveHandle(navHandle, range.Value[navHandle] + step * direction)
			renderKnobs()
		end,
	}

	AddHook(window, function()
		range._render(false)
	end)
	range._render(true)
	RegisterIdx(range, "Options")
	range._titleLabel = title
	return self:_register(range, holder, hit)
end

-------------------------------------------------------------------- Segmented picker
function Section:AddSegmented(a, b)
	local idx, opts = ParseArgs(a, b)
	local window = self.Window
	local seg: any = NewElement("Segmented", idx, opts)
	seg.Values = opts.Values or opts.Options or {}
	local default = opts.Default
	if type(default) == "number" and seg.Values[default] ~= nil and not table.find(seg.Values, default) then
		default = seg.Values[default]
	end
	if default == nil or not table.find(seg.Values, default) then
		default = seg.Values[1]
	end
	seg.Value = default
	local titleText = opts.Text or opts.Name or opts.Title
	seg.Text = titleText or ""
	-- Inline = true puts the buttons on the right of the label (default in the List layout)
	local inline = opts.Inline
	if inline == nil then
		inline = window.Layout == "List"
	end
	inline = inline == true and titleText ~= nil
	seg.Inline = inline
	local description = titleText and opts.Description or nil
	local descShift = description and 18 or 0

	local holderHeight
	if inline then
		holderHeight = description and 44 or 42
	else
		holderHeight = (titleText and 63 or 42) + descShift
	end
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, holderHeight),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local title = Label({
		Position = UDim2.fromOffset(0, inline and (description and 4 or 0) or 1),
		Size = inline and UDim2.new(1, -120, description and 0 or 1, description and 18 or 0) or UDim2.new(1, 0, 0, 22),
		Text = seg.Text,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = titleText ~= nil,
		Theme = {},
		Parent = holder,
	})
	if description then
		seg._descLabel = DescriptionLabel(holder, description, 0, 22)
	end
	local bar
	if inline then
		bar = Create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = AUTO_X,
			Theme = { BackgroundColor3 = "Element" },
			Parent = holder,
		}, { Corner(8), Padding(3, 3, 3, 3) })
	else
		bar = Create("Frame", {
			Position = UDim2.fromOffset(0, (titleText and 26 or 5) + descShift),
			Size = UDim2.new(1, 0, 0, 32),
			Theme = { BackgroundColor3 = "Element" },
			Parent = holder,
		}, { Corner(8), Padding(3, 3, 3, 3) })
	end
	Stroke().Parent = bar
	local highlight = Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		Parent = bar,
	}, { Corner(6) })
	AccentFill(highlight, 0)
	local strip = Create("Frame", {
		Size = inline and UDim2.fromScale(0, 1) or UDim2.fromScale(1, 1),
		AutomaticSize = inline and AUTO_X or Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		Parent = bar,
	}, { List(0, Enum.FillDirection.Horizontal) })
	if inline then
		-- the label (and description) end where the buttons start
		Connect(window, bar:GetPropertyChangedSignal("AbsoluteSize"), function()
			local width = -(window:_unscale(bar.AbsoluteSize.X) + 12)
			title.Size = UDim2.new(1, width, description and 0 or 1, description and 18 or 0)
			if seg._descLabel then
				seg._descLabel.Size = UDim2.new(1, width, 0, 15)
			end
		end)
	end
	local buttons = {}
	local hovered = nil

	local function build()
		for _, button in ipairs(buttons) do
			button:Destroy()
		end
		buttons = {}
		local count = math.max(#seg.Values, 1)
		for index, value in ipairs(seg.Values) do
			local button = Create("TextButton", {
				Size = inline and UDim2.fromScale(0, 1) or UDim2.new(1 / count, 0, 1, 0),
				AutomaticSize = inline and AUTO_X or Enum.AutomaticSize.None,
				BackgroundTransparency = 1,
				Text = tostring(value),
				TextSize = 13,
				FontFace = GetFont(W_SEMI),
				TextTruncate = inline and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
				ZIndex = 2,
				LayoutOrder = index,
				Theme = {},
				Parent = strip,
			}, inline and { Padding(0, 14, 0, 14) } or nil)
			Connect(window, button.Activated, function()
				if not seg.Disabled then
					seg:SetValue(value)
				end
			end)
			Connect(window, button.MouseEnter, function()
				hovered = index
				seg._render(false)
			end)
			Connect(window, button.MouseLeave, function()
				if hovered == index then
					hovered = nil
				end
				seg._render(false)
			end)
			AttachContextMenu(window, seg, button)
			buttons[index] = button
		end
	end

	function seg._render(instant)
		local theme = Lib.Theme
		local time = instant and 0 or 0.25
		local count = math.max(#seg.Values, 1)
		local selected = table.find(seg.Values, seg.Value) or 1
		if inline then
			-- buttons fit their text, so the highlight follows the selected button
			local button = buttons[selected]
			local factor = window:_unscale(1)
			local x = button and (button.AbsolutePosition.X - strip.AbsolutePosition.X) * factor or 0
			local width = button and button.AbsoluteSize.X * factor or 0
			Animate(highlight, {
				Size = UDim2.new(0, width, 1, 0),
				Position = UDim2.fromOffset(x, 0),
				BackgroundTransparency = seg.Disabled and 0.6 or 0,
			}, time, Enum.EasingStyle.Quint)
		else
			Animate(highlight, {
				Size = UDim2.new(1 / count, 0, 1, 0),
				Position = UDim2.new((selected - 1) / count, 0, 0, 0),
				BackgroundTransparency = seg.Disabled and 0.6 or 0,
			}, time, Enum.EasingStyle.Quint)
		end
		for index, button in ipairs(buttons) do
			local color
			if index == selected then
				color = theme.Knob
			elseif seg.Disabled then
				color = theme.TextMuted
			elseif hovered == index then
				color = theme.Text
			else
				color = theme.TextDim
			end
			Animate(button, { TextColor3 = color }, instant and 0 or 0.18)
		end
		Animate(title, { TextColor3 = seg.Disabled and theme.TextMuted or (seg.Risky and theme.Error or theme.Text) }, instant and 0 or 0.2)
	end

	function seg._setText(text)
		title.Text = text
	end

	-- SetValue("Legit") | SetValue(2)  (index)
	function seg:SetValue(value, silent)
		if type(value) == "number" and not table.find(self.Values, value) then
			value = self.Values[value]
		end
		if value == nil or not table.find(self.Values, value) then
			return self
		end
		local changed = value ~= self.Value
		self.Value = value
		SyncFlag(self)
		self._render(false)
		if changed and not silent then
			self:_emit(value)
		end
		return self
	end

	function seg:SetValues(values)
		self.Values = values or {}
		if not table.find(self.Values, self.Value) then
			self.Value = self.Values[1]
			SyncFlag(self)
		end
		build()
		self._render(true)
		return self
	end

	local function step(direction)
		local count = #seg.Values
		if count == 0 then
			return
		end
		local index = table.find(seg.Values, seg.Value) or 1
		seg:SetValue(seg.Values[((index - 1 + direction) % count) + 1])
	end
	seg._nav = {
		target = bar,
		adjust = function(direction)
			step(direction)
		end,
		activate = function()
			step(1)
		end,
	}
	seg._contextTargets = { holder }
	if inline then
		-- place the highlight once the buttons have their real sizes
		Connect(window, strip:GetPropertyChangedSignal("AbsoluteSize"), function()
			seg._render(true)
		end)
	end

	build()
	AddHook(window, function()
		seg._render(false)
	end)
	seg._render(true)
	RegisterIdx(seg, "Options")
	seg._titleLabel = title
	return self:_register(seg, holder, bar)
end

-------------------------------------------------------------------- Image
-- AddImage({ Image = id | "rbxassetid://..." | lucide name, Height, ScaleType, Caption, Title })
function Section:AddImage(a, b)
	local idx, opts = ParseArgs(a, b)
	if opts.Image == nil and type(a) ~= "table" and b == nil then
		opts = { Image = a }
		idx = nil
	end
	local window = self.Window
	local imageObject: any = NewElement("Image", idx, opts)
	imageObject.Height = tonumber(opts.Height) or 140
	imageObject.Text = tostring(opts.Title or opts.Caption or "")

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(6), Padding(4, 0, 6, 0) })
	if opts.Title then
		Label({
			Size = UDim2.new(1, 0, 0, 20),
			Text = tostring(opts.Title),
			TextSize = 14,
			LayoutOrder = 1,
			Parent = holder,
		})
	end
	local box = Create("Frame", {
		Size = UDim2.new(1, 0, 0, imageObject.Height),
		LayoutOrder = 2,
		Theme = { BackgroundColor3 = "Element" },
		BackgroundTransparency = opts.Background == false and 1 or 0,
		Parent = holder,
	}, { Corner(8) })
	if opts.Background ~= false then
		Stroke().Parent = box
	end
	local picture = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = tonumber(opts.Transparency) or 0,
		Parent = box,
	}, { Corner(8) })
	local caption
	if opts.Caption then
		caption = Label({
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = AUTO_Y,
			Text = tostring(opts.Caption),
			TextSize = 12,
			TextWrapped = true,
			LayoutOrder = 3,
			Theme = { TextColor3 = "TextDim" },
			Parent = holder,
		})
	end

	local isIcon = false
	function imageObject:SetImage(source)
		self.Value = source
		self.Image = source
		local image, rectOffset, rectSize = ResolveIcon(source)
		isIcon = rectOffset ~= nil
		picture.Image = image or ""
		picture.ImageRectOffset = rectOffset or Vector2.zero
		picture.ImageRectSize = rectSize or Vector2.zero
		if isIcon then
			local side = math.min(self.Height - 24, 72)
			picture.Size = UDim2.fromOffset(side, side)
			picture.ScaleType = Enum.ScaleType.Fit
		else
			picture.Size = UDim2.fromScale(1, 1)
			local scaleType = opts.ScaleType
			if typeof(scaleType) == "EnumItem" then
				picture.ScaleType = scaleType
			else
				local ok, item = pcall(function()
					return (Enum.ScaleType :: any)[tostring(scaleType or "Fit")]
				end)
				picture.ScaleType = ok and item or Enum.ScaleType.Fit
			end
		end
		self._render(true)
		return self
	end

	function imageObject._render(instant)
		local color = opts.Color
		if isIcon and color == nil then
			color = Lib.Theme.Accent
		end
		Animate(picture, { ImageColor3 = color or Color3.new(1, 1, 1) }, instant and 0 or 0.3)
	end

	function imageObject:SetHeight(height)
		self.Height = tonumber(height) or self.Height
		box.Size = UDim2.new(1, 0, 0, self.Height)
		return self:SetImage(self.Image)
	end

	function imageObject:SetColor(color)
		opts.Color = color
		self._render(false)
		return self
	end

	function imageObject:SetTransparency(value)
		picture.ImageTransparency = tonumber(value) or 0
		return self
	end

	function imageObject:SetCaption(text)
		if caption then
			caption.Text = tostring(text)
		end
		return self
	end

	AddHook(window, function()
		imageObject._render(false)
	end)
	imageObject:SetImage(opts.Image or opts.Icon)
	RegisterIdx(imageObject, "Options")
	return self:_register(imageObject, holder)
end

-------------------------------------------------------------------- Viewport (3D preview)
function Section:AddViewport(a, b)
	local _, opts = ParseArgs(a, b)
	local window = self.Window
	local viewportObject: any = NewElement("Viewport", nil, opts)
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
		local center = boxCFrame.Position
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
		if spin and not dragging and model and window.Visible then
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

	return self:_register(viewportObject, holder)
end

-- after a Master toggle, Add... on the groupbox adds to that toggle's group
for name, method in pairs(table.clone(Section)) do
	if type(method) == "function" and string.sub(name, 1, 3) == "Add" then
		Section[name] = function(self, ...)
			return method(self._master or self, ...)
		end
	end
end

-- the elements added after this no longer belong to the Master toggle
function Section:EndMaster()
	self._master = nil
	return self
end

--==============================================================================
-- Library-level API
--==============================================================================

function RebornUI:SetTheme(changes)
	-- a new accent without its own second colour gets a matching one worked out
	if changes.Accent ~= nil and changes.Accent2 == nil then
		Lib.Theme.Accent2 = nil
	end
	for key, value in pairs(changes) do
		Lib.Theme[key] = value
	end
	for index = #ThemeBindings, 1, -1 do
		local binding = ThemeBindings[index]
		local object = binding[1]
		if object.Parent == nil then
			table.remove(ThemeBindings, index)
		else
			pcall(Tween, object, { [binding[2]] = Lib.Theme[binding[3]] }, 0.3)
		end
	end
	for _, hook in ipairs(ThemeHooks) do
		pcall(hook[1])
	end
	RefreshGradients()
	RefreshKeybindList()
end

-- turn the two-tone accent gradients on or off (off = flat accent colour)
function RebornUI:SetGradients(enabled)
	Lib.Gradients = enabled and true or false
	RefreshGradients()
end

-- turn the accent glows on or off
function RebornUI:SetGlow(enabled)
	Lib.Glow = enabled and true or false
	for _, hook in ipairs(ThemeHooks) do
		pcall(hook[1])
	end
end

-- turn the window border shimmer on or off
function RebornUI:SetAnimatedBorder(enabled)
	Lib.AnimatedBorder = enabled and true or false
	for _, window in ipairs(Lib.Windows) do
		if window._renderBorder then
			window._renderBorder(0.3)
		end
	end
end

-- "Comfortable" (default) or "Compact"
function RebornUI:SetDensity(name)
	local compact = string.lower(tostring(name)) == "compact"
	Lib.Density = compact and "Compact" or "Comfortable"
	for index = #Lib._dense, 1, -1 do
		local entry = Lib._dense[index]
		if entry[1].Parent == nil then
			table.remove(Lib._dense, index)
		else
			entry[1][entry[2]] = compact and entry[4] or entry[3]
		end
	end
	for _, fn in ipairs(Lib._themeListeners) do
		SafeCall(fn, "effects")
	end
end

-- one switch for weak PCs and phones: no snow, glow, shimmer or animations.
-- The separate effect settings are kept and come back when it is turned off.
function RebornUI:SetLowEffects(enabled)
	Lib.LowEffects = enabled and true or false
	for index = #Lib._shines, 1, -1 do
		local shine, tween = Lib._shines[index][1], Lib._shines[index][2]
		if shine.Parent == nil then
			table.remove(Lib._shines, index)
		else
			shine.Visible = not Lib.LowEffects
			if Lib.LowEffects then
				tween:Pause()
			else
				tween:Play()
			end
		end
	end
	for _, window in ipairs(Lib.Windows) do
		SyncEffects(window)
		window._renderBorder(0.3)
	end
	for _, hook in ipairs(ThemeHooks) do
		pcall(hook[1])
	end
	for _, fn in ipairs(Lib._themeListeners) do
		SafeCall(fn, "effects")
	end
end

local function StepNotice(items, title)
	local window = Lib.Windows[#Lib.Windows]
	if not items or not window then
		return false
	end
	if History.Notice then
		History.Notice.Close()
	end
	local text = Escape(string.gsub(tostring(items[1].Object.Text), "<[^>]+>", ""))
	if #items > 1 then
		text = text .. " and " .. (#items - 1) .. " more"
	end
	History.Notice = window:Notify({ Title = title, Content = text, Icon = "undo", Duration = 1.6, History = false })
	return true
end

-- takes back the last change made in the menu (Ctrl+Z). Returns false when there is none
function RebornUI:Undo()
	return StepNotice(History.Step(History.Undo, History.Redo), "Undone")
end

-- brings back what Undo took away (Ctrl+Y or Ctrl+Shift+Z)
function RebornUI:Redo()
	return StepNotice(History.Step(History.Redo, History.Undo), "Redone")
end

function RebornUI:ClearUndo()
	History.Undo, History.Redo = {}, {}
end

-- SetEffects({ Snow = true, SnowCap = true, Lights = true, ClickBurst = true }); keys left out stay as they are
function RebornUI:SetEffects(changes)
	for key, value in pairs(changes) do
		if Lib.Effects[key] ~= nil then
			Lib.Effects[key] = value and true or false
		else
			warn("[RebornUI] Unknown effect: " .. tostring(key))
		end
	end
	for _, window in ipairs(Lib.Windows) do
		SyncEffects(window)
	end
	for _, fn in ipairs(Lib._themeListeners) do
		SafeCall(fn, "effects")
	end
end

-- falling snow on / off; amount: 1 = normal, 2 = twice as much
function RebornUI:SetSnow(enabled, amount)
	if amount ~= nil then
		Lib.SnowAmount = math.clamp(tonumber(amount) or 1, 0, 3)
	end
	self:SetEffects({ Snow = enabled })
end

function RebornUI:SetAccent(color)
	self:SetTheme({ Accent = color })
end

-- Notify({ Title, Content/Description, Duration/Time, Type }) | Notify("text", seconds)
function RebornUI:Notify(opts, duration)
	local window = Lib.Windows[#Lib.Windows]
	if window then
		return window:Notify(opts, duration)
	end
	return nil
end

function RebornUI:SetNotifySide(side)
	Lib.NotifySide = side
	for _, window in ipairs(Lib.Windows) do
		window:_setNotifySide(side)
	end
end

-- Obsidian-style DPI scale in percent (100 = normal)
-- turn keyboard / gamepad control of the menu on or off
function RebornUI:SetNavigation(enabled)
	Lib.Navigation = enabled and true or false
	for _, window in ipairs(Lib.Windows) do
		window:_bindNav(Lib.Navigation and window.Visible)
		if not Lib.Navigation then
			window:_navFocus(nil)
		end
	end
end

function RebornUI:SetDPIScale(percent)
	for _, window in ipairs(Lib.Windows) do
		window:SetScale(window._fitScale * (tonumber(percent) or 100) / 100)
	end
end

function RebornUI:GetIcon(name)
	local image, rectOffset, rectSize = ResolveIcon(name)
	return image, rectOffset, rectSize
end

function RebornUI:GetFlag(flag)
	return Lib.Flags[flag]
end

function RebornUI:SetFlag(flag, value)
	local object = Lib._all[flag]
	if object and object.SetValue then
		object:SetValue(value)
	end
end

function RebornUI:OnUnload(fn)
	table.insert(Lib._unloadCallbacks, fn)
end

function RebornUI:Unload()
	if Lib.Unloaded then
		return
	end
	Lib.Unloaded = true
	for index = #Lib.Windows, 1, -1 do
		Lib.Windows[index]:Destroy()
	end
	for _, fn in ipairs(Lib._unloadCallbacks) do
		SafeCall(fn)
	end
	for _, connection in ipairs(Lib._connections) do
		connection:Disconnect()
	end
	Lib._connections = {}
	inputHooked = false
	table.clear(Keybinds)
	if Lib.Watermark then
		Lib.Watermark:Destroy()
	end
	if overlayGui then
		overlayGui:Destroy()
		overlayGui = nil
	end
end
RebornUI.Destroy = RebornUI.Unload

-- small draggable text label (e.g. a watermark)
function RebornUI:AddDraggableLabel(text)
	local window = Lib.Windows[#Lib.Windows]
	local gui = window and window._gui
	if not gui then
		gui = Create("ScreenGui", {
			Name = "RebornUILabel",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 49,
			Parent = LocalPlayer:WaitForChild("PlayerGui"),
		})
	end
	local frame = Create("TextButton", {
		Position = UDim2.fromOffset(18, 18),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = AUTO_X,
		Text = tostring(text),
		TextSize = 13,
		ZIndex = 110,
		Theme = { BackgroundColor3 = "Section", TextColor3 = "Text" },
		Parent = gui,
	}, { Corner(8), Padding(0, 12, 0, 12) })
	Stroke().Parent = frame
	local origin, startPos
	OnDrag(Lib, frame, function(position)
		origin = position
		startPos = frame.Position
	end, function(position)
		local delta = position - origin
		frame.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
	end)
	local object = {}
	function object:SetText(value)
		frame.Text = tostring(value)
	end
	function object:SetVisible(visible)
		frame.Visible = visible and true or false
	end
	return object
end

-------------------------------------------------------------------- Themes
function RebornUI:RegisterTheme(name, theme)
	name = tostring(name)
	Lib.Themes[name] = theme
	if not table.find(Lib.ThemeOrder, name) then
		table.insert(Lib.ThemeOrder, name)
	end
	for _, fn in ipairs(Lib._themeListeners) do
		SafeCall(fn, "registered")
	end
end

function RebornUI:GetThemes()
	return table.clone(Lib.ThemeOrder)
end

function RebornUI:ApplyTheme(name)
	local preset = Lib.Themes[name]
	if type(preset) ~= "table" then
		warn("[RebornUI] Unknown theme: " .. tostring(name))
		return false
	end
	local changes = table.clone(Lib.Themes.Default)
	for key, value in pairs(preset) do
		if not THEME_EXTRAS[key] then
			changes[key] = value
		end
	end
	if preset.Accent2 == nil then
		changes.Accent2 = false
	end
	Lib.ThemeName = name
	-- a theme can also bring border colours and seasonal effects
	Lib.BorderColors = preset.BorderColors
	local effects = type(preset.Effects) == "table" and preset.Effects or {}
	for key in pairs(Lib.Effects) do
		Lib.Effects[key] = effects[key] == true
	end
	self:SetTheme(changes)
	for _, window in ipairs(Lib.Windows) do
		window._renderBorderColors()
		SyncEffects(window)
	end
	for _, fn in ipairs(Lib._themeListeners) do
		SafeCall(fn, "applied")
	end
	return true
end

-- a tab or sub-tab gets a new groupbox; a groupbox is used as it is
local function GroupboxFor(target, name, icon, side)
	if type(target) ~= "table" then
		error("[RebornUI] expected a tab, sub-tab or groupbox", 3)
	end
	if target.Body and target.AddToggle then
		return target
	end
	if side == "Left" then
		return target:AddLeftGroupbox(name, icon)
	end
	return target:AddRightGroupbox(name, icon)
end

-- RebornUI:AddThemeSettings(tabOrGroupbox, { Name, Side, FlagPrefix })
function RebornUI:AddThemeSettings(target, opts)
	opts = opts or {}
	local box = GroupboxFor(target, opts.Name or "Theme", opts.Icon or "palette", opts.Side or "Right")
	local prefix = opts.FlagPrefix or "Reborn_Theme_"
	local applying = false
	local pickers = {}

	local preset = box:AddDropdown(prefix .. "Preset", {
		Text = "Theme",
		Values = table.clone(Lib.ThemeOrder),
		Default = Lib.ThemeName,
		Callback = function(name)
			if not applying and name then
				Lib:ApplyTheme(name)
			end
		end,
	})
	preset._loadFirst = true

	local keys = opts.Keys or {
		{ "Accent", "Accent colour" },
		{ "Background", "Background" },
		{ "Section", "Groupboxes" },
		{ "Element", "Elements" },
		{ "Text", "Text" },
	}
	for _, entry in ipairs(keys) do
		local key = entry[1]
		pickers[key] = box:AddColorPicker(prefix .. key, {
			Text = entry[2] or key,
			Default = Lib.Theme[key],
			Callback = function(color)
				if not applying then
					Lib:SetTheme({ [key] = color })
				end
			end,
		})
	end

	local window = Lib.Windows[1]
	local radius = window and window._corners[1].CornerRadius.Offset or Lib.CornerRadius
	box:AddSlider(prefix .. "Corners", {
		Text = "Corner radius",
		Min = 0,
		Max = 18,
		Default = radius,
		Suffix = "px",
		Callback = function(value)
			for _, other in ipairs(Lib.Windows) do
				other:SetCornerRadius(value)
			end
		end,
	})
	local snow = box:AddToggle(prefix .. "Snow", {
		Text = "Falling snow",
		Default = Lib.Effects.Snow,
		Callback = function(value)
			if not applying then
				Lib:SetSnow(value)
			end
		end,
	})
	local festive = box:AddToggle(prefix .. "Festive", {
		Text = "Festive extras",
		Tooltip = "Snow on the window, string lights and a burst when you click",
		Default = Lib.Effects.Lights,
		Callback = function(value)
			if not applying then
				Lib:SetEffects({ SnowCap = value, Lights = value, ClickBurst = value })
			end
		end,
	})
	local low = box:AddToggle(prefix .. "LowEffects", {
		Text = "Low effects mode",
		Tooltip = "Turns off snow, glow and animations for weaker PCs and phones",
		Default = Lib.LowEffects,
		Callback = function(value)
			if not applying then
				Lib:SetLowEffects(value)
			end
		end,
	})
	local density = box:AddSegmented(prefix .. "Density", {
		Text = "Spacing",
		Values = { "Comfortable", "Compact" },
		Default = Lib.Density,
		Callback = function(value)
			if not applying then
				Lib:SetDensity(value)
			end
		end,
	})
	box:AddButton({
		Text = "Reset theme",
		Func = function()
			Lib:ApplyTheme("Default")
		end,
	})

	table.insert(Lib._themeListeners, function(reason)
		if applying then
			return
		end
		applying = true
		snow:SetValue(Lib.Effects.Snow)
		festive:SetValue(Lib.Effects.Lights)
		low:SetValue(Lib.LowEffects)
		density:SetValue(Lib.Density)
		if reason == "effects" then
			applying = false
			return
		end
		if reason == "registered" then
			preset:SetValues(table.clone(Lib.ThemeOrder))
		end
		preset:SetValue(Lib.ThemeName, true)
		for key, picker in pairs(pickers) do
			picker:SetValueRGB(Lib.Theme[key])
		end
		applying = false
	end)
	return box
end

-------------------------------------------------------------------- Config manager
-- Default storage: kept in `shared`, so it lasts until the player leaves (and survives
-- re-running the script). Pass Storage = { List, Read, Write, Delete } to save elsewhere.
local function MemoryStorage()
	local store = shared.RebornUIConfigs
	if type(store) ~= "table" then
		store = {}
		shared.RebornUIConfigs = store
	end
	return {
		List = function()
			local names = {}
			for name in pairs(store) do
				table.insert(names, name)
			end
			return names
		end,
		Read = function(name)
			return store[name]
		end,
		Write = function(name, data)
			store[name] = data
		end,
		Delete = function(name)
			store[name] = nil
		end,
	}
end
Lib.MemoryStorage = MemoryStorage

-- RebornUI:AddConfigManager(tabOrGroupbox, { Name, Side, Storage, AutoLoad })
function RebornUI:AddConfigManager(target, opts)
	opts = opts or {}
	local storage = opts.Storage or MemoryStorage()
	local box = GroupboxFor(target, opts.Name or "Configs", opts.Icon or "save", opts.Side or "Left")
	local AUTOLOAD = ".autoload"
	local manager: any = { Groupbox = box, Storage = storage }

	local function call(method, ...)
		local fn = storage[method]
		if type(fn) ~= "function" then
			return nil
		end
		local ok, result = pcall(fn, ...)
		if not ok then
			warn("[RebornUI] Config storage " .. method .. " failed: " .. tostring(result))
			return nil
		end
		return result
	end

	local function notify(title, content, kind)
		Lib:Notify({ Title = title, Content = content, Type = kind, Duration = 3 })
	end

	local function trim(text)
		return (string.gsub(tostring(text or ""), "^%s*(.-)%s*$", "%1"))
	end

	function manager:List()
		local names = {}
		for _, name in ipairs(call("List") or {}) do
			name = tostring(name)
			if string.sub(name, 1, 1) ~= "." then
				table.insert(names, name)
			end
		end
		table.sort(names, function(x, y)
			return string.lower(x) < string.lower(y)
		end)
		return names
	end

	local nameInput = box:AddInput({ Text = "Config name", Placeholder = "my config", Finished = true })
	local list = box:AddDropdown({ Text = "Saved configs", Values = manager:List(), AllowNull = true })
	local autoLabel

	function manager:Refresh(select)
		self._names = self:List()
		list:SetValues(self._names)
		for _, window in ipairs(Lib.Windows) do
			window:_touch() -- the Home page lists the configs
		end
		if select then
			list:SetValue(select, true)
		end
		if autoLabel then
			local name = call("Read", AUTOLOAD)
			autoLabel:SetText("Autoload: " .. ((type(name) == "string" and name ~= "") and name or "none"))
		end
		return self
	end

	function manager:Save(name, overwrite)
		name = trim(name)
		if name == "" then
			notify("Configs", "Type a name for the config first.", "Warning")
			return false
		end
		if string.sub(name, 1, 1) == "." then
			notify("Configs", "Config names can't start with a dot.", "Warning")
			return false
		end
		if not overwrite and table.find(self:List(), name) then
			notify("Configs", '"' .. Escape(name) .. '" already exists. Select it and press Overwrite.', "Warning")
			return false
		end
		call("Write", name, Lib:ExportConfig())
		self:Refresh(name)
		notify("Config saved", Escape(name), "Success")
		return true
	end

	function manager:Load(name)
		name = trim(name)
		local data = name ~= "" and call("Read", name) or nil
		if type(data) ~= "string" then
			notify("Configs", "Select a saved config first.", "Warning")
			return false
		end
		local ok, err = Lib:LoadConfig(data)
		if ok then
			notify("Config loaded", Escape(name), "Success")
		else
			notify("Couldn't load config", tostring(err), "Error")
		end
		return ok
	end

	function manager:Delete(name)
		name = trim(name)
		if name == "" then
			return false
		end
		call("Delete", name)
		if call("Read", AUTOLOAD) == name then
			call("Delete", AUTOLOAD)
		end
		self:Refresh()
		notify("Config deleted", Escape(name), "Info")
		return true
	end

	function manager:SetAutoload(name)
		if name and name ~= "" then
			call("Write", AUTOLOAD, name)
		else
			call("Delete", AUTOLOAD)
		end
		self:Refresh(list.Value)
		return self
	end

	function manager:LoadAutoload()
		local name = call("Read", AUTOLOAD)
		if type(name) == "string" and name ~= "" and type(call("Read", name)) == "string" then
			return self:Load(name)
		end
		return false
	end

	box:AddButton({
		Text = "Create",
		Style = "Primary",
		Func = function()
			manager:Save(nameInput.Value, false)
		end,
	}):AddButton({
		Text = "Overwrite",
		Func = function()
			local name = list.Value
			if not name then
				notify("Configs", "Select a config to overwrite.", "Warning")
				return
			end
			Lib:Confirm({
				Title = "Overwrite config?",
				Content = 'Replace "' .. Escape(name) .. '" with your current settings?',
				ConfirmText = "Overwrite",
				Callback = function(confirmed)
					if confirmed then
						manager:Save(name, true)
					end
				end,
			})
		end,
	})
	box:AddButton({
		Text = "Load",
		Func = function()
			manager:Load(list.Value or "")
		end,
	}):AddButton({
		Text = "Delete",
		Risky = true,
		Func = function()
			local name = list.Value
			if not name then
				notify("Configs", "Select a config to delete.", "Warning")
				return
			end
			Lib:Confirm({
				Title = "Delete config?",
				Content = 'This removes "' .. Escape(name) .. '". It can\'t be undone.',
				ConfirmText = "Delete",
				Risky = true,
				Callback = function(confirmed)
					if confirmed then
						manager:Delete(name)
					end
				end,
			})
		end,
	})
	box:AddButton({
		Text = "Load on start",
		Tooltip = "Loads the selected config automatically next time",
		Func = function()
			local name = list.Value
			local current = call("Read", AUTOLOAD)
			if not name or name == current then
				manager:SetAutoload(nil)
				notify("Autoload", "Turned off.", "Info")
			else
				manager:SetAutoload(name)
				notify("Autoload", Escape(name) .. " will load on start.", "Success")
			end
		end,
	}):AddButton({
		Text = "Refresh",
		Func = function()
			manager:Refresh(list.Value)
		end,
	})
	autoLabel = box:AddLabel("Autoload: none")

	box:AddDivider("Share")
	local jsonInput = box:AddInput({ Text = "Config text", Placeholder = "Paste a config here, or press Export", Finished = true })
	box:AddButton({
		Text = "Export",
		Func = function()
			jsonInput:SetValue(Lib:ExportConfig(), true)
			notify("Exported", "Click the box, then Ctrl+A and Ctrl+C to copy it.", "Success")
		end,
	}):AddButton({
		Text = "Import",
		Func = function()
			local ok, err = Lib:LoadConfig(jsonInput.Value)
			if ok then
				notify("Config imported", nil, "Success")
			else
				notify("Couldn't import", tostring(err), "Error")
			end
		end,
	})

	Lib._configManager = manager
	if opts.Storage then
		Lib:_loadFavorites(storage)
	end
	manager.NameInput = nameInput
	manager.Dropdown = list
	manager:Refresh()
	if opts.AutoLoad ~= false then
		-- deferred so elements created right after this call exist when it loads
		task.defer(function()
			manager:LoadAutoload()
		end)
	end
	return manager
end

-------------------------------------------------------------------- Home page
-- Window:AddHomeTab() shows favourites, what is on, keybinds and saved configs.

local Home: any = {
	FILE = ".favorites", -- the config list hides names that start with a dot
	Methods = {
		Toggle = "AddToggle", Slider = "AddSlider", RangeSlider = "AddRangeSlider", Dropdown = "AddDropdown",
		Input = "AddInput", ColorPicker = "AddColorPicker", KeyPicker = "AddKeybind", Segmented = "AddSegmented",
	},
}

-- "Enabled" says little on its own, so main toggles go by the name of their groupbox
function Home.Describe(object, tab, sub, group)
	local name = string.gsub(tostring(object.Text or ""), "<[^>]+>", "")
	local path = tab.Name
	if sub.Button then
		path = path .. "  ›  " .. sub.Name
	end
	if object.Master or string.lower(name) == "enabled" then
		return group.Name, path
	end
	return name, path .. "  ›  " .. group.Name
end

-- calls fn(object, tab, sub, group, on, inner) for every element outside the Home page
function Home.Each(window, fn)
	for _, tab in ipairs(window.Tabs) do
		if not tab._isHome then
			for _, sub in ipairs(tab.SubTabs) do
				for _, group in ipairs(sub.Sections) do
					for _, entry in ipairs(group.Elements) do
						-- a nested toggle only counts while the toggles above it are on
						local on = entry.Object.Type == "Toggle" and entry.Object.Value == true
						local nested = entry.Section
						while on and nested and nested._owner do
							on = nested._owner.Value == true
							nested = nested._parent
						end
						fn(entry.Object, tab, sub, group, on, entry.Section and entry.Section._owner ~= nil)
					end
				end
			end
		end
	end
end

-- a list of rows: { { Name, Path, Chip, Lit, Action, OnClick } }; only rebuilt when it changed
function Home.MakeList(window, section)
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		Parent = section.Body,
	}, { List(2) })
	local signature = nil
	return function(items)
		local parts = { ToHex(Lib.Theme.Accent) .. ToHex(Lib.Theme.Text) }
		for _, item in ipairs(items) do
			table.insert(parts, table.concat({ item.Name, item.Path or "", item.Chip or "", tostring(item.Lit) }, "\1"))
		end
		local new = table.concat(parts, "\2")
		holder.Visible = #items > 0
		if new == signature then
			return
		end
		signature = new
		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for index, item in ipairs(items) do
			local row = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, item.Path and 42 or 32),
				BackgroundTransparency = 1,
				LayoutOrder = index,
				Parent = holder,
			})
			local hover = Create("Frame", {
				Position = UDim2.fromOffset(-8, 0),
				Size = UDim2.new(1, 16, 1, 0),
				BackgroundTransparency = 1,
				Theme = { BackgroundColor3 = "Element" },
				Parent = row,
			}, { Corner(8) })
			row.MouseEnter:Connect(function()
				Tween(hover, { BackgroundTransparency = 0 }, 0.12)
			end)
			row.MouseLeave:Connect(function()
				Tween(hover, { BackgroundTransparency = 1 }, 0.12)
			end)
			row.Activated:Connect(item.OnClick)
			local right = (item.Chip or item.Action) and 90 or 0
			Label({
				Position = UDim2.fromOffset(0, item.Path and 4 or 0),
				Size = UDim2.new(1, -right, 0, item.Path and 18 or 32),
				Text = item.Name,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 2,
				Parent = row,
			})
			if item.Path then
				Label({
					Position = UDim2.fromOffset(0, 22),
					Size = UDim2.new(1, -right, 0, 15),
					Text = item.Path,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 2,
					Theme = { TextColor3 = "TextMuted" },
					Parent = row,
				})
			end
			if item.Chip then
				Create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(0, 22),
					AutomaticSize = AUTO_X,
					Text = item.Chip,
					TextSize = 12,
					ZIndex = 2,
					Theme = { BackgroundColor3 = "Element", TextColor3 = item.Lit and "Accent" or "TextDim" },
					Parent = row,
				}, { Corner(6), Padding(0, 8, 0, 8), Stroke() })
			end
			if item.Action then
				local button = Create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(28, 28),
					BackgroundTransparency = 1,
					ZIndex = 3,
					Parent = row,
				})
				local icon, setColor = MakeIcon(button, "power", 15, 10, 1.6)
				icon.AnchorPoint = Vector2.new(0.5, 0.5)
				icon.Position = UDim2.fromScale(0.5, 0.5)
				setColor(Lib.Theme.Accent, 0)
				button.MouseEnter:Connect(function()
					setColor(Lib.Theme.Text, 0.12)
				end)
				button.MouseLeave:Connect(function()
					setColor(Lib.Theme.Accent, 0.12)
				end)
				button.Activated:Connect(item.Action)
				window:_attachTooltip(button, "Turn off")
			end
		end
	end
end

-- a second copy of an element that always shows, and changes, the same value
function Home.Mirror(section, object, name, path)
	local opts = table.clone(object._opts or {})
	for _, key in ipairs({ "Idx", "Flag", "Callback", "Func", "ChangedCallback", "Master", "Help", "Visible", "Name" }) do
		opts[key] = nil
	end
	opts.Text = name
	opts.Description = path
	opts.Default = object.Value
	opts.Values = object.Values
	opts.Options = nil
	opts.Mode = object.Mode
	opts.Transparency = object.Transparency
	opts.Min, opts.Max = object.Min, object.Max
	opts.Disabled = object.Disabled
	opts.Checkbox = object.Checkbox
	opts.Compact = false
	opts.NoUI = true
	opts._mirrorOf = object
	local mirror = section[Home.Methods[object.Type]](section, opts)
	mirror:OnChanged(function()
		local snapshot = History.Snapshot(mirror)
		if not History.Same(History.Snapshot(object), snapshot) then
			History.Apply(object, snapshot)
		end
	end)
	object._mirrors = object._mirrors or {}
	table.insert(object._mirrors, mirror)
	return mirror
end

function Home.Drop(mirror)
	local list = mirror._mirrorOf._mirrors
	local index = table.find(list, mirror)
	if index then
		table.remove(list, index)
	end
	mirror:Destroy()
end

function Home.Jump(window, object)
	for _, item in ipairs(window:_paletteIndex()) do
		if item.Object == object then
			window:_jumpTo(item)
			return
		end
	end
end

-- several changes in a row lead to one refresh
function Window:_touch()
	if self._touched or self._destroyed then
		return
	end
	self._touched = true
	task.defer(function()
		self._touched = false
		if not self._destroyed then
			self:_renderHome()
		end
	end)
end

function Window:_renderHome()
	local home = self._home
	local counts, active, places = {}, {}, {}
	Home.Each(self, function(object, tab, sub, group, on, inner)
		if on then
			counts[tab] = (counts[tab] or 0) + 1
			if home and tab.OnDot and not inner then -- main toggles only, not their settings
				local name, path = Home.Describe(object, tab, sub, group)
				table.insert(active, {
					Object = object,
					Name = name,
					Path = path,
					OnClick = function()
						Home.Jump(self, object)
					end,
					Action = function()
						if not object.Disabled then
							object:SetValue(false)
						end
					end,
				})
			end
		end
		if home and object.Idx then
			places[object] = { tab, sub, group }
		end
	end)
	for _, tab in ipairs(self.Tabs) do
		tab._renderDot(counts[tab] or 0)
	end
	if not home then
		return
	end

	-- favourites
	local wanted, shown = {}, 0
	for _, idx in ipairs(Lib._favorites) do
		local object = Lib._all[idx]
		if object and Home.Methods[object.Type] then
			wanted[idx] = object
		end
	end
	for idx, mirror in pairs(table.clone(home.Mirrors)) do
		if wanted[idx] ~= mirror._mirrorOf then
			Home.Drop(mirror)
			home.Mirrors[idx] = nil
		end
	end
	for _, idx in ipairs(Lib._favorites) do
		local object = wanted[idx]
		if object then
			shown = shown + 1
			if not home.Mirrors[idx] then
				local place = places[object]
				local name, path = object.Text, nil
				if place then
					name, path = Home.Describe(object, place[1], place[2], place[3])
				end
				home.Mirrors[idx] = Home.Mirror(home.Favorites, object, name, path)
			end
			if self.Layout ~= "List" then -- its divider lines sit at fixed places
				home.Mirrors[idx]._frame.LayoutOrder = shown * 2 + 10
			end
		end
	end
	home.FavoritesEmpty:SetVisible(shown == 0)

	-- on now
	home.Active = active
	local rows = {}
	for index = 1, math.min(#active, 8) do
		rows[index] = active[index]
	end
	home.SetActive(rows)
	home.ActiveMore:SetVisible(#active > #rows)
	home.ActiveMore:SetText("and " .. (#active - #rows) .. " more")
	home.ActiveEmpty:SetVisible(#active == 0)
	home.AllOff:SetVisible(#active > 1)

	-- keybinds
	local binds = {}
	for _, keybind in ipairs(Keybinds) do
		if keybind._key ~= nil and not keybind._mirrorOf and keybind._window == self then
			local target = keybind._owner or keybind
			local place = places[target]
			local text = keybind.Text
			if place and not keybind._opts.Text and not keybind._opts.Name then
				text = Home.Describe(target, place[1], place[2], place[3])
			end
			table.insert(binds, {
				Name = text,
				Chip = KeyLabel(keybind._key),
				Lit = keybind:GetState(),
				OnClick = function()
					Home.Jump(self, target)
				end,
			})
		end
	end
	home.SetBinds(binds)
	home.BindsEmpty:SetVisible(#binds == 0)

	-- configs
	local manager = Lib._configManager
	home.Configs:SetVisible(manager ~= nil)
	if manager then
		local configs = {}
		for index, name in ipairs(manager._names or {}) do
			if index > 6 then
				break
			end
			table.insert(configs, {
				Name = name,
				Chip = "Load",
				OnClick = function()
					manager:Load(name)
				end,
			})
		end
		home.SetConfigs(configs)
		home.ConfigsEmpty:SetVisible(#configs == 0)
	end
end

-- Window:AddHomeTab({ Name, Icon, Section, Favorites = { "Idx", ... }, Storage })
-- Add it first so it is the page the menu opens on.
function Window:AddHomeTab(opts)
	opts = opts or {}
	if self._home then
		return self._home.Tab
	end
	local window = self
	local tab = self:AddTab({
		Name = opts.Name or "Home",
		Icon = opts.Icon or "house",
		Section = opts.Section,
		OnDot = false,
	})
	tab._isHome = true
	local home: any = { Tab = tab, Mirrors = {}, Active = {} }

	home.Favorites = tab:AddLeftGroupbox("Favourites", "star")
	home.FavoritesEmpty = home.Favorites:AddLabel("Right-click any setting (or hold it on a phone) and pick <b>Add to favourites</b>.", true)

	home.Configs = tab:AddLeftGroupbox("Configs", "save")
	home.ConfigsEmpty = home.Configs:AddLabel("No saved configs yet.", true)
	home.SetConfigs = Home.MakeList(window, home.Configs)
	home.Configs:AddButton({
		Text = "Manage configs",
		Func = function()
			local manager = Lib._configManager
			local sub = manager and manager.Groupbox.SubTab
			if sub then
				window:SelectTab(sub.Tab)
				sub:Select()
			end
		end,
	})

	local on = tab:AddRightGroupbox("On now", "zap")
	home.ActiveEmpty = on:AddLabel("Nothing is switched on.", true)
	home.SetActive = Home.MakeList(window, on)
	home.ActiveMore = on:AddLabel("")
	home.AllOff = on:AddButton({
		Text = "Turn everything off",
		Func = function()
			for _, item in ipairs(home.Active) do
				item.Action()
			end
		end,
	})

	local binds = tab:AddRightGroupbox("Keybinds", "keyboard")
	home.BindsEmpty = binds:AddLabel("No keys set. Click the keyboard icon next to a setting to add one.", true)
	home.SetBinds = Home.MakeList(window, binds)

	self._home = home
	AddHook(self, function()
		self:_touch()
	end)
	if type(opts.Favorites) == "table" and #Lib._favorites == 0 then
		Lib._favorites = table.clone(opts.Favorites)
	end
	Lib:_loadFavorites(opts.Storage or Lib.MemoryStorage())
	self:_touch()
	return tab
end

-- favourites are kept next to the configs, not inside them, so loading a config keeps yours
function RebornUI:_loadFavorites(storage)
	self._favoriteStorage = storage
	task.spawn(function()
		local ok, data = pcall(function()
			return storage.Read(Home.FILE)
		end)
		if not ok or type(data) ~= "string" or self._favoriteStorage ~= storage or self._favoritesChanged then
			return
		end
		local decoded, list = pcall(function()
			return HttpService:JSONDecode(data)
		end)
		if decoded and type(list) == "table" then
			self:SetFavorites(list, true)
		end
	end)
end

function RebornUI:GetFavorites()
	return table.clone(Lib._favorites)
end

function RebornUI:IsFavorite(idx)
	return table.find(Lib._favorites, idx) ~= nil
end

-- the whole list, in the order the Home page shows it
function RebornUI:SetFavorites(list, loaded)
	local new = {}
	for _, idx in ipairs(list) do
		if type(idx) == "string" and not table.find(new, idx) then
			table.insert(new, idx)
		end
	end
	Lib._favorites = new
	for _, window in ipairs(Lib.Windows) do
		window:_touch()
	end
	local storage = Lib._favoriteStorage
	if loaded or not storage then
		return
	end
	Lib._favoritesChanged = true
	task.spawn(function()
		local ok, err = pcall(function()
			storage.Write(Home.FILE, HttpService:JSONEncode(new))
		end)
		if not ok then
			warn("[RebornUI] Couldn't save favourites: " .. tostring(err))
		end
	end)
end

function RebornUI:SetFavorite(idx, enabled)
	local list = table.clone(Lib._favorites)
	local index = table.find(list, idx)
	if enabled and not index then
		table.insert(list, idx)
	elseif not enabled and index then
		table.remove(list, index)
	else
		return
	end
	self:SetFavorites(list)
end

-------------------------------------------------------------------- Watermark
-- RebornUI:AddWatermark({ Title, TitleAccent, ShowFPS, ShowPing, ShowTime, ShowUser, Text, Position })
function RebornUI:AddWatermark(opts)
	if type(opts) == "string" then
		opts = { Text = opts }
	end
	opts = opts or {}
	if Lib.Watermark then
		Lib.Watermark:Destroy()
	end
	local watermark: any = {
		_connections = {},
		Title = opts.Title,
		TitleAccent = opts.TitleAccent,
		Text = opts.Text,
		ShowFPS = opts.ShowFPS ~= false,
		ShowPing = opts.ShowPing ~= false,
		ShowTime = opts.ShowTime ~= false,
		ShowUser = opts.ShowUser == true,
		Visible = opts.Visible ~= false,
		FPS = 0,
		Ping = nil,
	}
	if watermark.Title == nil and watermark.TitleAccent == nil then
		local window = Lib.Windows[1]
		watermark.Title = window and window.Title or "reborn"
		watermark.TitleAccent = window and window.TitleAccent or "cheats"
	end
	watermark.Title = watermark.Title or ""
	watermark.TitleAccent = watermark.TitleAccent or ""

	local frame = Create("Frame", {
		Name = "Watermark",
		Position = opts.Position or UDim2.fromOffset(18, 18),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = AUTO_X,
		Visible = watermark.Visible,
		ZIndex = 110,
		Theme = { BackgroundColor3 = "Section" },
		Parent = GetOverlay(),
	}, {
		Corner(9),
		Padding(0, 12, 0, 10),
		List(9, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center),
	})
	Stroke().Parent = frame
	AccentFill(Create("Frame", {
		Size = UDim2.fromOffset(3, 14),
		LayoutOrder = 0,
		Parent = frame,
	}, { Corner(2) }), 90)
	local label = Label({
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = AUTO_X,
		Text = "",
		RichText = true,
		TextSize = 13,
		FontFace = GetFont(W_SEMI),
		LayoutOrder = 1,
		Parent = frame,
	})
	watermark.Frame = frame

	function watermark._render()
		if watermark.Text then
			label.Text = Escape(watermark.Text)
			return
		end
		local theme = Lib.Theme
		local dim = ToHex(theme.TextDim)
		local function part(text)
			return string.format('<font color="#%s">%s</font>', dim, Escape(text))
		end
		local parts = {
			string.format('%s<font color="#%s">%s</font>', Escape(watermark.Title), ToHex(theme.Accent), Escape(watermark.TitleAccent)),
		}
		if watermark.ShowUser then
			table.insert(parts, part(LocalPlayer.Name))
		end
		if watermark.ShowFPS then
			table.insert(parts, part(string.format("%d fps", math.floor(watermark.FPS + 0.5))))
		end
		if watermark.ShowPing and watermark.Ping then
			table.insert(parts, part(string.format("%d ms", math.floor(watermark.Ping + 0.5))))
		end
		if watermark.ShowTime then
			table.insert(parts, part(os.date("%H:%M:%S")))
		end
		label.Text = table.concat(parts, string.format('  <font color="#%s">|</font>  ', ToHex(theme.TextMuted)))
	end

	local frames, elapsed = 0, 0
	Connect(watermark, RunService.RenderStepped, function(delta)
		frames = frames + 1
		elapsed = elapsed + delta
		if elapsed >= 0.5 then
			watermark.FPS = frames / elapsed
			frames, elapsed = 0, 0
			if watermark.ShowPing and frame.Visible then
				watermark.Ping = GetPing()
			end
			if frame.Visible then
				watermark._render()
			end
		end
	end)
	if opts.Draggable ~= false then
		local origin, startPos
		OnDrag(watermark, frame, function(position)
			origin = position
			startPos = frame.Position
		end, function(position)
			local delta = position - origin
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end)
	end
	AddHook(watermark, watermark._render)

	function watermark:SetText(text)
		self.Text = text ~= nil and tostring(text) or nil
		self._render()
		return self
	end
	function watermark:SetTitle(titleText, accentText)
		self.Title = titleText or self.Title
		self.TitleAccent = accentText or self.TitleAccent
		self._render()
		return self
	end
	function watermark:SetVisible(visible)
		self.Visible = visible and true or false
		frame.Visible = self.Visible
		if self.Visible then
			self._render()
		end
		return self
	end
	function watermark:SetPosition(position)
		frame.Position = position
		return self
	end
	function watermark:Destroy()
		for _, connection in ipairs(self._connections) do
			connection:Disconnect()
		end
		self._connections = {}
		for index = #ThemeHooks, 1, -1 do
			if ThemeHooks[index][2] == self then
				table.remove(ThemeHooks, index)
			end
		end
		frame:Destroy()
		if Lib.Watermark == self then
			Lib.Watermark = nil
		end
	end

	watermark._render()
	Lib.Watermark = watermark
	return watermark
end

-- Obsidian-style: SetWatermark(text) shows exactly that text
function RebornUI:SetWatermark(text)
	local watermark = Lib.Watermark or self:AddWatermark()
	watermark:SetText(text)
	return watermark
end

function RebornUI:SetWatermarkVisibility(visible)
	if visible then
		local watermark = Lib.Watermark or self:AddWatermark()
		watermark:SetVisible(true)
	elseif Lib.Watermark then
		Lib.Watermark:SetVisible(false)
	end
end

-------------------------------------------------------------------- Loading screen
-- local loader = RebornUI:CreateLoader({ Title, TitleAccent, Subtitle, LogoText })
-- loader:SetProgress(0.5, "Loading assets") ... loader:Finish(function() ... end)
function RebornUI:CreateLoader(opts)
	opts = opts or {}
	local loader: any = { Progress = 0, Finished = false, _connections = {} }
	local titleText, accentText = opts.Title, opts.TitleAccent
	if titleText == nil and accentText == nil then
		titleText, accentText = "reborn", "cheats"
	end
	titleText, accentText = tostring(titleText or ""), tostring(accentText or "")
	local logoString = opts.LogoText
	if not logoString then
		if titleText == "reborn" and accentText == "cheats" then
			logoString = "RC"
		else
			logoString = string.upper(string.sub(titleText .. accentText, 1, 2))
		end
	end

	local gui = Create("ScreenGui", {
		Name = "RebornUILoader",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
		Parent = opts.Parent or LocalPlayer:WaitForChild("PlayerGui"),
	})
	loader.Gui = gui
	local backdrop = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Visible = opts.Backdrop ~= false,
		Parent = gui,
	})
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	local fit = math.min(1, (viewport.X - 24) / 360, (viewport.Y - 24) / 230)
	local holder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(340, 206),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = gui,
	})
	local scale = Create("UIScale", { Scale = fit * 0.92, Parent = holder })
	local shadow = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 4),
		Size = UDim2.new(1, 46, 1, 46),
		BackgroundTransparency = 1,
		Image = Lib.ShadowImage,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 0,
		Parent = holder,
	})
	local card = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
		Theme = { BackgroundColor3 = "Background" },
		Parent = holder,
	}, { Corner(14) })
	Stroke().Parent = card

	local logo = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 26),
		Size = UDim2.fromOffset(46, 46),
		Theme = { BackgroundColor3 = "Element" },
		Parent = card,
	}, { Corner(12) })
	Stroke().Parent = logo
	local logoScale = Create("UIScale", { Parent = logo })
	local logoLabel = Label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = GetFont(W_BOLD),
		TextSize = 18,
		Parent = logo,
	})
	local title = Label({
		Position = UDim2.fromOffset(0, 84),
		Size = UDim2.new(1, 0, 0, 24),
		Text = "",
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = GetFont(W_BOLD),
		TextSize = 20,
		Parent = card,
	})
	local subtitle = Label({
		Position = UDim2.fromOffset(0, 108),
		Size = UDim2.new(1, 0, 0, 18),
		Text = tostring(opts.Subtitle or "Loading, please wait"),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Theme = { TextColor3 = "TextDim" },
		Parent = card,
	})
	local track = Create("Frame", {
		Position = UDim2.new(0, 28, 0, 146),
		Size = UDim2.new(1, -56, 0, 6),
		Theme = { BackgroundColor3 = "Element" },
		Parent = card,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Parent = track,
	}, { Round() })
	AccentFill(fill, 0)
	local _, shineTween = AddShine(fill)
	local status = Label({
		Position = UDim2.new(0, 28, 0, 162),
		Size = UDim2.new(1, -120, 0, 18),
		Text = tostring(opts.Status or "Starting..."),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "TextMuted" },
		Parent = card,
	})
	local percent = Label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -28, 0, 162),
		Size = UDim2.fromOffset(60, 18),
		Text = "0%",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Theme = { TextColor3 = "TextDim" },
		Parent = card,
	})

	local function renderText()
		local hex = ToHex(Lib.Theme.Accent)
		title.Text = string.format('%s<font color="#%s">%s</font>', Escape(titleText), hex, Escape(accentText))
		logoLabel.Text = string.format(
			'%s<font color="#%s">%s</font>',
			Escape(string.sub(logoString, 1, 1)),
			hex,
			Escape(string.sub(logoString, 2))
		)
	end
	AddHook(loader, renderText)
	renderText()

	local fade = CaptureFade(card)
	FadeEntries(fade, false, 0)
	FadeEntries(fade, true, 0.35)
	Tween(scale, { Scale = fit }, 0.45)
	Tween(shadow, { ImageTransparency = Lib.ShadowTransparency }, 0.45)
	Tween(backdrop, { BackgroundTransparency = opts.Dim or 0.5 }, 0.35)
	local pulse = TweenService:Create(
		logoScale,
		TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.07 }
	)
	pulse:Play()

	function loader:SetProgress(value, text)
		value = math.clamp(tonumber(value) or 0, 0, 1)
		self.Progress = value
		Tween(fill, { Size = UDim2.fromScale(value, 1) }, 0.35)
		percent.Text = string.format("%d%%", math.floor(value * 100 + 0.5))
		if text then
			status.Text = tostring(text)
		end
		return self
	end

	function loader:SetStatus(text)
		status.Text = tostring(text)
		return self
	end

	function loader:SetSubtitle(text)
		subtitle.Text = tostring(text)
		return self
	end

	function loader:Destroy()
		self.Finished = true
		pulse:Cancel()
		shineTween:Cancel()
		for index = #ThemeHooks, 1, -1 do
			if ThemeHooks[index][2] == self then
				table.remove(ThemeHooks, index)
			end
		end
		gui:Destroy()
	end

	function loader:Finish(callback)
		if self._finishing then
			return
		end
		self._finishing = true
		self:SetProgress(1, opts.DoneText or "Done")
		task.delay(0.45, function()
			FadeEntries(fade, false, 0.25)
			Tween(scale, { Scale = fit * 0.96 }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			Tween(shadow, { ImageTransparency = 1 }, 0.25)
			Tween(backdrop, { BackgroundTransparency = 1 }, 0.3)
			task.delay(0.32, function()
				self:Destroy()
				if callback then
					SafeCall(callback)
				end
			end)
		end)
	end

	-- plays through a list of steps over `duration` seconds, then finishes
	function loader:Run(steps, duration, callback)
		steps = steps or { "Loading interface", "Loading icons", "Applying settings", "Ready" }
		duration = tonumber(duration) or 1.6
		task.spawn(function()
			for index, step in ipairs(steps) do
				if self._finishing or self.Finished then
					return
				end
				self:SetProgress((index - 1) / #steps, step)
				task.wait(duration / #steps)
			end
			self:Finish(callback)
		end)
		return self
	end

	return loader
end

-------------------------------------------------------------------- Dialogs
function RebornUI:Dialog(opts)
	return ShowDialog(Lib.Windows[#Lib.Windows], opts)
end

function RebornUI:Confirm(opts)
	return ShowConfirm(Lib.Windows[#Lib.Windows], opts)
end

Lib.KeybindMenu = {
	SetVisibilityControl = function(_, value)
		Lib._keybindControl = value and true or false
	end,
}

local function Serialize(value)
	local kind = typeof(value)
	if kind == "Color3" then
		return { __t = "Color3", v = ToHex(value) }
	elseif kind == "EnumItem" then
		return { __t = "Enum", v = KeyString(value) }
	elseif kind == "table" then
		local out = {}
		for key, item in pairs(value) do
			out[key] = Serialize(item)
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
			return ParseKey(value.v)
		elseif value.__t == "None" then
			return nil
		end
		local out = {}
		for key, item in pairs(value) do
			out[key] = Deserialize(item)
		end
		return out
	end
	return value
end

function RebornUI:GetConfig()
	local config = {}
	for idx, object in pairs(Lib._all) do
		local kind = object.Type
		if kind == "KeyPicker" then
			config[idx] = { __t = "Key", v = object.Value, m = object.Mode }
		elseif kind == "ColorPicker" then
			config[idx] = { __t = "Color3", v = ToHex(object.Value), a = object.Transparency }
		elseif kind == "Toggle" or kind == "Slider" or kind == "Dropdown" or kind == "Input"
			or kind == "RangeSlider" or kind == "Segmented" then
			if object.Value == nil then
				config[idx] = { __t = "None" }
			else
				config[idx] = Serialize(object.Value)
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
	-- theme presets first, so saved colours are applied on top of them
	local order = {}
	for idx in pairs(data) do
		table.insert(order, idx)
	end
	table.sort(order, function(x, y)
		local fx = (Lib._all[x] and Lib._all[x]._loadFirst) and 0 or 1
		local fy = (Lib._all[y] and Lib._all[y]._loadFirst) and 0 or 1
		if fx ~= fy then
			return fx < fy
		end
		return tostring(x) < tostring(y)
	end)
	for _, idx in ipairs(order) do
		local raw = data[idx]
		local object = Lib._all[idx]
		if not object and type(idx) == "string" then
			-- keybinds added to a toggle through its right-click menu
			local base = string.match(idx, "^(.+)_Keybind$")
			local toggle = base and Lib.Toggles[base]
			if toggle and toggle.AddKeybind then
				toggle:AddKeybind(idx, {})
				object = Lib._all[idx]
			end
		end
		if object and object.SetValue then
			if type(raw) == "table" and raw.__t == "Key" then
				pcall(object.SetValue, object, { raw.v, raw.m })
			elseif type(raw) == "table" and raw.__t == "Color3" and object.SetValueRGB then
				pcall(object.SetValueRGB, object, FromHex(raw.v), raw.a)
			else
				pcall(object.SetValue, object, Deserialize(raw))
			end
		end
	end
	return true
end

return Lib

end)()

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
