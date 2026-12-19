# RebornUI Documentation (v2)

RebornUI (styled **reborn**<b>cheats</b>) is a UI library for Roblox, written in Luau. This page covers every public function, option and property.

RebornUI has two ways of writing a menu, and you can mix them freely:

- **RebornUI style**: options tables with `Name` and `Flag`, e.g. `Section:AddToggle({ Name = "Enabled", Flag = "Enabled" })`.
- **Obsidian / Linoria style**: an index first, then options, e.g. `Groupbox:AddToggle("Enabled", { Text = "Enabled" })`, read back with `Toggles.Enabled.Value`. Most Obsidian scripts run with only the `Library` line changed.

Contents:

- [Installation](#installation)
- [Icons](#icons)
- [Structure at a glance](#structure-at-a-glance)
- [Library](#library)
- [Window](#window)
- [Tabs and sub-tabs](#tabs-and-sub-tabs)
- [Groupboxes (sections)](#groupboxes-sections)
- [Tabboxes](#tabboxes)
- [Elements](#elements)
  - [Indexes, Toggles and Options](#indexes-toggles-and-options)
  - [Common element API](#common-element-api)
  - [Toggle and Checkbox](#toggle-and-checkbox)
  - [KeyPicker / Keybind](#keypicker--keybind)
  - [ColorPicker](#colorpicker)
  - [Slider](#slider)
  - [Dropdown](#dropdown)
  - [Button](#button)
  - [Input / Textbox](#input--textbox)
  - [Label](#label)
  - [Paragraph](#paragraph)
  - [Divider](#divider)
  - [Viewport (3D preview)](#viewport-3d-preview)
  - [KeyBox](#keybox)
- [Notifications](#notifications)
- [Keybind list](#keybind-list)
- [Configs](#configs)
- [Theming](#theming)
- [Coming from Obsidian](#coming-from-obsidian)
- [Behaviour notes](#behaviour-notes)

---

## Installation

RebornUI runs on the **client**. Run it from a `LocalScript`; its GUI goes into `PlayerGui`.

### Single LocalScript

Use [`example.lua`](../example.lua). It has the library built in (`local RebornUI = (function() ... end)()`), followed by the demo menu. Put it in a LocalScript in **StarterPlayer → StarterPlayerScripts** and replace the demo part with your own code.

### ModuleScript

Put [`src/RebornUI.lua`](../src/RebornUI.lua) in a ModuleScript (for example `ReplicatedStorage.RebornUI`) and require it from a LocalScript:

```lua
local RebornUI = require(game:GetService("ReplicatedStorage"):WaitForChild("RebornUI"))
```

---

## Icons

Tab, sub-tab and groupbox icons come from one image: [`assets/icons.png`](../assets/icons.png), a 1024×1024 sheet of 252 [Lucide](https://lucide.dev) icons (ISC licence, see [`assets/LICENSE-lucide.txt`](../assets/LICENSE-lucide.txt)).

The sheet is already uploaded and set as the default, `RebornUI.IconSheet = "rbxassetid://137121423191169"`, so icons work without any setup.

To use your own copy (for example an edited sheet), upload it and point the library at it:

1. In Studio open **View → Asset Manager**, click **Bulk Import** and pick `assets/icons.png` (or upload it on the Creator Dashboard under *Development Items → Decals*).
2. Right-click the uploaded image → **Copy ID to Clipboard**. If you uploaded a *decal*, use the **image** id, not the decal id (the image id is usually the decal id minus a small number; inserting the decal in Studio and looking at its `Texture` property shows it).
3. Before you create the window:

```lua
RebornUI.IconSheet = "rbxassetid://1234567890" -- your image id (default: 137121423191169)
```

Then pass Lucide names wherever an icon is accepted:

```lua
Window:AddTab("Combat", "crosshair")
Tab:AddSubTab("ESP", "scan")
Tab:AddLeftGroupbox("Movement", "footprints")
```

Every name is in `RebornUI.IconNames`. Some useful ones: `user`, `users`, `crosshair`, `target`, `swords`, `shield`, `eye`, `scan`, `sun`, `moon`, `settings`, `wrench`, `palette`, `cloud`, `save`, `folder`, `message-circle`, `bell`, `boxes`, `layers`, `bot`, `zap`, `flame`, `sparkles`, `camera`, `keyboard`, `key-round`, `lock`, `info`, `activity`, `gauge`, `footprints`, `person-standing`, `rocket`, `globe`, `code`, `power`.

With `IconSheet = ""` (or a name that isn't in the sheet) a small ring is drawn instead, so nothing breaks.

If `IconSheet` is a **Decal** id, the library notices (through `MarketplaceService:GetProductInfo`), uses the decal's 420×420 thumbnail and prints a warning: the icons still show, but they are blurrier. If the sheet fails to load at all, every icon falls back to a ring and a warning is printed.

To turn a Decal id into an Image id: in Studio, select any ImageLabel, paste the decal id into its **Image** property and press Enter. Studio replaces it with `rbxassetid://<image id>`.

An icon can also be:

- a number or numeric string: `"95816097006870"`, used as `rbxassetid://...`
- a full content URL: `"rbxassetid://..."` or `"rbxthumb://..."`

`RebornUI:GetIcon(name)` returns `image, rectOffset, rectSize` if you want to use a sheet icon in your own GUI.

---

## Structure at a glance

```
RebornUI
└── Window                         RebornUI:CreateWindow({...})
    └── Tab (sidebar)              Window:AddTab("Name", "icon")
        ├── SubTab (optional)      Tab:AddSubTab("Name", "icon")
        │   ├── Groupbox           SubTab:AddLeftGroupbox("Name", "icon")
        │   └── Tabbox             SubTab:AddRightTabbox()
        │       └── Tab            Tabbox:AddTab("Name")
        └── Elements               Groupbox:AddToggle("Idx", {...}) ...
```

- A tab doesn't need sub-tabs. `Tab:AddLeftGroupbox(...)` (and every other groupbox/tabbox method) works on the tab directly.
- Groupboxes go into two columns: `Left` and `Right`. Without a side they alternate.
- You can even add elements straight to a tab (`Tab:AddToggle(...)`); they go into one automatic groupbox named after the tab.

---

## Library

| Field / method | Description |
| --- | --- |
| `RebornUI.Version` | Library version (`"2.0.0"`). |
| `RebornUI.Toggles` | `[idx] = toggle or checkbox` |
| `RebornUI.Options` | `[idx] = every other element with an index` (sliders, dropdowns, inputs, colour pickers, key pickers) |
| `RebornUI.Labels`, `RebornUI.Buttons` | Labels and buttons that were given an index. |
| `RebornUI.Flags` | `[idx] = current value` of every indexed element (plain values). |
| `RebornUI.Theme` | The current theme colours. Change them with `SetTheme`. |
| `RebornUI.IconSheet` | Image id of the icon sheet, `"rbxassetid://137121423191169"` by default (see [Icons](#icons)). |
| `RebornUI.ForceCheckbox` | `true` = `AddToggle` draws checkboxes instead of switches. |
| `RebornUI.ToggleKeybind` | Set to a key picker (`Options.MenuKeybind`) to make it the menu key for every window. |
| `RebornUI.KeybindFrame` | The keybind list frame. Set `.Visible` to show or hide it. |
| `RebornUI.KeybindMenu:SetVisibilityControl(bool)` | `true` = the keybind list hides and shows together with the window. |
| `RebornUI.NotifySide` | `"Right"` (default) or `"Left"`. |
| `RebornUI.CornerRadius` | Default window corner radius (12). |
| `RebornUI.ShadowTransparency` | Window shadow strength, `0.78` by default (1 = no shadow). Set it before `CreateWindow`. |
| `RebornUI.FontFamily` | Font family used for new instances (Builder Sans). |
| `RebornUI.Unloaded` | `true` after `Unload()`. |
| `RebornUI:CreateWindow(options)` | Creates a window. See [Window](#window). |
| `RebornUI:Notify(options)` / `RebornUI:Notify(text, seconds)` | Shows a notification on the newest window. |
| `RebornUI:SetNotifySide("Left" \| "Right")` | Moves notifications. |
| `RebornUI:SetDPIScale(percent)` | Scales every window, `100` = normal. |
| `RebornUI:SetTheme(table)` | Changes theme colours with a tween. |
| `RebornUI:SetAccent(Color3)` | Shortcut for `SetTheme({ Accent = color })`. |
| `RebornUI:GetFlag(idx)` / `RebornUI:SetFlag(idx, value)` | Read or set an element by index. |
| `RebornUI:GetConfig()` / `ExportConfig()` / `LoadConfig(data)` | See [Configs](#configs). |
| `RebornUI:AddDraggableLabel(text)` | A small draggable label (watermark). Returns `{ SetText, SetVisible }`. |
| `RebornUI:OnUnload(fn)` | Runs `fn` when the library unloads. |
| `RebornUI:Unload()` / `RebornUI:Destroy()` | Destroys every window, disconnects everything and runs the unload callbacks. |
| `RebornUI:GetIcon(name)` | See [Icons](#icons). |

---

## Window

```lua
local Window = RebornUI:CreateWindow({
	Title = "reborn",          -- white part of the title
	TitleAccent = "cheats",    -- accent-coloured part
	Footer = "Guild Wars",     -- small text under the title (alias: Subtitle)
	Icon = "crosshair",        -- logo icon (alias: LogoImage); otherwise LogoText is shown
	LogoText = "RC",           -- 2 letters, 2nd one in the accent colour
	UserTitle = "Lifetime",    -- user card (defaults: display name / @username)
	UserSubtitle = "Premium: Yes",
	ToggleKey = Enum.KeyCode.RightShift, -- or "RightShift"
	NotifySide = "Right",
	Size = Vector2.new(720, 500),        -- or UDim2.fromOffset(...)
	MinSize = Vector2.new(560, 380),
	Position = UDim2.fromScale(0.5, 0.5),
	SidebarWidth = 190,
	CornerRadius = 12,
	AutoShow = true,           -- open straight away
	Search = true,             -- search box in the top bar
	FolderButton = true,       -- folder button next to the search box
	FolderCallback = function() end,
	Resizable = true,
	MobileButton = nil,        -- nil = only on touch devices
	Scale = nil,               -- nil = fit the screen
	DisplayOrder = 50,
	GuiName = "RebornUI",
})
```

If you leave out both `Title` and `TitleAccent` you get **reborn**<b>cheats</b>. Passing only `Title = "My Hub"` shows exactly that, the way Obsidian does.

| Method | Description |
| --- | --- |
| `Window:AddTab(name, icon)` / `AddTab({ Name, Icon })` | Adds a sidebar tab. |
| `Window:AddKeyTab(name, icon)` | A tab with one centred column (for key systems). |
| `Window:SelectTab(tab)` | Opens a tab (same as `tab:Select()`). |
| `Window:Toggle()`, `SetVisible(bool)`, `IsVisible()` | Show or hide with the open/close animation. |
| `Window:SetToggleKey(key)` | Changes the menu key. |
| `Window:SetTitle(title, accent)` | Changes the title. |
| `Window:SetFooter(text)` / `SetSubtitle(text)` | Changes the text under the title. |
| `Window:SetUser(title, subtitle)` | Changes the user card text. |
| `Window:SetFolderCallback(fn)` | What the folder button does. |
| `Window:SetScale(number)` | Sets the UI scale. |
| `Window:SetCornerRadius(px)` | Changes the corner radius. |
| `Window:SetAlwaysOnTop(bool)` | Puts the GUI above other GUIs. |
| `Window:Notify(options)` | Same as `RebornUI:Notify` for this window. |
| `Window:Destroy()` / `Window:Unload()` | Removes this window only. |

Controls: drag the top bar or the logo area to move, drag the grip in the bottom-right corner to resize, **Ctrl+F** focuses the search box. Search filters the groupboxes and elements of the open tab.

---

## Tabs and sub-tabs

```lua
local Combat = Window:AddTab("Combat", "crosshair")
local Aim = Combat:AddSubTab("Aim", "target")   -- optional
local Misc = Combat:AddSubTab("Misc", "wrench")
```

| Method | Description |
| --- | --- |
| `Tab:AddSubTab(name, icon)` | Adds a sub-tab (the bar under the title appears once there is one). |
| `Tab:Select()` / `SubTab:Select()` | Opens it. |
| `Tab:UpdateWarningBox({ Visible, Title, Text, IsNormal })` | Box above the groupboxes. `IsNormal = true` uses the accent colour instead of yellow. Also on sub-tabs. |
| `Tab:AddLeftGroupbox`, `AddRightGroupbox`, `AddGroupbox`, `AddSection` | See below. Work on tabs and sub-tabs. |
| `Tab:AddLeftTabbox`, `AddRightTabbox`, `AddTabbox` | See [Tabboxes](#tabboxes). |

---

## Groupboxes (sections)

```lua
local Box = Tab:AddLeftGroupbox("Movement", "footprints")
local Box2 = Tab:AddRightGroupbox({ Name = "Camera", IconName = "camera", Description = "Optional second line" })
local Box3 = Tab:AddSection({ Name = "Auto side" })        -- alternates left/right
local Box4 = Tab:AddGroupbox({ Name = "Pinned", Side = "Right" })
```

`AddSection` and `AddGroupbox` are the same thing. Options: `Name` (or `Title`), `Side` (`"Left"`/`"Right"`), `Icon` (or `IconName`), `Description`.

| Method | Description |
| --- | --- |
| `Groupbox:SetName(text)` | Changes the header. |
| `Groupbox:SetDescription(text)` | Changes the description (only if it was created with one). |
| `Groupbox:SetVisible(bool)` | Hides or shows the whole groupbox. |
| `Groupbox:Add...` | Every element below. |

---

## Tabboxes

A groupbox with its own small tabs on top.

```lua
local TabBox = Tab:AddRightTabbox()      -- or AddLeftTabbox(), AddTabbox({ Side = "Left" })
local First = TabBox:AddTab("Tab 1")
First:AddToggle("Tab1Toggle", { Text = "Tab1 Toggle" })
local Second = TabBox:AddTab("Tab 2")
Second:AddSlider("Tab2Slider", { Text = "Slider", Min = 0, Max = 10, Default = 3 })
```

Each tabbox tab works like a groupbox. `TabBox:SetVisible(bool)` hides the whole thing; `First:Select()` switches tabs.

---

## Elements

### Indexes, Toggles and Options

Every `Add...` function takes either an options table, or an **index** followed by an options table:

```lua
Box:AddToggle({ Name = "Fly", Flag = "Fly" })   -- RebornUI style
Box:AddToggle("Fly", { Text = "Fly" })          -- Obsidian style (same result)
```

`Name`/`Text`/`Title` all mean the label, and `Flag`/an index both mean the id. An element with an id is stored:

- toggles and checkboxes in `RebornUI.Toggles[id]`
- everything else in `RebornUI.Options[id]`
- its current plain value in `RebornUI.Flags[id]`

```lua
local Toggles, Options = RebornUI.Toggles, RebornUI.Options
print(Toggles.Fly.Value, Options.Speed.Value)
Toggles.Fly:OnChanged(function(value) print("fly", value) end)
```

Every element is also returned by its `Add...` call, so you can keep it in a local instead.

### Common element API

| Member | Description |
| --- | --- |
| `.Value` | Current value. |
| `.Text` | Label text. |
| `.Type` | `"Toggle"`, `"Slider"`, `"Dropdown"`, `"Input"`, `"ColorPicker"`, `"KeyPicker"`, `"Button"`, `"Label"`, ... |
| `:SetValue(value)` (alias `:Set`) | Sets the value and fires the callbacks. Many elements accept `SetValue(value, true)` to skip callbacks. |
| `:Get()` | Returns `.Value`. |
| `:OnChanged(fn)` | Adds another change listener. Returns the element. |
| `:SetText(text)` | Changes the label. |
| `:SetVisible(bool)` | Hides or shows the element. |
| `:SetDisabled(bool)` | Greys it out and blocks input. |
| `:Destroy()` | Removes it (and its id). |

Common options: `Callback` (also `Func`), `Default`, `Tooltip`, `DisabledTooltip` (shown while disabled), `Disabled`, `Visible`, `Risky` (label drawn in red).

Callbacks run in their own thread, and errors are printed with `warn` instead of breaking the UI.

### Toggle and Checkbox

```lua
local Fly = Box:AddToggle("Fly", {
	Text = "Fly",
	Default = false,
	Tooltip = "Lets you fly",
	Risky = false,
	Callback = function(value) end,
})

Box:AddCheckbox("AutoSave", { Text = "Auto save", Default = true })
```

- `AddToggle` draws a switch, `AddCheckbox` a checkbox. `RebornUI.ForceCheckbox = true` (or `Checkbox = true` in the options) makes `AddToggle` draw a checkbox too.
- `:SetValue(bool)`, `:Toggle()`.
- Add-ons sit on the right of the row and **return the toggle**, so they chain:

```lua
Box:AddToggle("ESP", { Text = "ESP" })
	:AddColorPicker("ESPColor", { Default = Color3.new(1, 0, 0) })
	:AddKeyPicker("ESPKey", { Default = "Z", SyncToggleState = true, Mode = "Toggle", Text = "ESP" })
```

- `toggle:AddKeyPicker(idx, options)`: a key picker. With `SyncToggleState = true` the key flips the toggle (`Toggle` mode) or holds it on (`Hold` mode).
- `toggle:AddKeybind(idx, options)`: the same, but `SyncToggleState` defaults to `true`.
- `toggle:AddColorPicker(idx, options)`: a colour swatch; the picker opens under the row.

### KeyPicker / Keybind

On its own row:

```lua
local Zoom = Box:AddKeybind("ZoomKey", {      -- alias: AddKeyPicker
	Text = "Hold to zoom",
	Default = "C",          -- "C", "MB2", Enum.KeyCode.C, Enum.UserInputType.MouseButton2 or "None"
	Mode = "Hold",          -- "Toggle" | "Hold" | "Always" | "Press"
	NoUI = false,           -- true = hide from the keybind list
	Callback = function(state) end,          -- Toggle: new state, Hold: true/false, Press: true
	ChangedCallback = function(newKey) end,  -- when the user rebinds it
})
```

Or on a label or a toggle: `Box:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true })`.

- Click the key button, then press a key (or right/middle mouse) to bind it. **Backspace**/**Delete** clears it, **Escape** cancels.
- **Right-click** the key button to choose the mode.
- `.Value` is the key as a string (`"C"`, `"MB2"`, `"None"`), `.Mode` the mode.
- `:GetState()`: `true` while active (toggled on, held, or `Always`).
- `:SetValue("Q")`, `:SetValue({ "MB2", "Hold" })`, `:SetMode("Toggle")`.
- `:OnClick(fn)`: runs on each press in `Toggle` and `Press` mode.
- Keys are ignored while a TextBox is focused.

### ColorPicker

On its own row (click the row or the swatch to open):

```lua
local Accent = Box:AddColorPicker("AccentColor", {
	Text = "Accent",
	Default = Color3.fromRGB(59, 130, 246),
	Title = "Accent colour",   -- header inside the picker
	Transparency = 0,          -- add this to show an alpha bar (0 = opaque)
	Callback = function(color) end,
})
```

Or on a label/toggle: `Box:AddLabel("Color"):AddColorPicker("Color1", { Default = Color3.new(0, 1, 0) })`.

- `.Value` is a `Color3`, `.Transparency` a number (when enabled).
- `:SetValueRGB(Color3, transparency?)`, `:SetValue(Color3 | "#hex" | { h, s, v }, transparency?)`.
- `:SetOpen(bool)`.
- Saturation/value square, hue bar, optional alpha bar and a hex box.

### Slider

```lua
Box:AddSlider("Speed", {
	Text = "WalkSpeed",
	Default = 16,
	Min = 0,
	Max = 100,
	Rounding = 0,       -- decimal places (Obsidian meaning)
	Increment = nil,    -- step size instead of Rounding, e.g. 0.5 or 5
	Suffix = " studs",
	Prefix = "",
	Compact = false,    -- smaller, no label
	FormatDisplayValue = function(slider, value) return value .. "!" end,
	Callback = function(value) end,
})
```

- Drag the bar, or click the number and type a value.
- `:SetValue(number)`, `:SetMin(n)`, `:SetMax(n)`, `:SetPrefix(text)`, `:SetSuffix(text)`.

### Dropdown

```lua
Box:AddDropdown("AimPart", {
	Text = "Aim part",
	Values = { "Head", "Torso", "HumanoidRootPart" },   -- alias: Options
	Default = "Head",          -- a value, or an index (1)
	Multi = false,
	Searchable = false,        -- search box at the top of the list
	AllowNull = false,         -- clicking the selected item clears it
	DisabledValues = { "Torso" },
	MaxVisibleDropdownItems = 8,
	FormatDisplayValue = function(value) return string.upper(value) end,
	Callback = function(value) end,
})
```

- **Multi**: `.Value` is a set: `{ Head = true, Torso = true }`. `Default` can be a list `{ "Head" }`, a set or an index. Use `:GetActiveValues()` for a list.
- **Dictionary values**: `Values = { head = "Head", torso = "Torso" }` stores the key and shows the label.
- **Players / Teams**: `SpecialType = "Player"` (with `ExcludeLocalPlayer = true` to leave yourself out) or `SpecialType = "Team"` fills and updates the list automatically.
- `:SetValue(value)`, `:SetValues(list)` (keeps the selection if it still exists), `:Refresh(list, keepSelection)`, `:AddValues(list)`, `:SetDisabledValues(list)`, `:SetOpen(bool)`.

### Button

```lua
local Button = Box:AddButton({
	Text = "Teleport",
	Func = function() end,     -- alias: Callback
	DoubleClick = false,       -- true = needs a second click ("Are you sure?")
	Style = "Primary",         -- accent-filled button (optional)
	Tooltip = "...",
	Risky = false,
	Disabled = false,
})

Box:AddButton("Unload", function() RebornUI:Unload() end)   -- short form

Button:AddButton({ Text = "Sub button", Func = function() end })   -- sits next to it
```

`Button:AddButton(...)` returns the new sub button. `:Fire()` runs the callback in code.

### Input / Textbox

```lua
Box:AddInput("Message", {     -- alias: AddTextbox
	Text = "Message",
	Default = "",
	Placeholder = "Type here...",
	Numeric = false,          -- only allow numbers (Value becomes a number in callbacks)
	Finished = false,         -- true = only fire when Enter is pressed
	ClearTextOnFocus = false,
	MaxLength = nil,
	Callback = function(text) end,
})
```

By default the callback fires on every change, like Obsidian. Use `Finished = true` to fire on Enter only.

### Label

```lua
Box:AddLabel("Plain text")
Box:AddLabel("Long text that wraps onto more lines", true)   -- (text, doesWrap, idx)
Box:AddLabel("Status", { Text = "Waiting...", DoesWrap = false })  -- (idx, options)
```

- Rich text works (`<b>bold</b>`, `<font color="#ff0000">red</font>`).
- `:SetText(text)` changes it. Labels with an index are in `RebornUI.Labels`.
- `label:AddColorPicker(...)` and `label:AddKeyPicker(...)` add a swatch or key on the right and return the label.
- Option `Color = "Accent"` (any theme key) colours the text.

### Paragraph

```lua
local P = Box:AddParagraph({ Title = "Note", Content = "Longer text with <b>rich text</b>." })
Box:AddParagraph("Title", "Content")
P:SetContent("New text")
```

### Divider

```lua
Box:AddDivider()
Box:AddDivider("Optional text")
```

### Viewport (3D preview)

```lua
local Preview = Box:AddViewport({
	Height = 260,
	Model = nil,        -- nil = your own character (updates when it respawns)
	Spin = true,
	SpinSpeed = 0.6,
	FieldOfView = 35,
	Zoom = 1.25,
})
Preview:SetModel(workspace.Dummy)
Preview:Refresh()
Preview:SetSpin(false)
```

Drag the preview to rotate it.

### KeyBox

```lua
local KeyTab = Window:AddKeyTab("Key System")
KeyTab:AddKeyBox(function(key)
	print("Entered key:", key)
end)
```

An input with a **Submit** button. Options form: `AddKeyBox({ Text, Placeholder, ButtonText, Callback })`.

---

## Notifications

```lua
RebornUI:Notify({
	Title = "Saved",
	Content = "Your config was saved.",   -- alias: Description, Text
	Duration = 4,                          -- alias: Time
	Type = "Success",                      -- "Info" | "Success" | "Warning" | "Error"
})
RebornUI:Notify("Short message", 3)
```

Click a notification to close it early. The call returns `{ Close = fn }`.

---

## Keybind list

A small draggable panel that lists every key picker (except ones with `NoUI = true`) and highlights the active ones.

```lua
RebornUI.KeybindFrame.Visible = true
RebornUI.KeybindMenu:SetVisibilityControl(true) -- hide it together with the menu
```

---

## Configs

Every element with an id is part of the config.

```lua
local json = RebornUI:ExportConfig()   -- JSON string
local data = RebornUI:GetConfig()      -- the same as a table
RebornUI:LoadConfig(json)              -- or a table; returns true or false, "error"
```

Colours are stored as hex (plus transparency), keys as their name and mode, and multi-dropdowns as sets.

LocalScripts can't write files, so store the JSON yourself (for example in a DataStore through a RemoteEvent) and pass it back to `LoadConfig`.

---

## Theming

```lua
RebornUI:SetAccent(Color3.fromRGB(139, 92, 246))
RebornUI:SetTheme({
	Background = Color3.fromRGB(10, 10, 12),
	Section = Color3.fromRGB(18, 18, 22),
})
```

| Key | Used for |
| --- | --- |
| `Accent` | Highlights, active toggles, slider fill, the "cheats" text |
| `Background` | Window background |
| `Sidebar` | Sidebar background |
| `Section` | Groupboxes, notifications, tooltips |
| `Element` | Inputs, dropdowns, toggle tracks, buttons |
| `ElementHover` | Hovered elements |
| `Stroke` | Borders and dividers |
| `Text` / `TextDim` / `TextMuted` | Main, secondary and disabled text |
| `Knob` | Toggle knob, slider knob, check mark |
| `Success` / `Warning` / `Error` | Notification types, warning box, risky elements |

Every element recolours with a short tween.

---

## Coming from Obsidian

Most Obsidian scripts run after changing the line that loads the library:

```lua
local Library = RebornUI          -- (or require(...) / the bundled function)
local Options, Toggles = Library.Options, Library.Toggles

local Window = Library:CreateWindow({ Title = "My Hub", Footer = "v1.0", NotifySide = "Right" })
local Tabs = { Main = Window:AddTab("Main", "user") }
local LeftGroupBox = Tabs.Main:AddLeftGroupbox("Groupbox", "boxes")
LeftGroupBox:AddToggle("MyToggle", { Text = "This is a toggle", Default = true })
	:AddColorPicker("ColorPicker1", { Default = Color3.new(1, 0, 0) })
	:AddKeyPicker("KeyPicker", { Default = "X", SyncToggleState = true, Mode = "Toggle" })
Toggles.MyToggle:OnChanged(function() print(Toggles.MyToggle.Value) end)
```

Supported: `CreateWindow`, `AddTab`, `AddKeyTab`, `AddLeftGroupbox`/`AddRightGroupbox`/`AddGroupbox`, `AddLeftTabbox`/`AddRightTabbox`, `UpdateWarningBox`, `AddToggle`, `AddCheckbox`, `AddButton` (with sub buttons and `DoubleClick`), `AddLabel` (with pickers), `AddDivider`, `AddSlider`, `AddInput`, `AddDropdown` (`Multi`, `Searchable`, `SpecialType`, `DisabledValues`, `FormatDisplayValue`, `AllowNull`), `AddColorPicker`, `AddKeyPicker`, `Toggles`/`Options`, `OnChanged`, `OnClick`, `GetState`, `SetValue`, `SetValueRGB`, `Notify`, `OnUnload`/`Unload`, `SetNotifySide`, `SetDPIScale`, `KeybindFrame`, `KeybindMenu:SetVisibilityControl`, `ToggleKeybind`, `ForceCheckbox`, `AddDraggableLabel`, `SetCornerRadius`.

Not included: the `SaveManager` and `ThemeManager` add-ons (use `ExportConfig`/`LoadConfig` and `SetTheme`), the custom cursor and video/image elements.

---

## Behaviour notes

- The library makes **no sounds**. A click sound you hear comes from the game itself.
- The window scales itself down to fit small screens. A floating toggle button appears on touch devices.
- Everything is cleaned up by `RebornUI:Unload()`; the demo also resets the lighting through `OnUnload`.
- Values set with `SetValue` fire callbacks just like user input. Pass `true` as the second argument where supported to skip them.
- Changing `RebornUI.ForceCheckbox` affects toggles created afterwards.
