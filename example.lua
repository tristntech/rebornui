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
	Version = "2.1.0",

	Flags = {},    -- [idx] = current value (every element with an idx/Flag)
	Options = {},  -- [idx] = element object (everything except toggles)
	Toggles = {},  -- [idx] = toggle / checkbox object
	Labels = {},   -- [idx] = label object
	Buttons = {},  -- [idx] = button object
	Windows = {},

	Unloaded = false,
	ForceCheckbox = false,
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

	Theme = {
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
	},

	_connections = {},
	_unloadCallbacks = {},
	_all = {},
	_lastCapture = 0,
	_keybindControl = false,
	_themeListeners = {},
}

-- untyped alias used for dynamic fields (keeps the Luau type checker quiet)
local Lib: any = RebornUI

local ThemeBindings = {}  -- { {instance, property, themeKey} }
local ThemeHooks = {}     -- { {fn, owner} }
local Keybinds = {}       -- every key picker

-- Built-in themes. Missing keys fall back to Default. Add your own with RebornUI:RegisterTheme.
local rgb = Color3.fromRGB
Lib.ThemeName = "Default"
Lib.ThemeOrder = { "Default", "Midnight", "Ocean", "Rose", "Emerald", "Mono", "Light" }
Lib.Themes = {
	Default = table.clone(RebornUI.Theme),
	Midnight = {
		Accent = rgb(139, 92, 246), Background = rgb(10, 10, 16), Sidebar = rgb(13, 13, 21),
		Section = rgb(17, 17, 27), Element = rgb(26, 26, 40), ElementHover = rgb(35, 35, 52),
		Stroke = rgb(36, 36, 54), Text = rgb(237, 236, 248), TextDim = rgb(150, 148, 172),
		TextMuted = rgb(92, 90, 115),
	},
	Ocean = {
		Accent = rgb(14, 165, 233), Background = rgb(9, 16, 24), Sidebar = rgb(11, 20, 30),
		Section = rgb(14, 25, 37), Element = rgb(21, 35, 50), ElementHover = rgb(28, 45, 63),
		Stroke = rgb(30, 46, 64), Text = rgb(230, 240, 248), TextDim = rgb(140, 163, 184),
		TextMuted = rgb(84, 105, 126),
	},
	Rose = {
		Accent = rgb(244, 63, 94), Background = rgb(17, 12, 15), Sidebar = rgb(21, 15, 19),
		Section = rgb(27, 19, 24), Element = rgb(38, 27, 33), ElementHover = rgb(49, 35, 43),
		Stroke = rgb(52, 36, 45), Text = rgb(246, 236, 240), TextDim = rgb(176, 150, 160),
		TextMuted = rgb(115, 92, 102),
	},
	Emerald = {
		Accent = rgb(16, 185, 129), Background = rgb(10, 15, 13), Sidebar = rgb(12, 19, 16),
		Section = rgb(16, 24, 21), Element = rgb(23, 34, 30), ElementHover = rgb(31, 45, 39),
		Stroke = rgb(32, 46, 41), Text = rgb(232, 243, 238), TextDim = rgb(143, 166, 156),
		TextMuted = rgb(86, 108, 99),
	},
	Mono = {
		Accent = rgb(229, 229, 229), Background = rgb(12, 12, 12), Sidebar = rgb(15, 15, 15),
		Section = rgb(20, 20, 20), Element = rgb(30, 30, 30), ElementHover = rgb(40, 40, 40),
		Stroke = rgb(40, 40, 40), Text = rgb(240, 240, 240), TextDim = rgb(150, 150, 150),
		TextMuted = rgb(95, 95, 95), Knob = rgb(18, 18, 18),
	},
	Light = {
		Accent = rgb(37, 99, 235), Background = rgb(244, 245, 248), Sidebar = rgb(236, 238, 242),
		Section = rgb(255, 255, 255), Element = rgb(240, 241, 245), ElementHover = rgb(229, 231, 237),
		Stroke = rgb(222, 225, 232), Text = rgb(20, 22, 28), TextDim = rgb(90, 96, 110),
		TextMuted = rgb(150, 155, 168), Knob = rgb(255, 255, 255),
	},
}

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

local function Create(className, props, children)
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
	local factor = window:_unscale(1)
	local relative = (mouse - button.AbsolutePosition) * factor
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
-- Element base
--==============================================================================

local Element: any = {}
Element.__index = Element

local function SyncFlag(object)
	if object.Idx then
		Lib.Flags[object.Idx] = object.Value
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
		NoContextMenu = opts.ContextMenu == false,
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

function Element:Set(...)
	return self:SetValue(...)
end

function Element:Get()
	return self.Value
end

function Element:Destroy()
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
	if self._frame then
		self._frame:Destroy()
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

local function ClosePopup()
	if activePopup then
		local popup = activePopup
		activePopup = nil
		popup:Destroy()
	end
end

local function RefreshKeybindList()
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
		if input.UserInputType == MB1 or input.UserInputType == TOUCH then
			if activePopup then
				local popup = activePopup
				local position = PointerPosition(input)
				local topLeft = popup.AbsolutePosition
				local bottomRight = topLeft + popup.AbsoluteSize
				if position.X < topLeft.X or position.Y < topLeft.Y or position.X > bottomRight.X or position.Y > bottomRight.Y then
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
		for _, keybind in ipairs(Keybinds) do
			if keybind:_matches(input) then
				keybind:_press()
			end
		end
	end)

	Connect(Lib, UserInputService.InputEnded, function(input)
		for _, keybind in ipairs(Keybinds) do
			if keybind:_matches(input) then
				keybind:_release()
			end
		end
	end)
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
		Create("UISizeConstraint", { MinSize = Vector2.new(40, 0) }),
	})
	local stroke = Stroke()
	stroke.Parent = button
	picker._button = button

	function picker._render()
		local theme = Lib.Theme
		button.Text = picker.Listening and "..." or KeyLabel(picker._key)
		local color = picker.Listening and theme.Accent or theme.TextDim
		if picker.Disabled then
			color = theme.TextMuted
		end
		Tween(button, { TextColor3 = color }, 0.15)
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
		if key == nil or self.Listening or self.Disabled then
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
		local popup = Create("Frame", {
			Position = UDim2.fromOffset(button.AbsolutePosition.X, button.AbsolutePosition.Y + button.AbsoluteSize.Y + 4),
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

local function BuildColorPicker(window, swatchParent, panelParent, idx, opts, swatchOrder, panelOrder)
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

	-- panel layout
	local y = 8
	local titleY = y
	if picker.Title then
		y = y + 22
	end
	local svY = y
	y = y + 98
	local rowsTop = y
	local rowsHeight = hasAlpha and 32 or 12
	local innerHeight = rowsTop + rowsHeight + 12
	local panelHeight = innerHeight + 8

	local panel = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = panelOrder or 100,
		Parent = panelParent,
	})
	local box = Create("Frame", {
		Position = UDim2.fromOffset(1, 5),
		Size = UDim2.new(1, -2, 0, innerHeight),
		Theme = { BackgroundColor3 = "Element" },
		Parent = panel,
	}, { Corner(8) })
	Stroke().Parent = box

	if picker.Title then
		Label({
			Position = UDim2.fromOffset(10, titleY),
			Size = UDim2.new(1, -20, 0, 16),
			Text = tostring(picker.Title),
			FontFace = GetFont(W_SEMI),
			TextSize = 13,
			Parent = box,
		})
	end

	local sv = Create("Frame", {
		Position = UDim2.fromOffset(8, svY),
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

	local function makeBar(barY)
		local bar = Create("Frame", {
			Position = UDim2.fromOffset(8, barY),
			Size = UDim2.new(1, -104, 0, 12),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = box,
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

	local hueBar, hueCursor, hueHit = makeBar(rowsTop)
	Create("UIGradient", { Color = HUE_SEQUENCE, Parent = hueBar })

	local alphaBar, alphaCursor, alphaHit, alphaFill
	if hasAlpha then
		alphaBar, alphaCursor, alphaHit = makeBar(rowsTop + 20)
		alphaBar.BackgroundColor3 = Color3.fromRGB(60, 60, 66)
		alphaFill = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = default,
			Parent = alphaBar,
		}, { Corner(6), Create("UIGradient", { Transparency = NumberSequence.new(1, 0) }) })
	end

	local hexBox = Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0, rowsTop + rowsHeight / 2),
		Size = UDim2.fromOffset(80, 24),
		TextSize = 12,
		ClearTextOnFocus = false,
		Text = "#" .. ToHex(default),
		Theme = { BackgroundColor3 = "Section", TextColor3 = "Text" },
		Parent = box,
	}, { Corner(6) })
	Stroke().Parent = hexBox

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

	function picker:SetOpen(open)
		self.Open = open and true or false
		Tween(panel, { Size = UDim2.new(1, 0, 0, self.Open and panelHeight or 0) }, 0.35)
		return self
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
	local function setAlpha(position)
		alpha = 1 - math.clamp((position.X - alphaBar.AbsolutePosition.X) / alphaBar.AbsoluteSize.X, 0, 1)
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
	tween:Play()
	return shine, tween
end

-------------------------------------------------------------------- Context menu (right-click on elements)
local CONTEXT_TYPES = {
	Toggle = true, Slider = true, RangeSlider = true, Dropdown = true,
	Input = true, ColorPicker = true, KeyPicker = true, Segmented = true,
}
local contextClipboard = nil -- { Type, Value, Transparency, Mode }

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

local function PasteElement(object, clip)
	if object.Type == "ColorPicker" then
		object:SetValueRGB(clip.Value, clip.Transparency)
	elseif object.Type == "KeyPicker" then
		object:SetValue({ clip.Value, clip.Mode })
	else
		object:SetValue(CloneValue(clip.Value))
	end
end

local function OpenContextMenu(window, object, position)
	ClosePopup()
	local items = {}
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
			PasteElement(object, clip)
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
		Size = UDim2.fromOffset(178, 0),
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
		local x = math.min(popup.AbsolutePosition.X, screen.X - popup.AbsoluteSize.X - 6)
		local y = popup.AbsolutePosition.Y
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
		local entry = { Button = button, Info = info }
		button.MouseEnter:Connect(function()
			if filled then
				Tween(button, { BackgroundTransparency = 0.12 }, 0.15)
			else
				Tween(button, { BackgroundColor3 = Lib.Theme.ElementHover }, 0.15)
			end
		end)
		button.MouseLeave:Connect(function()
			if filled then
				Tween(button, { BackgroundTransparency = 0 }, 0.15)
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
	window._navAction = "RebornUINav_" .. HttpService:GenerateGUID(false)
	window.ToggleKey = ParseKey(opts.ToggleKey) or Enum.KeyCode.RightShift
	window.FolderCallback = opts.FolderCallback
	window.AlwaysOnTop = false
	window._notifyOrder = 0
	window._tipToken = 0

	local size = opts.Size or Vector2.new(720, 500)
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

	------------------------------------------------------------------ sidebar
	-- rounded on the left (the window no longer clips its children), square on the right
	local sidebarCorner = Corner(radius)
	local sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = main,
	}, { sidebarCorner })
	Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 16, 1, 0),
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = sidebar,
	})
	window._corners = { mainCorner, outlineCorner, sidebarCorner }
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
		Text = opts.Subtitle or opts.Footer or "Universal",
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "TextDim" },
		Parent = header,
	})
	window._subtitle = subtitle

	local function renderTitle()
		local hex = ToHex(Lib.Theme.Accent)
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
	window._pageIcon = pageIcon
	window._pageTitle = Label({
		Position = UDim2.fromOffset(58, 0),
		Size = UDim2.new(1, -330, 1, 0),
		Text = "",
		FontFace = GetFont(W_SEMI),
		TextSize = 19,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = topbar,
	})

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
	Connect(window, searchBox.Focused, function()
		Tween(searchStroke, { Color = Lib.Theme.Accent }, 0.2)
	end)
	Connect(window, searchBox.FocusLost, function()
		Tween(searchStroke, { Color = Lib.Theme.Stroke }, 0.2)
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
	local coverCorner = Corner(radius)
	window._cover = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Theme = { BackgroundColor3 = "Background" },
		Parent = pages,
	}, { coverCorner })
	table.insert(window._corners, coverCorner)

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
	}, { List(8, nil, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom) })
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
		if tooltip.Visible then
			local mouse = UserInputService:GetMouseLocation()
			tooltip.Position = UDim2.fromOffset(mouse.X + 14, mouse.Y + 16)
		end
		local target = window._navTarget
		if target then
			if target.Parent and window.Visible then
				local position = target.AbsolutePosition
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
		if input.KeyCode == Enum.KeyCode.F and window.Visible and search.Visible
			and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			task.delay(0.05, function()
				searchBox:CaptureFocus()
			end)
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

	AddHook(window, function()
		if window._setPageIconColor then
			window._setPageIconColor(Lib.Theme.Accent, 0.3)
		end
	end)

	table.insert(Lib.Windows, window)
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

	-- page icon
	for _, child in ipairs(self._pageIcon:GetChildren()) do
		if not child:IsA("UICorner") then
			child:Destroy()
		end
	end
	local icon, setColor = MakeIcon(self._pageIcon, tab.Icon, 15, 10, 2)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	setColor(Lib.Theme.Accent, 0)
	self._setPageIconColor = setColor

	local highlight = self._tabHighlight
	local y = (tab.Index - 1) * 40
	if not highlight.Visible then
		highlight.Visible = true
		instant = true
	end
	Animate(highlight, { Position = UDim2.fromOffset(12, y) }, instant and 0 or 0.35)
	self._tabBar.Size = UDim2.fromOffset(3, 4)
	Tween(self._tabBar, { Size = UDim2.fromOffset(3, 16) }, 0.4)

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
	local card = Create("TextButton", {
		Position = offscreen,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		Theme = { BackgroundColor3 = "Section" },
		Parent = wrapper,
	}, { Corner(10), Padding(12, 14, 12, 14), List(8) })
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

	local close
	local buttons = opts.Buttons
	if type(buttons) == "table" and #buttons > 0 then
		local row = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			Parent = card,
		}, { List(6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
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
			}, { Corner(6), Padding(0, 10, 0, 10) })
			if not primary then
				Stroke().Parent = button
			end
			button.MouseEnter:Connect(function()
				Tween(button, { BackgroundTransparency = 0.15 }, 0.12)
			end)
			button.MouseLeave:Connect(function()
				Tween(button, { BackgroundTransparency = 0 }, 0.12)
			end)
			button.Activated:Connect(function()
				SafeCall(info.Callback or info.Func)
				if not info.KeepOpen then
					close()
				end
			end)
		end
	end

	local track = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 3),
		LayoutOrder = 4,
		Visible = not persist,
		Theme = { BackgroundColor3 = "Element" },
		Parent = card,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = theme[colorKey],
		Parent = track,
	}, { Round() })

	Tween(card, { Position = UDim2.fromScale(0, 0) }, 0.45, Enum.EasingStyle.Quint)
	if not persist then
		Tween(fill, { Size = UDim2.fromScale(0, 1) }, time, Enum.EasingStyle.Linear)
	end

	local entry = { Wrapper = wrapper }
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
	end
	self._notifyMore.Visible = hidden > 0
	self._notifyMoreButton.Text = self._notifyExpanded and "Show less" or ("+" .. hidden .. " more")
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

	local button = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = tab.Index,
		Parent = self._tabHolder,
	})
	local icon, setIconColor = MakeIcon(button, tab.Icon, 16, 11, 1.6)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 14, 0.5, 0)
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
		local theme = Lib.Theme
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
		setIconColor(iconColor, time)
	end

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
		window:SelectTab(tab)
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
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = columns,
	}, { List(12) })
	sub.Right = Create("Frame", {
		Name = "Right",
		Position = UDim2.new(0.5, 6, 0, 0),
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = columns,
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
	}, { Corner(10) })
	Stroke().Parent = frame
	return frame
end

local function BuildBody(frame, top)
	return Create("Frame", {
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y,
		BackgroundTransparency = 1,
		Parent = frame,
	}, { List(2), Padding(0, 16, 12, 16) })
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

	local frame = BuildSectionFrame(self, column, #self.Sections + 1)
	frame.Name = name
	local description = opts.Description
	local headerHeight = description and 56 or 42

	local header = Create("Frame", { Size = UDim2.new(1, 0, 0, headerHeight), BackgroundTransparency = 1, Parent = frame })
	local icon, setIconColor = MakeIcon(header, opts.Icon or opts.IconName, 14, 11, 2)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 16, 0, 21)
	setIconColor(Lib.Theme.Accent, 0)
	AddHook(self.Window, function()
		setIconColor(Lib.Theme.Accent, 0.3)
	end)
	section._headerLabel = Label({
		Position = UDim2.fromOffset(38, 12),
		Size = UDim2.new(1, -50, 0, 18),
		Text = name,
		FontFace = GetFont(W_SEMI),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	if description then
		section._descriptionLabel = Label({
			Position = UDim2.fromOffset(38, 30),
			Size = UDim2.new(1, -50, 0, 14),
			Text = tostring(description),
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Theme = { TextColor3 = "TextDim" },
			Parent = header,
		})
	end
	Create("Frame", {
		Position = UDim2.new(0, 16, 1, -1),
		Size = UDim2.new(1, -32, 0, 1),
		BackgroundTransparency = 0.5,
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = header,
	})

	section.Frame = frame
	section.Body = BuildBody(frame, headerHeight + 4)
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
	tab.Body = BuildBody(self.Frame, 46)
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
	"AddKeyBox", "AddProgressBar", "AddRangeSlider", "AddSegmented", "AddImage",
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
		self._headerLabel.Text = self.Name
	end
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

function Section:_nextOrder()
	self._order = self._order + 1
	return self._order
end

function Section:_register(object, frame, hoverTarget)
	object._frame = frame
	frame.Visible = object.Visible ~= false
	table.insert(self.Elements, { Frame = frame, Object = object })
	if object.Tooltip or object.DisabledTooltip then
		self.Window:_attachTooltip(hoverTarget or frame, function()
			if object.Disabled and object.DisabledTooltip then
				return object.DisabledTooltip
			end
			return object.Tooltip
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

-- A transparent element row with a label on the left and a right-aligned addon strip
function Section:_row(text, height, labelOffset)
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
	local offset = labelOffset or 0
	local label = Label({
		Position = UDim2.fromOffset(offset, 0),
		Size = UDim2.new(1, -60 - offset, 1, 0),
		Text = text,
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
		label.Size = UDim2.new(1, -(window:_unscale(addons.AbsoluteSize.X) + 10 + offset), 1, 0)
	end)
	return holder, row, label, addons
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
	toggle._hover = false
	toggle._pressed = false
	toggle._addonOrder = 0
	toggle._panelOrder = 1
	toggle._pickers = {}

	local holder, row, label, addons = section:_row(toggle.Text, 30, checkbox and 28 or 0)

	local renderVisual
	if checkbox then
		local box = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			Parent = row,
		}, { Corner(5) })
		local boxStroke = Create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box })
		local check = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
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
			Animate(box, { BackgroundColor3 = on and theme.Accent or theme.Element }, time)
			Animate(boxStroke, { Color = on and theme.Accent or theme.Stroke }, time)
			Animate(short, { BackgroundColor3 = theme.Knob }, time)
			Animate(long, { BackgroundColor3 = theme.Knob }, time)
			Animate(checkScale, { Scale = on and 1 or 0 }, time == 0 and 0 or 0.25, Enum.EasingStyle.Back)
		end
	else
		local track = Create("Frame", {
			Size = UDim2.fromOffset(34, 18),
			LayoutOrder = 1000,
			Parent = addons,
		}, { Round() })
		local trackStroke = Create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = track })
		local knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 9, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			Parent = track,
		}, { Round() })
		renderVisual = function(theme, time, on)
			Animate(track, { BackgroundColor3 = on and theme.Accent or theme.Element }, time)
			Animate(trackStroke, { Color = on and theme.Accent or theme.Stroke }, time)
			local width = toggle._pressed and 15 or 12
			Animate(knob, {
				Position = on and UDim2.new(0, 25, 0.5, 0) or UDim2.new(0, 9, 0.5, 0),
				Size = UDim2.fromOffset(width, 12),
				BackgroundColor3 = on and theme.Knob or theme.TextMuted,
			}, time)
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
			textColor = theme.TextDim:Lerp(base, 0.55)
		else
			textColor = toggle.Risky and theme.Error:Lerp(theme.TextDim, 0.4) or theme.TextDim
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
		if not silent then
			self:_emit(self.Value)
		end
		RefreshKeybindList()
		return self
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
	return section:_register(toggle, holder, row)
end

function Section:AddToggle(a, b)
	local idx, opts = ParseArgs(a, b)
	return BuildToggle(self, idx, opts, Lib.ForceCheckbox == true or opts.Checkbox == true)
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
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, slider.Compact and 34 or 48),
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
	local valueBox = Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, top),
		Size = UDim2.fromOffset(86, 22),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		Theme = { TextColor3 = "TextDim" },
		Parent = holder,
	})
	local trackY = slider.Compact and 22 or 33
	local track = Create("Frame", {
		Position = UDim2.fromOffset(0, trackY),
		Size = UDim2.new(1, 0, 0, 4),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, { Round() })
	local knob = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(12, 12),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Knob" },
		Parent = track,
	}, { Round() })
	local glow = Create("UIStroke", { Thickness = 4, Transparency = 1, Parent = knob })
	Bind(glow, "Color", "Accent")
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
	end

	function slider._render(instant)
		local percent = 0
		if slider.Max > slider.Min then
			percent = (slider.Value - slider.Min) / (slider.Max - slider.Min)
		end
		local time = instant and 0 or 0.12
		Animate(fill, { Size = UDim2.fromScale(percent, 1) }, time)
		Animate(knob, { Position = UDim2.fromScale(percent, 0.5) }, time)
		if not valueBox:IsFocused() then
			valueBox.Text = display(slider.Value)
		end
		local theme = Lib.Theme
		local textColor = slider.Disabled and theme.TextMuted or (slider.Risky and theme.Error or theme.Text)
		Animate(title, { TextColor3 = textColor }, instant and 0 or 0.2)
		Animate(fill, { BackgroundTransparency = slider.Disabled and 0.6 or 0 }, instant and 0 or 0.2)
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
		local relative = (position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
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
	}, { List(0), Padding(2, 0, 4, 0) })
	local title = Label({
		Size = UDim2.new(1, 0, 0, 24),
		Text = dropdown.Text,
		TextSize = 14,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = 1,
		Theme = {},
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
		Theme = {},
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

	local searchBox
	local searchHeight = 0
	if dropdown.Searchable then
		searchHeight = 34
		local searchFrame = Create("Frame", {
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 0, 28),
			Theme = { BackgroundColor3 = "Section" },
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
		return searchHeight + count * 28 + (count - 1) * 2 + 8 + 6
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
		local textColor = dropdown.Disabled and theme.TextMuted or (dropdown.Risky and theme.Error or theme.Text)
		Animate(title, { TextColor3 = textColor }, time)
		Animate(valueLabel, { TextColor3 = dropdown.Disabled and theme.TextMuted or theme.Text }, time)
	end

	function dropdown._setText(text)
		title.Text = text
	end

	function dropdown:SetOpen(open)
		self.Open = open and not self.Disabled
		Tween(listClip, { Size = UDim2.new(1, 0, 0, self.Open and openHeight() or 0) }, 0.35)
		setChevron(self.Open)
		Tween(boxStroke, { Color = self.Open and Lib.Theme.Accent or Lib.Theme.Stroke }, 0.2)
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
			Tween(listClip, { Size = UDim2.new(1, 0, 0, openHeight()) }, 0.2)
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
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	}, { List(8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	local group = {}

	local function relayout()
		local count = #group
		for index, item in ipairs(group) do
			item._instance.Size = UDim2.new(1 / count, -(8 * (count - 1)) / count, 0, 34)
			item._instance.LayoutOrder = index
		end
	end

	local function makeButton(opts)
		local primary = opts.Style == "Primary"
		local button: any = NewElement("Button", opts.Idx, opts)
		button.DoubleClick = opts.DoubleClick == true
		button.Confirm = opts.Confirm
		button._armed = false

		local instance = Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			Text = button.Text,
			TextSize = 13,
			FontFace = GetFont(W_SEMI),
			ClipsDescendants = true,
			Theme = { BackgroundColor3 = primary and "Accent" or "Element" },
			Parent = holder,
		}, { Corner(8) })
		local stroke = Stroke(primary and "Accent" or "Stroke")
		stroke.Parent = instance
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
			Animate(instance, { TextColor3 = color, BackgroundTransparency = (button.Disabled and primary) and 0.6 or 0 }, instant and 0 or 0.15)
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
			if primary then
				Tween(instance, { BackgroundTransparency = 0.12 }, 0.15)
			else
				Tween(instance, { BackgroundColor3 = Lib.Theme.ElementHover }, 0.15)
			end
		end)
		Connect(window, instance.MouseLeave, function()
			if primary then
				Tween(instance, { BackgroundTransparency = button.Disabled and 0.6 or 0 }, 0.15)
			else
				Tween(instance, { BackgroundColor3 = Lib.Theme.Element }, 0.15)
			end
			Tween(scale, { Scale = 1 }, 0.15)
		end)
		Connect(window, instance.MouseButton1Down, function()
			if not button.Disabled then
				Tween(scale, { Scale = 0.98 }, 0.1)
			end
		end)
		Connect(window, instance.MouseButton1Up, function()
			Tween(scale, { Scale = 1 }, 0.2)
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
	table.insert(self.Elements, { Frame = holder, Object = first })
	first._frame = holder
	holder.Visible = first.Visible ~= false
	return first
end

-------------------------------------------------------------------- Keybind (standalone row)
function Section:AddKeybind(a, b)
	local idx, opts = ParseArgs(a, b)
	local holder, row, label, addons = self:_row(opts.Text or opts.Name or "Keybind", 30)
	Bind(label, "TextColor3", "Text")
	local picker = BuildKeyPicker(self.Window, addons, idx, opts, 1, nil, false)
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
	local holder, row, label, addons = self:_row(opts.Text or opts.Name or "Color", 30)
	Bind(label, "TextColor3", "Text")
	local picker = BuildColorPicker(self.Window, addons, holder, idx, opts, 1, 2)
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

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local title = Label({
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, 0, 0, 22),
		Text = input.Text,
		TextSize = 14,
		Theme = {},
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
		TextSize = 13,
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
		if typeof(color) ~= "Color3" then
			color = theme.Accent
		end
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
	return self:_register(bar, holder)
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

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, range.Compact and 34 or 48),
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
	local valueLabel = Label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(126, 22),
		Text = "",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		Theme = { TextColor3 = "TextDim" },
		Parent = holder,
	})
	local trackY = range.Compact and 22 or 33
	local track = Create("Frame", {
		Position = UDim2.fromOffset(0, trackY),
		Size = UDim2.new(1, 0, 0, 4),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Round() })
	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, { Round() })

	local function makeKnob()
		local knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(12, 12),
			ZIndex = 2,
			Theme = { BackgroundColor3 = "Knob" },
			Parent = track,
		}, { Round() })
		local glow = Create("UIStroke", { Thickness = 4, Transparency = 1, Parent = knob })
		Bind(glow, "Color", "Accent")
		return knob, glow
	end
	local lowKnob, lowGlow = makeKnob()
	local highKnob, highGlow = makeKnob()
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
		valueLabel.Text = display()
		local theme = Lib.Theme
		local textColor = range.Disabled and theme.TextMuted or (range.Risky and theme.Error or theme.Text)
		Animate(title, { TextColor3 = textColor }, instant and 0 or 0.2)
		Animate(fill, { BackgroundTransparency = range.Disabled and 0.6 or 0 }, instant and 0 or 0.2)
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

	local function valueAt(position)
		local relative = (position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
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

	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, titleText and 64 or 38),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		Parent = self.Body,
	})
	local title = Label({
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, 0, 0, 22),
		Text = seg.Text,
		TextSize = 14,
		Visible = titleText ~= nil,
		Theme = {},
		Parent = holder,
	})
	local bar = Create("Frame", {
		Position = UDim2.fromOffset(0, titleText and 28 or 3),
		Size = UDim2.new(1, 0, 0, 32),
		Theme = { BackgroundColor3 = "Element" },
		Parent = holder,
	}, { Corner(8), Padding(3, 3, 3, 3) })
	Stroke().Parent = bar
	local highlight = Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		Theme = { BackgroundColor3 = "Accent" },
		Parent = bar,
	}, { Corner(6) })
	local strip = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = bar,
	}, { List(0, Enum.FillDirection.Horizontal) })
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
				Size = UDim2.new(1 / count, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = tostring(value),
				TextSize = 13,
				FontFace = GetFont(W_SEMI),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 2,
				LayoutOrder = index,
				Theme = {},
				Parent = strip,
			})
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
		Animate(highlight, {
			Size = UDim2.new(1 / count, 0, 1, 0),
			Position = UDim2.new((selected - 1) / count, 0, 0, 0),
			BackgroundTransparency = seg.Disabled and 0.6 or 0,
		}, time, Enum.EasingStyle.Quint)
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

	build()
	AddHook(window, function()
		seg._render(false)
	end)
	seg._render(true)
	RegisterIdx(seg, "Options")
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

--==============================================================================
-- Library-level API
--==============================================================================

function RebornUI:SetTheme(changes)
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
	RefreshKeybindList()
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
		changes[key] = value
	end
	Lib.ThemeName = name
	self:SetTheme(changes)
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
	box:AddButton({
		Text = "Reset theme",
		Func = function()
			Lib:ApplyTheme("Default")
		end,
	})

	table.insert(Lib._themeListeners, function(reason)
		applying = true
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
		list:SetValues(self:List())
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

-------------------------------------------------------------------- Watermark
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
	Create("Frame", {
		Size = UDim2.fromOffset(3, 14),
		LayoutOrder = 0,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = frame,
	}, { Corner(2) })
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
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, { Round() })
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
-- RebornUI demo (v2.1)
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
	Size = Vector2.new(740, 520),
	LoadingScreen = { Duration = 1.4 }, -- short animated splash before the menu opens
})

--==============================================================================
-- Combat  (sub-tabs + two columns, like the reference menu)
--==============================================================================
local Combat = Window:AddTab("Combat", "crosshair")
local CombatMain = Combat:AddSubTab("Combat", "swords")
local AimAssist = Combat:AddSubTab("Aim Assist", "target")
local Autofarm = Combat:AddSubTab("Autofarm", "bot")

local Silent = CombatMain:AddLeftGroupbox("Silent Aim", "crosshair")
Silent:AddToggle("SilentAim_Enabled", {
	Text = "Enabled",
	Tooltip = "Master switch for this section",
	Callback = function(value)
		print("[demo] Silent Aim enabled:", value)
	end,
}):AddKeybind("SilentAim_Key", { Mode = "Toggle", Text = "Silent Aim" })
Silent:AddToggle("SilentAim_AutoShoot", { Text = "Auto Shoot" })
Silent:AddToggle("SilentAim_UseFOV", { Text = "Use FOV", Default = true })
Silent:AddDropdown("SilentAim_Part", {
	Text = "Aim Part",
	Values = { "Head", "Torso", "HumanoidRootPart", "Random" },
	Default = "Head",
	Callback = function(value)
		print("[demo] Aim part:", value)
	end,
})
Silent:AddSlider("SilentAim_HitChance", { Text = "Hit Chance", Min = 0, Max = 100, Default = 100, Suffix = "%" })
Silent:AddSlider("SilentAim_Distance", { Text = "Max Distance", Min = 0, Max = 2500, Default = 1200, Suffix = " studs" })
Silent:AddToggle("SilentAim_WallCheck", { Text = "Wall Check", Default = true })
Silent:AddToggle("SilentAim_AliveCheck", { Text = "Alive Check", Default = true })
Silent:AddToggle("SilentAim_FFCheck", { Text = "ForceField Check", Default = true })

local Aimbot = CombatMain:AddRightGroupbox("Aimbot", "target")
Aimbot:AddToggle("Aimbot_Enabled", { Text = "Enabled" })
	:AddKeyPicker("Aimbot_Key", { Default = "MB2", Mode = "Hold", SyncToggleState = true, Text = "Aimbot" })
Aimbot:AddToggle("Aimbot_UseFOV", { Text = "Use FOV", Default = true })
Aimbot:AddDropdown("Aimbot_Part", { Text = "Aim Part", Values = { "Head", "Torso", "HumanoidRootPart" }, Default = 1 })
Aimbot:AddSlider("Aimbot_Strength", { Text = "Strength", Min = 1, Max = 5, Default = 5 })
Aimbot:AddSlider("Aimbot_Smoothing", { Text = "Smoothing", Min = 0, Max = 1, Rounding = 2, Default = 0.35 })
Aimbot:AddSlider("Aimbot_Distance", { Text = "Max Distance", Min = 0, Max = 2500, Default = 1200 })
Aimbot:AddToggle("Aimbot_WallCheck", { Text = "Wall Check", Default = true })
Aimbot:AddToggle("Aimbot_Rage", { Text = "Rage Mode", Risky = true, Tooltip = "Risky options are drawn in red" })

local FOV = AimAssist:AddLeftGroupbox("FOV Circle", "circle")
FOV:AddToggle("FOV_Show", { Text = "Show Circle", Default = true }):AddColorPicker("FOV_Color", { Default = Color3.fromRGB(59, 130, 246), Title = "Circle colour" })
FOV:AddSlider("FOV_Radius", { Text = "Radius", Min = 10, Max = 600, Default = 120, Suffix = "px" })
FOV:AddSlider("FOV_Thickness", { Text = "Thickness", Min = 1, Max = 5, Rounding = 1, Default = 1.5, Compact = true })

local Prediction = AimAssist:AddRightGroupbox("Prediction", "activity")
Prediction:AddToggle("Pred_Enabled", { Text = "Velocity Prediction" })
Prediction:AddSlider("Pred_Amount", { Text = "Amount", Min = 0, Max = 1, Rounding = 3, Default = 0.135 })
Prediction:AddParagraph({
	Title = "Note",
	Content = "Everything in this demo only prints to the output. Hook your own logic into the callbacks, or read <b>Toggles.X.Value</b> / <b>Options.X.Value</b>.",
})

local Farm = Autofarm:AddLeftGroupbox({ Name = "Autofarm", Description = "Example of a groupbox description", IconName = "bot" })
Farm:AddToggle("Farm_Enabled", { Text = "Enabled" })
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

--==============================================================================
-- Character  (these actually work)
--==============================================================================
local Character = Window:AddTab("Character", "person-standing")

local Movement = Character:AddLeftGroupbox("Movement", "footprints")
Movement:AddToggle("Char_SpeedEnabled", {
	Text = "Custom WalkSpeed",
	Callback = function()
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.WalkSpeed = Toggles.Char_SpeedEnabled.Value and Options.Char_WalkSpeed.Value or 16
		end
	end,
})
Movement:AddSlider("Char_WalkSpeed", {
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
Movement:AddToggle("Char_JumpEnabled", {
	Text = "Custom JumpPower",
	Callback = function(value)
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.UseJumpPower = true
			humanoid.JumpPower = value and Options.Char_JumpPower.Value or 50
		end
	end,
})
Movement:AddSlider("Char_JumpPower", {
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
local Visuals = Window:AddTab("Visuals", "eye")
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

local EspSettings = ESP:AddLeftGroupbox("Settings", "settings")
EspSettings:AddToggle("ESP_Enabled", { Text = "Enabled" }):AddKeybind("ESP_Key", { Default = "Z" })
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
local Chat = Window:AddTab("Chat", "message-circle")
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
local Extra = Window:AddTab("Extras", "boxes")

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
local Widgets = Window:AddTab("Widgets", "layout-grid")

local Inputs = Widgets:AddLeftGroupbox("New inputs", "sliders-horizontal")
Inputs:AddSegmented("Widgets_Mode", {
	Text = "Aim mode",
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
local Cloud = Window:AddTab("Cloud", "cloud")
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
local Settings = Window:AddTab("Settings", "settings")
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

-- preset dropdown, colour pickers, corner radius and a reset button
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
	Content = "Press <b>RightShift</b> to toggle the menu.",
	Type = "Success",
	Duration = 5,
})
