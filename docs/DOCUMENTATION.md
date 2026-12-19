# RebornUI Documentation

RebornUI (styled **reborn**<b>cheats</b>) is a UI library for Roblox, written in Luau. This page covers every public function, option and property.

- [Installation](#installation)
- [Structure at a glance](#structure-at-a-glance)
- [Library](#library)
- [Window](#window)
- [Tabs and Sub-tabs](#tabs-and-sub-tabs)
- [Sections](#sections)
- [Elements](#elements)
  - [Common element API](#common-element-api)
  - [Toggle](#toggle)
  - [Slider](#slider)
  - [Dropdown](#dropdown)
  - [Button](#button)
  - [Keybind](#keybind)
  - [ColorPicker](#colorpicker)
  - [Input / Textbox](#input--textbox)
  - [Label](#label)
  - [Paragraph](#paragraph)
  - [Divider](#divider)
  - [Viewport (3D preview)](#viewport-3d-preview)
- [Notifications](#notifications)
- [Flags and configs](#flags-and-configs)
- [Theming](#theming)
- [Behaviour notes](#behaviour-notes)
- [Full example](#full-example)

---

## Installation

RebornUI runs on the **client**. It must run from a `LocalScript`, and its GUI goes into `PlayerGui`.

### Single LocalScript

Use [`example.lua`](../example.lua). It has the library built in (`local RebornUI = (function() ... end)()`), followed by a demo menu. Put it in a LocalScript in **StarterPlayer → StarterPlayerScripts** and replace the demo part with your own code.

To build your own single-file script, wrap the library the same way:

```lua
local RebornUI = (function()
	-- paste the contents of src/RebornUI.lua here
end)()

local Window = RebornUI:CreateWindow({ Title = "reborn", TitleAccent = "cheats" })
-- ...
```

### ModuleScript

Put `src/RebornUI.lua` into a ModuleScript (for example `ReplicatedStorage.RebornUI`), then:

```lua
local RebornUI = require(game:GetService("ReplicatedStorage"):WaitForChild("RebornUI"))
```

> Use **StarterPlayerScripts**, not StarterCharacterScripts. The GUI sets `ResetOnSpawn = false`, so it stays open when the character respawns, and the script should only run once.

---

## Structure at a glance

```
RebornUI
└── Window                      RebornUI:CreateWindow{...}
    └── Tab  (sidebar)          Window:AddTab{...}
        ├── SubTab (top bar)    Tab:AddSubTab{...}          (optional)
        │   └── Section         SubTab:AddSection{...}
        │       └── Elements    Section:AddToggle{...} ...
        └── Section             Tab:AddSection{...}         (tab without sub-tabs)
```

Every constructor takes either an **options table** or, as a shortcut, a **string**, which is used as the `Name` (or `Text` for labels):

```lua
local Main = Window:AddTab("Main")          -- same as Window:AddTab({ Name = "Main" })
local General = Main:AddSection("General")
General:AddLabel("Hello world")
```

---

## Library

| Member | Description |
| --- | --- |
| `RebornUI:CreateWindow(options)` | Creates and opens a window. Returns a **Window**. |
| `RebornUI:Notify(options)` | Shows a notification on the most recently created window. |
| `RebornUI:SetTheme(changes)` | Changes theme colours and tweens every element to them. See [Theming](#theming). |
| `RebornUI:SetAccent(color)` | Shortcut for `SetTheme({ Accent = color })`. |
| `RebornUI:GetFlag(flag)` | Returns the current value of a flag. |
| `RebornUI:SetFlag(flag, value)` | Sets an element's value by flag. Fires its callback. |
| `RebornUI:GetConfig()` | Returns a table holding every flagged value. |
| `RebornUI:ExportConfig()` | Returns `GetConfig()` as a JSON string. |
| `RebornUI:LoadConfig(jsonOrTable)` | Applies a config. Returns `true`, or `false, errorMessage`. |
| `RebornUI:Destroy()` | Destroys every window. |
| `RebornUI.Flags` | `{ [flag] = value }`, kept up to date at all times. |
| `RebornUI.Options` | `{ [flag] = elementObject }`. |
| `RebornUI.Theme` | The current theme colours. |
| `RebornUI.Windows` | Windows that are still open. |
| `RebornUI.Version` | Library version string. |
| `RebornUI.FontFamily` | Font family asset (default: Builder Sans). Change it **before** creating a window. |
| `RebornUI.ShadowImage` | 9-slice image used for the window drop shadow. Set it to `""` to turn the shadow off. |

---

## Window

```lua
local Window = RebornUI:CreateWindow({
	Title = "reborn",                 -- white part of the title
	TitleAccent = "cheats",           -- accent-coloured part of the title
	Subtitle = "Guild Wars",          -- small text under the title
	LogoText = "RC",                  -- logo tile text (first letter white, rest accent)
	LogoImage = nil,                  -- or an image id to use instead of LogoText
	UserTitle = "Lifetime",           -- user card, first line (default: DisplayName)
	UserSubtitle = "Premium: Yes",    -- user card, second line (default: @Username)
	Size = Vector2.new(720, 500),     -- or UDim2.fromOffset(720, 500)
	MinSize = Vector2.new(560, 380),  -- smallest size the resize grip allows
	Scale = nil,                      -- force a UI scale (default: fit to screen, max 1)
	SidebarWidth = 190,
	ToggleKey = Enum.KeyCode.RightShift,
	FolderCallback = function() end,  -- runs when the folder button (top right) is clicked
	FolderButton = true,              -- false hides the folder button
	Search = true,                    -- false hides the search box
	SearchPlaceholder = "Search... (Ctrl+F)",
	Resizable = true,                 -- false hides the resize grip
	MobileButton = nil,               -- nil = automatic (touch devices), true/false to force
	DisplayOrder = 50,                -- ScreenGui.DisplayOrder
	GuiName = "RebornUI",             -- ScreenGui name
	Parent = nil,                     -- defaults to LocalPlayer.PlayerGui
})
```

All options are optional.

### Window methods

| Method | Description |
| --- | --- |
| `Window:AddTab(options)` | Adds a sidebar tab. Returns a **Tab**. |
| `Window:SelectTab(tab)` | Switches to a tab, with the animation. |
| `Window:Notify(options)` | Shows a notification. See [Notifications](#notifications). |
| `Window:Toggle()` | Shows or hides the window, with the animation. |
| `Window:SetVisible(bool)` | Shows or hides the window. |
| `Window:IsVisible()` | Returns `true` while the window is shown. |
| `Window:SetToggleKey(key)` | Changes the toggle key (`Enum.KeyCode`, a key name such as `"Insert"`, or `nil` to disable it). |
| `Window:SetTitle(title, accent)` | Changes the two parts of the title. |
| `Window:SetSubtitle(text)` | Changes the subtitle. |
| `Window:SetUser(title, subtitle)` | Changes the user card text. |
| `Window:SetScale(number)` | Changes the UI scale (`1` = 100%). |
| `Window:Destroy()` | Closes the window with an animation and removes everything it created. |

### Built-in window behaviour

- **Drag** the window by the top bar or the logo area.
- **Resize** it with the dotted grip in the bottom-right corner.
- **Search**: type in the search box, or press **Ctrl+F**. It filters the sections and elements of the current tab by name. A section stays visible when its own name matches.
- **Toggle key**: the window ignores the toggle key while a text box has focus or while a keybind is waiting for a key.

---

## Tabs and Sub-tabs

```lua
local Combat = Window:AddTab({
	Name = "Combat",
	Icon = nil,      -- optional image id (number or "rbxassetid://..."); a ring is drawn when nil
})
```

| Method | Description |
| --- | --- |
| `Tab:AddSubTab(options)` | Adds a sub-tab to the top bar. Returns a **SubTab**. Options: `Name`, `Icon`. |
| `Tab:AddSection(options)` | Adds a section straight to the tab (for tabs without sub-tabs). |
| `Tab:Select()` | Switches to this tab. |
| `SubTab:AddSection(options)` | Adds a section to the sub-tab. |
| `SubTab:Select()` | Switches to this sub-tab. |

A tab either **has sub-tabs** or **has sections directly**. Don't mix the two on one tab. If you call `Tab:AddSection` on a tab that has sub-tabs, the section goes into the first sub-tab.

The sub-tab bar only appears once you add a sub-tab.

---

## Sections

```lua
local Silent = CombatMain:AddSection({
	Name = "Silent Aim",
	Side = "Left",   -- "Left" | "Right" | nil (nil alternates Left, Right, Left...)
	Icon = nil,      -- optional image id; draws an accent ring when nil
})
```

| Method | Description |
| --- | --- |
| `Section:SetName(text)` | Renames the section. |
| `Section:SetVisible(bool)` | Shows or hides the whole section. |
| `Section:Add...` | Adds elements, listed below. |

---

## Elements

### Common element API

Every element constructor returns an object that has these:

| Member | Description |
| --- | --- |
| `element.Type` | `"Toggle"`, `"Slider"`, `"Dropdown"`, `"Button"`, `"Keybind"`, `"ColorPicker"`, `"Input"`, `"Label"`, `"Paragraph"`, `"Divider"` or `"Viewport"`. |
| `element.Name` | Display name. |
| `element.Value` | Current value (for elements that hold one). |
| `element.Flag` | Flag name, or `nil`. |
| `element:SetVisible(bool)` | Shows or hides the element. |
| `element:Destroy()` | Removes the element and its flag. |

Every element also accepts a **`Tooltip`** option (a string). It is shown when the pointer rests on the element.

---

### Toggle

```lua
local toggle = Section:AddToggle({
	Name = "Enabled",
	Default = false,
	Flag = "Feature_Enabled",
	Tooltip = "Turns the feature on",
	Callback = function(value)  -- boolean
		print(value)
	end,
})
```

The label is dim while the toggle is off and bright while it is on, as in the reference design.

| Method | Description |
| --- | --- |
| `toggle:Set(bool, silent?)` | Sets the value. If `silent` is true, the callback does not fire. |
| `toggle:Get()` | Returns the value. |
| `toggle:Toggle()` | Flips the value. |
| `toggle:AddKeybind(options)` | Adds a keybind button to the right of the switch. Returns a [Keybind](#keybind). |
| `toggle:AddColorPicker(options)` | Adds a colour swatch to the right of the switch. Returns a [ColorPicker](#colorpicker). You can add several. |

**Inline keybinds** toggle the toggle when the key is pressed. With `Mode = "Hold"`, the toggle stays on only while the key is held.

```lua
Section:AddToggle({ Name = "Aimbot", Flag = "Aimbot" })
	:AddKeybind({ Default = Enum.KeyCode.Q, Mode = "Hold", Flag = "AimbotKey" })

local health = Section:AddToggle({ Name = "Health Bar", Default = true })
health:AddColorPicker({ Default = Color3.fromRGB(34, 197, 94), Flag = "HealthHigh" })
health:AddColorPicker({ Default = Color3.fromRGB(234, 179, 8),  Flag = "HealthMid" })
health:AddColorPicker({ Default = Color3.fromRGB(239, 68, 68),  Flag = "HealthLow" })
```

---

### Slider

```lua
local slider = Section:AddSlider({
	Name = "Smoothing",
	Min = 0,
	Max = 1,
	Default = 0.35,
	Increment = 0.05,   -- step size; it also sets how many decimals are shown (alias: Rounding)
	Suffix = "",        -- e.g. "%", "px", "s"
	Flag = "Smoothing",
	Callback = function(value) end,
})
```

- Drag the track, or click anywhere on it.
- Click the value on the right to **type an exact number**. It is rounded to `Increment` and kept between `Min` and `Max`.
- The callback only fires when the value actually changes.

| Method | Description |
| --- | --- |
| `slider:Set(number, silent?)` | Sets the value (rounded and kept in range). |
| `slider:Get()` | Returns the value. |

---

### Dropdown

```lua
local dropdown = Section:AddDropdown({
	Name = "Aim Part",
	Options = { "Head", "Torso", "HumanoidRootPart" },  -- alias: Values
	Default = "Head",          -- multi: a table, e.g. { "Head", "Torso" }
	Multi = false,             -- true lets the player pick several options
	MaxVisible = 6,            -- rows shown before the list scrolls
	Flag = "AimPart",
	Callback = function(value) end,  -- string, or a table of strings when Multi = true
})
```

The list opens **inline**, pushing the elements below it down, so it is never clipped or hidden behind other elements. A single-select dropdown closes after a choice. A multi-select one stays open.

| Method | Description |
| --- | --- |
| `dropdown:Set(value, silent?)` | Selects a value (a table when `Multi`). |
| `dropdown:Get()` | Returns the value. |
| `dropdown:Refresh(options, keepSelection?)` | Replaces the option list. |
| `dropdown:SetOpen(bool)` | Opens or closes the list. |

With no `Default`, the value is `nil` (or `{}` when `Multi`) and the box shows "None".

---

### Button

```lua
local button = Section:AddButton({
	Name = "Reset Character",
	Style = nil,          -- "Primary" for an accent-filled button
	Callback = function() end,
})
```

Buttons scale slightly when pressed and show a ripple where they were clicked.

| Method | Description |
| --- | --- |
| `button:SetText(text)` | Changes the label. |
| `button:Fire()` | Runs the callback without a click. |

---

### Keybind

```lua
local keybind = Section:AddKeybind({
	Name = "Menu Key",
	Default = Enum.KeyCode.RightShift,  -- KeyCode, UserInputType (MouseButton2/3), a key name, or nil
	Mode = "Toggle",                     -- "Toggle" or "Hold"
	Flag = "MenuKey",
	Callback = function(state) end,      -- Toggle: flips true/false on each press. Hold: true on press, false on release
	ChangedCallback = function(newKey) end, -- runs when the player binds a different key
})
```

**Binding:** click the key button. It shows `...` and the next key pressed becomes the bind.

| Key | Effect while waiting |
| --- | --- |
| Any key, or MouseButton2/3 | Binds that key |
| Backspace / Delete | Clears the bind (shows "None") |
| Escape, or a left click | Cancels and keeps the old key |

Keybinds do not fire while the player is typing in any TextBox, including the Roblox chat.

| Member | Description |
| --- | --- |
| `keybind:Set(key)` | Sets the key (`Enum`, a name string, or `nil`). Fires `ChangedCallback`. |
| `keybind:Get()` | Returns the bound `EnumItem`, or `nil`. |
| `keybind.State` | Current toggle/hold state. |
| `keybind.Mode` | `"Toggle"` or `"Hold"`. It can be changed at runtime. |

Using a keybind to change the menu key:

```lua
Section:AddKeybind({
	Name = "Menu Key",
	Default = Enum.KeyCode.RightShift,
	ChangedCallback = function(key)
		Window:SetToggleKey(key)
	end,
})
```

---

### ColorPicker

```lua
local picker = Section:AddColorPicker({
	Name = "ESP Color",
	Default = Color3.fromRGB(59, 130, 246),
	Flag = "EspColor",
	Callback = function(color) end,  -- Color3
})
```

Clicking the row or the swatch opens the picker inline. It has a saturation/value square, a hue bar and a hex box (`#RRGGBB`).

| Method | Description |
| --- | --- |
| `picker:Set(color3 or "#hex", silent?)` | Sets the colour. |
| `picker:Get()` | Returns the `Color3`. |
| `picker:SetOpen(bool)` | Opens or closes the picker. |

---

### Input / Textbox

```lua
local input = Section:AddInput({   -- alias: Section:AddTextbox
	Name = "Player Name",
	Default = "",
	Placeholder = "Type here...",
	Numeric = false,       -- true: only numbers are accepted; the callback receives a number
	MaxLength = nil,       -- cut the text to this length
	ClearOnFocus = false,
	Finished = true,       -- true: callback runs when focus is lost; false: on every keystroke
	Flag = "PlayerName",
	Callback = function(text, enterPressed) end,
})
```

| Method | Description |
| --- | --- |
| `input:Set(text, silent?)` | Sets the text. |
| `input:Get()` | Returns the text (always a string). |

---

### Label

```lua
local label = Section:AddLabel("Some <b>rich</b> text")
-- or
local label = Section:AddLabel({ Text = "Status: idle", Color = "TextDim" })  -- Color is a theme key
label:Set("Status: running")
```

Labels wrap long text and support RichText.

---

### Paragraph

```lua
local paragraph = Section:AddParagraph({
	Title = "How it works",
	Content = "Long description text. Supports <i>RichText</i>.",
})
paragraph:Set("New title", "New content")   -- either argument may be nil
```

---

### Divider

```lua
Section:AddDivider()                 -- plain line
Section:AddDivider("Advanced")       -- line with centred text
```

---

### Viewport (3D preview)

Shows a 3D model, by default **the local player's character**, slowly spinning. The player can drag it to rotate it. It updates when the character respawns.

```lua
local preview = Section:AddViewport({
	Name = "Preview",
	Height = 260,
	Model = nil,        -- a Model to show instead of the local character
	Spin = true,
	SpinSpeed = 0.6,    -- radians per second
	FieldOfView = 35,
	Zoom = 1.25,        -- larger = further away
})
```

| Method | Description |
| --- | --- |
| `preview:SetModel(model)` | Shows a different model (it is cloned, so the original is not changed). |
| `preview:Refresh()` | Re-clones the character (or `Model`). |
| `preview:SetSpin(bool)` | Turns spinning on or off. |

---

## Notifications

```lua
Window:Notify({
	Title = "Saved",
	Content = "Your config was saved.",   -- supports RichText
	Type = "Success",                     -- "Info" (accent) | "Success" | "Warning" | "Error"
	Duration = 4,                         -- seconds
})

-- shortcut: a string is used as Content
Window:Notify("Hello!")
```

Notifications slide in at the bottom-right of the screen and stack. Each has a progress bar showing the time left, and clicking one dismisses it early. `Notify` returns `{ Close = function }`, so you can also close it from code.

---

## Flags and configs

Give an element a `Flag` and its value is always available in `RebornUI.Flags`:

```lua
local RunService = game:GetService("RunService")

Section:AddSlider({ Name = "FOV", Min = 30, Max = 120, Default = 70, Flag = "FOV" })

RunService.RenderStepped:Connect(function()
	workspace.CurrentCamera.FieldOfView = RebornUI.Flags.FOV
end)
```

Flag names must be **unique** across the whole library.

### Saving and loading

```lua
local json = RebornUI:ExportConfig()   -- string
RebornUI:LoadConfig(json)              -- sets every flagged element and fires its callback
```

`Color3`, `Enum` values (keybinds) and multi-select tables are converted to and from JSON for you. Buttons are skipped.

A LocalScript cannot save files. To keep configs between sessions, send the JSON to the server and store it with a DataStore:

```lua
-- Server Script (ServerScriptService)
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("RebornUIConfigs")
local remote = Instance.new("RemoteFunction")
remote.Name = "RebornConfig"
remote.Parent = game:GetService("ReplicatedStorage")

remote.OnServerInvoke = function(player, action, json)
	if action == "save" and type(json) == "string" and #json < 100000 then
		return pcall(store.SetAsync, store, player.UserId, json)
	elseif action == "load" then
		local ok, data = pcall(store.GetAsync, store, player.UserId)
		return ok and data or nil
	end
end
```

```lua
-- In your LocalScript
local remote = game:GetService("ReplicatedStorage"):WaitForChild("RebornConfig")
remote:InvokeServer("save", RebornUI:ExportConfig())
local saved = remote:InvokeServer("load")
if saved then RebornUI:LoadConfig(saved) end
```

---

## Theming

Default theme keys:

| Key | Default | Used for |
| --- | --- | --- |
| `Accent` | `#3B82F6` | Highlights, switches, sliders, the title accent |
| `Background` | `#0D0E12` | Window background |
| `Sidebar` | `#101116` | Sidebar |
| `Section` | `#14151B` | Section cards, notifications |
| `Element` | `#1D1F26` | Inputs, dropdowns, buttons, switch tracks |
| `ElementHover` | `#262831` | Hover state |
| `Stroke` | `#252730` | Borders and dividers |
| `Text` | `#ECEEF3` | Main text |
| `TextDim` | `#9499A6` | Secondary text, toggles that are off |
| `TextMuted` | `#5A5F6C` | Placeholders and icons |
| `Knob` | `#FFFFFF` | Slider and switch knobs |
| `Success` / `Warning` / `Error` | green / amber / red | Notifications, online dot |

Change colours at runtime (everything tweens to the new colours):

```lua
RebornUI:SetAccent(Color3.fromRGB(139, 92, 246))   -- purple

RebornUI:SetTheme({
	Background = Color3.fromRGB(10, 10, 14),
	Section = Color3.fromRGB(18, 18, 24),
})
```

To change the theme **before** the window is built (no tween), edit the table first:

```lua
RebornUI.Theme.Accent = Color3.fromRGB(16, 185, 129)
local Window = RebornUI:CreateWindow({...})
```

### Fonts

```lua
RebornUI.FontFamily = "rbxasset://fonts/families/GothamSSm.json"  -- set before CreateWindow
```

---

## Behaviour notes

- **Callbacks don't fire when an element is created.** They fire on player interaction, `:Set()`, `RebornUI:SetFlag()` and `RebornUI:LoadConfig()`. To apply defaults at startup, read `RebornUI.Flags` or call your function once yourself.
- **`silent`:** `:Set(value, true)` updates the element without firing its callback.
- **Errors in callbacks** are caught. They are printed with `warn("[RebornUI] Callback error: ...")` and do not break the UI. Each callback runs in its own thread, so it can yield (`task.wait`, `InvokeServer`, ...).
- **No image assets are needed.** Icons such as the rings, chevron, search glass, folder and grip are drawn with frames. The only image is the optional window shadow (`RebornUI.ShadowImage`).
- **Screen fit:** the window scales down to fit small screens. Touch devices get a floating draggable toggle button.
- The window uses a `CanvasGroup` so it can fade in and out as a whole.

---

## Full example

See [`examples/demo.lua`](../examples/demo.lua) for a full menu with every element type. It uses the layout from the reference design: Combat with sub-tabs, Visuals with ESP settings and a character preview, and Character, Chat, Cloud and Settings tabs. [`example.lua`](../example.lua) is the same demo with the library bundled into one LocalScript.
