# RebornUI Documentation (v2.5)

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
  - [Layouts: columns or list](#layouts-columns-or-list)
- [Home page and favourites](#home-page-and-favourites)
- [Tabs and sub-tabs](#tabs-and-sub-tabs)
  - [Sidebar headings and folding](#sidebar-headings-and-folding)
- [Groupboxes (sections)](#groupboxes-sections)
- [Tabboxes](#tabboxes)
- [Elements](#elements)
  - [Indexes, Toggles and Options](#indexes-toggles-and-options)
  - [Common element API](#common-element-api)
  - [Toggle and Checkbox](#toggle-and-checkbox)
  - [Nested settings](#nested-settings)
  - [KeyPicker / Keybind](#keypicker--keybind)
  - [ColorPicker](#colorpicker)
  - [Slider](#slider)
  - [Dropdown](#dropdown)
  - [Button](#button)
  - [Input / Textbox](#input--textbox)
  - [Label](#label)
  - [Paragraph](#paragraph)
  - [Divider](#divider)
  - [Progress bar](#progress-bar)
  - [Stages](#stages)
  - [Stats](#stats)
  - [Range slider](#range-slider)
  - [Segmented picker](#segmented-picker)
  - [Image](#image)
  - [Viewport (3D preview)](#viewport-3d-preview)
  - [KeyBox](#keybox)
- [Command palette](#command-palette)
- [Right-click menu](#right-click-menu)
- [Undo and redo](#undo-and-redo)
- [Notifications](#notifications)
- [Dialogs](#dialogs)
- [Loading screen](#loading-screen)
- [Watermark](#watermark)
- [Keyboard and gamepad control](#keyboard-and-gamepad-control)
- [Keybind list](#keybind-list)
- [Configs](#configs)
- [Theming](#theming)
- [Look and feel](#look-and-feel)
  - [Spacing](#spacing)
  - [Low effects mode](#low-effects-mode)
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
| `RebornUI.Version` | Library version (`"2.5.0"`). |
| `RebornUI.Toggles` | `[idx] = toggle or checkbox` |
| `RebornUI.Options` | `[idx] = every other element with an index` (sliders, dropdowns, inputs, colour pickers, key pickers) |
| `RebornUI.Labels`, `RebornUI.Buttons` | Labels and buttons that were given an index. |
| `RebornUI.Flags` | `[idx] = current value` of every indexed element (plain values). |
| `RebornUI.Theme` | The current theme colours. Change them with `SetTheme`. |
| `RebornUI.IconSheet` | Image id of the icon sheet, `"rbxassetid://137121423191169"` by default (see [Icons](#icons)). |
| `RebornUI.ForceCheckbox` | `true` (default) = `AddToggle` draws checkboxes. Set it to `false` before creating toggles to get switches. |
| `RebornUI.ToggleKeybind` | Set to a key picker (`Options.MenuKeybind`) to make it the menu key for every window. |
| `RebornUI.KeybindFrame` | The keybind list frame. Set `.Visible` to show or hide it. |
| `RebornUI.KeybindMenu:SetVisibilityControl(bool)` | `true` = the keybind list hides and shows together with the window. |
| `RebornUI.NotifySide` | `"Right"` (default) or `"Left"`. |
| `RebornUI.CornerRadius` | Default window corner radius (12). |
| `RebornUI.ShadowTransparency` | Window shadow strength, `0.78` by default (1 = no shadow). Set it before `CreateWindow`. |
| `RebornUI.FontFamily` | Font family used for new instances (Builder Sans). |
| `RebornUI.Unloaded` | `true` after `Unload()`. |
| `RebornUI.Navigation` | `true` (default) = arrow keys and the gamepad can drive the menu. Change it with `SetNavigation`. |
| `RebornUI.ContextMenus` | `true` (default) = right-clicking an element opens its [menu](#right-click-menu). |
| `RebornUI.MaxNotifications` | How many notifications show at once before the rest fold into "+N more" (4). |
| `RebornUI.Themes` / `RebornUI.ThemeOrder` / `RebornUI.ThemeName` | Built-in themes, their order, and the one last applied. See [Theming](#theming). |
| `RebornUI.Layout` | Default layout for new windows: `"Columns"` (default) or `"List"`. See [Layouts](#layouts-columns-or-list). |
| `RebornUI.Gradients` | `true` (default) = two-tone accent gradients (blue into indigo with the default accent). Change it with `SetGradients`. See [Look and feel](#look-and-feel). |
| `RebornUI.Effects` / `RebornUI.SnowAmount` | The seasonal effects that are on, and how much snow falls (1). Change them with `SetEffects` / `SetSnow`. |
| `RebornUI.Density` | `"Comfortable"` (default) or `"Compact"`. Change it with `SetDensity`. See [Spacing](#spacing). |
| `RebornUI.LowEffects` | `true` = no snow, glow or animations (default `false`). Change it with `SetLowEffects`. See [Low effects mode](#low-effects-mode). |
| `RebornUI.UndoEnabled` | `true` (default) = Ctrl+Z and Ctrl+Y [undo and redo](#undo-and-redo) changes. |
| `RebornUI.Glow` | `true` (default) = soft accent glows. Change it with `SetGlow`. |
| `RebornUI.AnimatedBorder` | `true` (default) = slow shimmer around the window border. Change it with `SetAnimatedBorder`. |
| `RebornUI.UppercaseHeaders` | `true` = small uppercase groupbox titles (default `false`). Set it before you create groupboxes. |
| `RebornUI.CollapsibleGroupboxes` | `true` = every groupbox folds when you click its header (default `false`; see [Groupboxes](#groupboxes-sections)). |
| `RebornUI.StaggerAnimations` | `true` (default) = groupboxes fade in one after another when a page opens. |
| `RebornUI.ColorPresets` | The preset swatches in colour pickers: up to 9 hex strings or `Color3`s. |
| `RebornUI.ClipboardFunction` | A function that copies text, used by the colour picker's copy button, e.g. `setclipboard` if your environment has one. Default `nil`. |
| `RebornUI.MonoFontFamily` | Font for slider and progress numbers (Roboto Mono), so digits keep the same width. |
| `RebornUI.Watermark` | The current watermark, or `nil`. |
| `RebornUI:CreateWindow(options)` | Creates a window. See [Window](#window). |
| `RebornUI:Notify(options)` / `RebornUI:Notify(text, seconds)` | Shows a notification on the newest window. |
| `RebornUI:SetNotifySide("Left" \| "Right")` | Moves notifications. |
| `RebornUI:SetDPIScale(percent)` | Scales every window, `100` = normal. |
| `RebornUI:SetTheme(table)` | Changes theme colours with a tween. |
| `RebornUI:SetAccent(Color3)` | Shortcut for `SetTheme({ Accent = color })`. |
| `RebornUI:ApplyTheme(name)` | Applies a built-in or registered theme. |
| `RebornUI:RegisterTheme(name, table)` / `GetThemes()` | Adds your own theme / lists theme names. |
| `RebornUI:AddThemeSettings(tabOrGroupbox, options)` | A ready-made theme groupbox. See [Theming](#theming). |
| `RebornUI:AddConfigManager(tabOrGroupbox, options)` | A ready-made config groupbox. See [Configs](#configs). |
| `RebornUI:AddWatermark(options)` / `SetWatermark(text)` / `SetWatermarkVisibility(bool)` | See [Watermark](#watermark). |
| `RebornUI:CreateLoader(options)` | See [Loading screen](#loading-screen). |
| `RebornUI:Dialog(options)` / `RebornUI:Confirm(options)` | See [Dialogs](#dialogs). |
| `RebornUI:SetNavigation(bool)` | Turns keyboard and gamepad control on or off. |
| `RebornUI:SetEffects({ Snow, SnowCap, Lights, ClickBurst })` | Turns seasonal effects on or off; keys you leave out stay as they are. See [Christmas theme](#christmas-theme). |
| `RebornUI:SetSnow(bool, amount?)` | Falling snow on or off. `amount`: 1 = normal, up to 3. |
| `RebornUI:SetGradients(bool)` / `SetGlow(bool)` / `SetAnimatedBorder(bool)` | Turn the [look](#look-and-feel) effects on or off while the menu is running. |
| `RebornUI:SetDensity("Comfortable" \| "Compact")` | Changes the [spacing](#spacing) of every window. |
| `RebornUI:SetLowEffects(bool)` | One switch for weak PCs and phones. See [Low effects mode](#low-effects-mode). |
| `RebornUI:Undo()` / `Redo()` / `ClearUndo()` | See [Undo and redo](#undo-and-redo). |
| `RebornUI:SetFavorite(idx, bool)` / `IsFavorite(idx)` / `GetFavorites()` / `SetFavorites(list)` | See [Home page and favourites](#home-page-and-favourites). |
| `RebornUI:GetFlag(idx)` / `RebornUI:SetFlag(idx, value)` | Read or set an element by index. |
| `RebornUI:GetConfig()` / `ExportConfig()` / `LoadConfig(data)` | See [Configs](#configs). |
| `RebornUI:AddDraggableLabel(text)` | A small draggable text label. Returns `{ SetText, SetVisible }`. For a styled one with FPS and ping, use [`AddWatermark`](#watermark). |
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
	Size = Vector2.new(800, 530),        -- or UDim2.fromOffset(...)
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
	LoadingScreen = nil,       -- true or { Duration, Steps, Subtitle } = splash first (see Loading screen)
	Navigation = true,         -- false = no keyboard / gamepad control for this window
	GamepadToggleKey = Enum.KeyCode.ButtonL3, -- false = no gamepad button
	SidebarCollapsed = false,  -- true = start with the sidebar folded to icons
	CollapseButton = true,     -- false = hide the fold button at the left of the top bar
	SidebarTree = false,       -- true = also list sub-tabs under their tab in the sidebar
	SidebarDots = true,        -- a dot on tabs that have something switched on
	TopTabs = true,            -- sub-tabs in the top bar; false = a row under the page title
	StatusBar = true,          -- bar along the bottom: menu key, time, game name, FPS and ping
	StatusText = nil,          -- text in the middle of the status bar (default: the game's name)
	NotificationBell = true,   -- bell with a history of notifications
	AnimatedBorder = true,     -- false = no shimmer around this window's border
	CommandPalette = true,     -- false = no Ctrl+K palette (and no "Ctrl K" hint in the search box)
	Layout = "Columns",        -- or "List": one column of full-width rows (see below)
})
```

If you leave out both `Title` and `TitleAccent` you get **reborn**<b>cheats</b>, with "cheats" in the accent gradient. Passing only `Title = "My Hub"` shows exactly that, the way Obsidian does.

| Method | Description |
| --- | --- |
| `Window:AddTab(name, icon)` / `AddTab({ Name, Icon, Section, Pinned, OnDot })` | Adds a sidebar tab. `Section` starts a sidebar heading; `Pinned = "Bottom"` puts the tab at the bottom of the sidebar (see [below](#sidebar-headings-and-folding)). |
| `Window:AddHomeTab(options)` | A page with favourites, what is on, keybinds and configs. See [Home page](#home-page-and-favourites). |
| `Window:AddSidebarSection(text)` (alias `AddTabSection`) | A small heading between tabs in the sidebar. |
| `Window:SetSidebarCollapsed(bool)` / `ToggleSidebar()` | Folds the sidebar to icons only, or opens it again. `.SidebarCollapsed` is the current state. |
| `Window:SetStatus(text)` | Changes the text in the middle of the status bar. |
| `Window:ToggleNotificationHistory()` / `ClearNotificationHistory()` | Opens or closes the list behind the bell / empties it. `.NotificationHistory` holds the entries, newest first. |
| `Window:OpenPalette(query?)` / `ClosePalette()` / `TogglePalette()` | The [command palette](#command-palette). |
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
| `Window:Dialog(options)` / `Window:Confirm(options)` | A dialog on this window. See [Dialogs](#dialogs). |
| `Window.Loader` | The loading screen while it is showing (only with `LoadingScreen`). |
| `Window:Destroy()` / `Window:Unload()` | Removes this window only. |

Controls: drag the top bar or the logo area to move, drag the grip in the bottom-right corner to resize, **Ctrl+F** focuses the search box. Search filters the groupboxes and elements of the open tab; press **Enter** in it to search every tab in the [command palette](#command-palette) instead. **Ctrl+K**, or clicking the small **Ctrl K** hint at the right of the search box, opens the palette straight away.

The top bar shows the open tab's sub-tabs, which scroll sideways when they don't all fit. A tab without sub-tabs shows its icon, title and a small breadcrumb instead (`reborncheats › Character`); click the window title in it to open the first tab. With `TopTabs = false` every tab shows the title and breadcrumb, with its sub-tabs in a row underneath.

The status bar along the bottom shows the menu key, the time, the game's name, and FPS and ping. Change the middle text with `StatusText` or `Window:SetStatus(text)`, or hide the bar with `StatusBar = false`.

### Layouts: columns or list

```lua
local Window = RebornUI:CreateWindow({ Title = "reborn", TitleAccent = "cheats", Layout = "List" })
```

| Layout | What it looks like |
| --- | --- |
| `"Columns"` (default) | Groupboxes sit in two columns (`AddLeftGroupbox` / `AddRightGroupbox`). Fits the most settings on screen. |
| `"List"` | Every groupbox is full width, one under another in the order you add them. Settings are rows with thin lines between them and controls on the right. Segmented pickers sit next to their label. Roomier and easy to scan, especially with [descriptions](#common-element-api). |

The same script works in both: in the list layout `AddLeftGroupbox` and `AddRightGroupbox` both add to the single column, so you can switch layouts by changing one option. Set `RebornUI.Layout = "List"` to make it the default for every window.

---

## Home page and favourites

```lua
Window:AddHomeTab({                       -- add it first, so the menu opens on it
	Name = "Home",
	Icon = "house",
	Section = nil,                          -- sidebar heading, like AddTab
	Favorites = { "Speed", "AutoFarm" },    -- starting favourites (indexes), until the player picks their own
	Storage = nil,                          -- where favourites are saved (see below)
})
```

The page has four groupboxes that keep themselves up to date:

- **Favourites**: working copies of the player's starred settings. A copy and the real setting always show the same value, and changing either one changes both.
- **On now**: every main toggle that is on. Click a row to jump to it, press the power icon to turn it off, or use **Turn everything off**. Nested settings and pinned tabs (such as Settings) are left out.
- **Keybinds**: every key that is set, lit while it is active.
- **Configs**: click a saved config to load it. It only shows if the script uses [`AddConfigManager`](#config-manager).

To add a favourite, right-click a setting (long-press on touch) and pick **Add to favourites**. The setting needs an index. Toggles, sliders, range sliders, dropdowns, segmented pickers, inputs, colour pickers and key pickers can be favourites.

In code: `RebornUI:SetFavorite("Speed", true)`, `IsFavorite("Speed")`, `GetFavorites()` and `SetFavorites({ "Speed", "AutoFarm" })`.

Favourites are saved in the same `Storage` as configs, under the reserved name `.favorites`, and not inside the configs themselves, so loading someone else's config keeps your own favourites. Without a `Storage` they last until the player leaves, like configs.

`AddHomeTab` returns the tab, so you can add groupboxes of your own to it.

---

## Tabs and sub-tabs

```lua
local Combat = Window:AddTab("Combat", "crosshair")
local Aim = Combat:AddSubTab("Aim", "target")   -- optional
local Misc = Combat:AddSubTab("Misc", "wrench")
```

| Method | Description |
| --- | --- |
| `Tab:AddSubTab(name, icon)` | Adds a sub-tab. It appears in the top bar while its tab is open (and in the sidebar too with `SidebarTree = true`). |
| `Tab:Select()` / `SubTab:Select()` | Opens it. |
| `Tab:UpdateWarningBox({ Visible, Title, Text, IsNormal })` | Box above the groupboxes. `IsNormal = true` uses the accent colour instead of yellow. Also on sub-tabs. |
| `Tab:AddLeftGroupbox`, `AddRightGroupbox`, `AddGroupbox`, `AddSection` | See below. Work on tabs and sub-tabs. |
| `Tab:AddLeftTabbox`, `AddRightTabbox`, `AddTabbox` | See [Tabboxes](#tabboxes). |

### Sidebar headings and folding

A small dot in the accent colour marks every tab that has a toggle switched on. A nested toggle only counts while the toggles above it are on too. Pinned tabs have no dot unless you pass `OnDot = true`; `OnDot = false` hides it for one tab, and `SidebarDots = false` in `CreateWindow` for all of them.

The selected tab has an accent icon, a rounded pill and a small accent bar on its left. The sidebar shows only the tabs themselves, as categories: click one, then pick its sub-tabs in the top bar.

With `SidebarTree = true` in `CreateWindow`, sub-tabs are also listed in the sidebar: a tab with sub-tabs has an arrow, opening the tab lists them under it, and clicking the open tab again folds the list.

Group tabs under small headings with `Section`, or add a heading yourself:

```lua
local Combat = Window:AddTab({ Name = "Combat", Icon = "crosshair", Section = "Main" })
local Visuals = Window:AddTab({ Name = "Visuals", Icon = "eye", Section = "Main" })   -- same heading, none added
local Settings = Window:AddTab({ Name = "Settings", Icon = "settings", Section = "Menu" })

Window:AddSidebarSection("Extra")   -- or add one by hand; returns { Frame, Label, SetText }
```

**Pinned tabs.** `Pinned = "Bottom"` (or `Pinned = true`) puts a tab at the bottom of the sidebar, just above the user card, apart from the main list. Use it for Settings:

```lua
local Settings = Window:AddTab({ Name = "Settings", Icon = "settings", Pinned = "Bottom" })
```

Pinned tabs ignore `Section` and keep their place while the tab list scrolls.

The menu button at the left of the top bar folds the sidebar down to the icons. Hover an icon to see the tab's name. In code: `Window:SetSidebarCollapsed(true)`, `Window:ToggleSidebar()`, or `SidebarCollapsed = true` in `CreateWindow`.

---

## Groupboxes (sections)

```lua
local Box = Tab:AddLeftGroupbox("Movement", "footprints")
local Box2 = Tab:AddRightGroupbox({ Name = "Camera", IconName = "camera", Description = "Optional second line" })
local Box3 = Tab:AddSection({ Name = "Auto side" })        -- alternates left/right
local Box4 = Tab:AddGroupbox({ Name = "Pinned", Side = "Right" })
```

`AddSection` and `AddGroupbox` are the same thing. Options: `Name` (or `Title`), `Side` (`"Left"`/`"Right"`), `Icon` (or `IconName`), `Description`, `Collapsible`, `Collapsed`.

The icon and title sit at the top of the groupbox's card. Set `RebornUI.UppercaseHeaders = true` before creating groupboxes for small capital titles.

**Folding.** `Collapsible = true` adds an arrow to the title; clicking the title folds the card down to it. `Collapsed = true` starts it folded (and makes it collapsible). `RebornUI.CollapsibleGroupboxes = true` makes every groupbox collapsible.

```lua
local Extra = Tab:AddRightGroupbox({ Name = "Advanced", Icon = "layers", Collapsible = true, Collapsed = true })
```

| Method | Description |
| --- | --- |
| `Groupbox:SetName(text)` | Changes the header. |
| `Groupbox:SetCollapsed(bool)` | Folds or opens a collapsible groupbox. `.Collapsed` is the current state. |
| `Groupbox:SetDescription(text)` | Changes the description (only if it was created with one). |
| `Groupbox:EndMaster()` | Elements added after this no longer belong to the [`Master` toggle](#nested-settings). |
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
| `:SetDescription(text)` | Changes the grey line under the label (only on elements created with a `Description`). |
| `:SetVisible(bool)` | Hides or shows the element. |
| `:SetDisabled(bool)` | Greys it out and blocks input. |
| `:Destroy()` | Removes it (and its id). |

Common options: `Callback` (also `Func`), `Default`, `Tooltip`, `DisabledTooltip` (shown while disabled), `Disabled`, `Visible`, `Risky` (label drawn in red), `Description`.

**Help icons.** `Help = "..."` puts a small **?** right after the label; hovering it shows the text. It works on the same elements as `Description`, plus progress bars.

**Descriptions.** `Description = "..."` adds a short grey line under the label. It works on toggles, checkboxes, sliders, range sliders, dropdowns, inputs, segmented pickers, and standalone key pickers and colour pickers. A description that's too long ends in "…" and shows in full when you hover the element (unless it has its own `Tooltip`).

```lua
Box:AddToggle("AutoReel", {
	Text = "Auto Reel",
	Description = "Reels in as soon as a fish bites",
})
```

Callbacks run in their own thread, and errors are printed with `warn` instead of breaking the UI.

Every element that has a value (toggles, sliders, range sliders, dropdowns, segmented pickers, inputs, colour pickers and key pickers) also takes `ContextMenu = false` to turn off its [right-click menu](#right-click-menu).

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

- `AddToggle` and `AddCheckbox` both draw a checkbox on the right of the row. For switches, set `RebornUI.ForceCheckbox = false` before creating toggles, or `Checkbox = false` on a single `AddToggle`.
- `:SetValue(bool)`, `:Toggle()`.
- Add-ons sit on the right of the row and **return the toggle**, so they chain:

```lua
Box:AddToggle("ESP", { Text = "ESP" })
	:AddColorPicker("ESPColor", { Default = Color3.new(1, 0, 0) })
	:AddKeyPicker("ESPKey", { Default = "Z", SyncToggleState = true, Mode = "Toggle", Text = "ESP" })
```

- `toggle:AddKeyPicker(idx, options)`: a key picker. With `SyncToggleState = true` the key flips the toggle (`Toggle` mode) or holds it on (`Hold` mode).
- `toggle:AddKeybind(idx, options)`: the same, but `SyncToggleState` defaults to `true`.
- `toggle:AddColorPicker(idx, options)`: a colour swatch; the picker opens as a floating card next to it.

### Nested settings

`toggle:AddGroup()` returns a group nested under the toggle. It takes every `Add...` element, and a toggle inside it can have its own group.

```lua
local Cast = Box:AddToggle("AutoCast", { Text = "Auto Cast" }):AddGroup()
Cast:AddDropdown("CastMethod", { Text = "Cast Method", Help = "How the rod is thrown", Values = { "Perfect", "Instant" }, Default = 1 })
Cast:AddSlider("CastPower", { Text = "Cast Power", Min = 0, Max = 100, Default = 100, Suffix = "%" })
```

- The group opens when the toggle turns on and folds when it turns off. The arrow left of the toggle opens or folds it at any time.
- `AddGroup({ Auto = false })` leaves folding to the arrow only (it starts open). `AddGroup({ Expanded = true })` sets how it starts.
- `Group:SetExpanded(bool)`; `.Expanded` is the current state. `toggle.Group` is the group.
- **A main toggle for a whole groupbox.** With `Master = true`, everything you add to the groupbox after the toggle goes into its group, so a feature that is off takes up one row:

```lua
local Aim = Tab:AddLeftGroupbox("Silent Aim", "crosshair")
Aim:AddToggle("SilentAim", { Text = "Enabled", Master = true })
Aim:AddSlider("HitChance", { Text = "Hit Chance", Min = 0, Max = 100, Default = 100 })  -- folds with SilentAim
Aim:AddToggle("WallCheck", { Text = "Wall Check" })                                     -- so does this
Aim:EndMaster()                                                                         -- optional: back to the groupbox
Aim:AddButton({ Text = "Reset" })                                                       -- always visible
```

- Add key and colour pickers to the toggle **before** `:AddGroup()`, since that returns the group. Nested settings keep their values and still work while folded; check the toggle in your own code.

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
- The picker opens as a floating card beside the swatch (above it when there's no room below). Click anywhere else to close it.
- It has a saturation/value square, a hue bar, an optional alpha bar, a hex box, a row of preset swatches (`RebornUI.ColorPresets`) and a row of recently used colours (shared by every picker; a colour is added when you close a picker after changing it).
- The **copy** button next to the hex box uses `RebornUI.ClipboardFunction` if you set one (for example `RebornUI.ClipboardFunction = setclipboard`). Without one it selects the hex text so **Ctrl+C** copies it. Either way, **Paste value** in another picker's [right-click menu](#right-click-menu) pastes the colour.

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
	Ticks = nil,        -- true = a dot per step (10 dots past 20 steps), or a number of segments, e.g. 4
	ValueBubble = true, -- false = no value bubble above the knob while dragging
	FormatDisplayValue = function(slider, value) return value .. "!" end,
	Callback = function(value) end,
})
```

- Drag the bar, or click the number and type a value (it lights up when the mouse is over the slider). While you drag, a small bubble above the knob shows the value.
- Numbers use a fixed-width font (`RebornUI.MonoFontFamily`), so they don't jitter as they change.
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

- The list opens as a floating card over the page, with a shadow, so it doesn't push the elements below it down. It opens upwards when there's no room below, follows the box when you scroll, and closes when you click anywhere else or scroll the box out of view.
- **Multi**: `.Value` is a set: `{ Head = true, Torso = true }`. `Default` can be a list `{ "Head" }`, a set or an index. Use `:GetActiveValues()` for a list. The box shows each selected value as a small tag, with **+N** for the ones that don't fit.
- **Dictionary values**: `Values = { head = "Head", torso = "Torso" }` stores the key and shows the label.
- **Players / Teams**: `SpecialType = "Player"` (with `ExcludeLocalPlayer = true` to leave yourself out) or `SpecialType = "Team"` fills and updates the list automatically.
- `:SetValue(value)`, `:SetValues(list)` (keeps the selection if it still exists), `:Refresh(list, keepSelection)`, `:AddValues(list)`, `:SetDisabledValues(list)`, `:SetOpen(bool)`.

### Button

```lua
local Button = Box:AddButton({
	Text = "Teleport",
	Func = function() end,     -- alias: Callback
	DoubleClick = false,       -- true = needs a second click ("Are you sure?")
	Confirm = nil,             -- true or { Title, Content, ConfirmText, CancelText, Risky } = confirm dialog first
	Style = "Primary",         -- filled with the accent gradient (optional)
	Tooltip = "...",
	Risky = false,
	Disabled = false,
})

Box:AddButton("Unload", function() RebornUI:Unload() end)   -- short form

Button:AddButton({ Text = "Sub button", Func = function() end })   -- sits next to it
```

`Button:AddButton(...)` returns the new sub button. `:Fire()` runs the callback in code (it skips the confirm dialog).

Buttons lift a little off a soft shadow when hovered and press down when clicked.

With `Confirm`, clicking shows a [confirm dialog](#dialogs) and runs `Func` only if the player confirms. A `Risky` button gets a red confirm button.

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

### Progress bar

```lua
local Bar = Box:AddProgressBar("Farm", {
	Text = "Autofarm",         -- leave out for a bar with no title row
	Default = 0,
	Max = 100,
	Suffix = nil,              -- nil = show a percentage; " xp" = show "1240 xp"
	ShowValue = true,
	Color = "Accent",          -- any theme key or a Color3
	Animated = true,           -- light sweep across the fill
	FormatDisplayValue = function(bar, value, max) return value .. "/" .. max end,
	Callback = function(value) end,
})
Bar:SetValue(40)
Bar:Increment(5)
Bar:SetMax(200)
Bar:SetColor("Success")
```

Progress bars aren't saved in configs.

### Stages

Shows where a multi-step task is: finished stages are ticked, the current one is ringed, the rest are numbered.

```lua
local Stage = Box:AddStages("FishStage", {
	Text = "Stage",            -- leave out for no title row
	Icon = "activity",         -- any Lucide icon name
	Stages = { "Ready", "Cast", "Lure", "Reel", "Caught" },
	Default = 1,               -- a number or a name
	Callback = function(index) end,
})
Stage:SetValue("Reel")         -- or SetValue(4); alias SetStage
Stage:Next()
Stage:Complete()               -- ticks every stage
Stage:Reset()                  -- back to the first
```

- `.Value` is the current stage's number: `0` = not started, one more than the number of stages = all done. `:GetStage()` returns its name.
- `:SetStages(list)` replaces the stages. Three to five short names fit best. Stages aren't saved in configs.

### Stats

A grid of small name / value cards.

```lua
local Stats = Box:AddStats({
	Columns = 3,
	Stats = {
		{ Name = "Cash", Value = 3030, Accent = true },     -- value in the accent colour
		{ Name = "Level", Value = 9 },
		{ Name = "Rarity", Value = "Common", Color = "Success" },  -- a theme key or a Color3
	},
})
Stats:Set("Cash", 3100)
Stats:SetValue({ Cash = 3200, Level = 10 })   -- several at once
Stats:AddStat({ Name = "Streak", Value = 4 })
```

`Set` with a new name adds a card. `.Value` is a table of the current values. Stats aren't saved in configs.

### Range slider

A slider with two handles that picks a minimum and a maximum.

```lua
Box:AddRangeSlider("Distance", {
	Text = "Target distance",
	Min = 0,
	Max = 1000,
	Default = { 50, 400 },     -- or { Min = 50, Max = 400 }
	Rounding = 0,              -- or Increment = 5
	MinGap = 25,               -- smallest allowed distance between the handles
	Prefix = "",
	Suffix = " studs",
	Compact = false,
	Ticks = nil,               -- same as Slider
	ValueBubble = true,        -- bubble over the handle being dragged
	FormatDisplayValue = function(slider, low, high) return low .. " to " .. high end,
	Callback = function(value) print(value.Min, value.Max) end,
})
```

- `.Value` is `{ Min = number, Max = number }`.
- Drag anywhere on the bar: the nearer handle moves. Or click the numbers and type both, e.g. `10 to 50` or `10-50`.
- `:SetValue({ 10, 90 })`, `:SetMin(n)`, `:SetMax(n)`.

### Segmented picker

A row of buttons where one is selected. Quicker than a dropdown when there are only a few choices.

```lua
Box:AddSegmented("Mode", {
	Text = "Aim mode",         -- leave out for just the buttons
	Values = { "Legit", "Semi", "Rage" },
	Default = "Legit",         -- or an index (1)
	Inline = nil,              -- true = buttons on the right of the label; default: true in the List layout
	Description = nil,         -- grey line under the label
	Callback = function(value) end,
})
```

Inline buttons are as wide as their text, so keep inline pickers to a few short choices. Without `Text` the buttons always fill the row.

`.Value` is the selected string. `:SetValue("Rage")` or `:SetValue(3)`, `:SetValues(list)`.

### Image

```lua
Box:AddImage({
	Image = 1234567890,        -- id, "rbxassetid://...", "rbxthumb://..." or a Lucide icon name
	Height = 140,
	ScaleType = "Fit",         -- "Fit", "Crop", "Stretch" or an Enum.ScaleType
	Title = nil,               -- text above the image
	Caption = nil,             -- small text below it
	Color = nil,               -- tint (icons use the accent colour by default)
	Transparency = 0,
	Background = true,         -- false = no box behind the image
})
```

`:SetImage(source)`, `:SetHeight(px)`, `:SetColor(Color3)`, `:SetTransparency(n)`, `:SetCaption(text)`.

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

## Command palette

Press **Ctrl+K** (or Enter in the top-bar search box) to open a search over the whole window: every tab, sub-tab and element, wherever it is.

- Type to filter. Names that start with what you typed come first, then names that contain it, then matches on the path (`Combat › Aim Assist › FOV Circle`), then letters in order ("inf jmp" finds "Infinite Jump").
- Each result shows its icon, its path and a live value on the right (On/Off, the slider value, the selected option).
- **Up / Down** (or Tab) moves, **Enter** opens, **Esc** or a click outside closes. On a gamepad: D-pad, A and B.
- Opening a result switches to its tab and sub-tab, opens its tabbox tab or folded groupbox, scrolls it into view and flashes a ring around it.

```lua
Window:OpenPalette()          -- or OpenPalette("speed") to start with a search
Window:ClosePalette()
Window:TogglePalette()
```

Turn it off with `CommandPalette = false` in `CreateWindow`. Labels, paragraphs, dividers and images aren't listed.

---

## Right-click menu

Right-click (or long-press on touch) a toggle, slider, range slider, dropdown, segmented picker, input, colour picker or key picker:

- **Add to favourites** / **Remove from favourites** (with a [Home page](#home-page-and-favourites), for elements with an index).
- **Reset to default** sets it back to its `Default`.
- **Copy value** / **Paste value** copies a value to another element of the same kind. Paste only shows up when the copied value fits.
- **Add keybind** / **Change keybind** / **Clear keybind** (toggles only) binds a key to the toggle from inside the menu. If the toggle has an index, the new key picker is `Options["<idx>_Keybind"]` and is saved in configs.

Turn it off for one element with `ContextMenu = false`, or everywhere with `RebornUI.ContextMenus = false`.

---

## Undo and redo

While the menu is open, **Ctrl+Z** takes back the last change and **Ctrl+Y** (or **Ctrl+Shift+Z**) brings it back. A small notification says what changed. The last 60 steps are kept.

- One click, drag or key press is one step, together with everything it changed. Loading a config or picking a theme goes back in one go.
- Undoing sets the value again, so callbacks run.
- Changes your script makes on its own are left out.
- In a text box, Ctrl+Z undoes typing as usual.
- While the menu is open, Ctrl+Z and Ctrl+Y don't trigger keybinds set to Z or Y.

In code: `RebornUI:Undo()` and `RebornUI:Redo()` (they return `false` when there is nothing left) and `RebornUI:ClearUndo()`. Turn it off with `RebornUI.UndoEnabled = false`, or for one element with `Undo = false`.

---

## Notifications

```lua
RebornUI:Notify({
	Title = "Saved",
	Content = "Your config was saved.",   -- alias: Description, Text
	Duration = 4,                          -- alias: Time
	Type = "Success",                      -- "Info" | "Success" | "Warning" | "Error"
	Icon = nil,                            -- any Lucide name; defaults to one per Type
	History = true,                        -- false = not listed behind the bell
})
RebornUI:Notify("Short message", 3)
```

Each notification has an icon in a tile tinted with its type colour (info, check, warning triangle or error octagon). A thin line along the bottom edge runs down until it closes. Closed notifications stay in the list behind the **bell** in the top bar (the last 40); its badge counts the ones since you last opened it. Click a notification to close it early. The call returns `{ Close = fn }`.

More options:

```lua
RebornUI:Notify({
	Title = "Friend request",
	Content = "Builderman wants to join your party.",
	Duration = 8,
	Persist = false,           -- true (or Duration = 0) = stays until closed
	Buttons = {
		{ Text = "Accept", Callback = function() end },   -- first button is filled by default
		{ Text = "Ignore", KeepOpen = false },             -- Style = "Primary" fills it
	},
})
```

- Clicking a button runs its `Callback`, then closes the notification (unless `KeepOpen = true`).
- Only `RebornUI.MaxNotifications` (4) show at once. Older ones fold away: up to two faint cards peek out behind the oldest one still shown, and a **+N more** pill sits above the stack. Click the pill to show them all, or press **Clear all**.

---

## Dialogs

A centred box over the window that dims everything behind it.

```lua
RebornUI:Confirm({
	Title = "Unload the script?",
	Content = "Every feature turns off.",     -- rich text works
	ConfirmText = "Unload",                    -- default "Confirm"
	CancelText = "Cancel",
	Risky = true,                              -- red confirm button and warning icon
	Callback = function(confirmed) end,        -- true or false
})

RebornUI:Dialog({
	Title = "Pick a team",
	Content = "Any number of buttons.",
	Type = "Info",             -- "Info" | "Success" | "Warning" | "Error" (sets the icon colour)
	Icon = "users",            -- any Lucide icon name
	Width = 360,
	Dismissible = true,        -- false = clicking outside or pressing B doesn't close it
	Buttons = {
		{ Text = "Red", Value = "Red" },
		{ Text = "Blue", Value = "Blue", Style = "Primary" },   -- "Primary" | "Danger" | nil
	},
	Callback = function(value) end,            -- the button's Value (or its Text); nil if dismissed
})
```

Both return `{ Close = fn }`. `Window:Dialog` and `Window:Confirm` do the same on a specific window. Buttons can also confirm first: see `Confirm` under [Button](#button).

---

## Loading screen

The quickest way is the `LoadingScreen` window option. The window opens once the bar is full:

```lua
local Window = RebornUI:CreateWindow({
	Title = "reborn",
	TitleAccent = "cheats",
	LoadingScreen = {
		Duration = 1.6,                        -- seconds
		Steps = { "Loading interface", "Loading icons", "Applying settings", "Ready" },
		Subtitle = "Loading, please wait",
		Dim = 0.5,                             -- backdrop darkness, 1 = none
	},
})
```

`LoadingScreen = true` uses the defaults. To drive it yourself, make the loader first:

```lua
local Loader = RebornUI:CreateLoader({ Title = "reborn", TitleAccent = "cheats", Subtitle = "Getting things ready" })
Loader:SetProgress(0.3, "Fetching data")
-- ... your loading code ...
Loader:SetProgress(0.8, "Building menu")
Loader:Finish(function()
	-- runs after the loader fades out
end)
```

Also `Loader:SetStatus(text)`, `Loader:SetSubtitle(text)`, `Loader:Run(steps, duration, callback)` and `Loader:Destroy()`.

---

## Watermark

A small bar that stays on screen while the menu is closed. It shows the title, FPS, ping and the time. Drag it to move it.

```lua
local Watermark = RebornUI:AddWatermark({
	Title = "reborn",          -- defaults to the window title
	TitleAccent = "cheats",
	ShowFPS = true,
	ShowPing = true,
	ShowTime = true,
	ShowUser = false,
	Position = UDim2.fromOffset(18, 18),
	Draggable = true,
})
Watermark:SetVisible(false)
Watermark:SetText("custom text")   -- replaces the automatic text; SetText(nil) brings it back
Watermark:SetTitle("my", "hub")
Watermark:Destroy()
```

Obsidian-style calls work too: `RebornUI:SetWatermarkVisibility(true)` and `RebornUI:SetWatermark("text")`.

---

## Keyboard and gamepad control

While the menu is open:

| Keyboard | Gamepad | Does |
| --- | --- | --- |
| Up / Down | D-pad up / down | Move between elements (starts navigation) |
| Left / Right (Shift = bigger steps) | D-pad left / right | Change sliders, dropdowns and segmented pickers |
| Enter | A | Flip a toggle, press a button, open a dropdown or colour picker, focus an input, listen for a key |
| Backspace | B | Close an open dropdown, then leave navigation (B again closes the menu) |
| PageUp / PageDown | L1 / R1 | Previous / next tab |
| Shift + PageUp / PageDown | L2 / R2 | Previous / next sub-tab |
| | L3 | Open or close the menu (`GamepadToggleKey`) |

- A ring in the accent colour shows the focused element, and the page scrolls to keep it visible.
- In an open dropdown, Up/Down moves through the list and Enter picks.
- On a range slider, Enter switches handles.
- Dialogs work the same way: Left/Right picks a button, Enter presses it.
- Moving the mouse leaves navigation.
- While the menu is open, Up/Down, PageUp/PageDown and the gamepad buttons above don't reach the game: arrow keys won't walk and A won't jump. Left, Right, Enter and Backspace still reach the game until navigation starts.
- Turn it off with `RebornUI:SetNavigation(false)`, or per window with `Navigation = false`.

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

Colours are stored as hex (plus transparency), keys as their name and mode, multi-dropdowns as sets and range sliders as `{ Min, Max }`.

### Config manager

One call builds a whole config groupbox:

```lua
local Configs = RebornUI:AddConfigManager(Tabs.Settings, {   -- a tab, sub-tab or groupbox
	Name = "Configs",
	Side = "Left",
	AutoLoad = true,          -- load the "Load on start" config when the script runs
	Storage = nil,            -- nil = memory (see below)
})
```

It has:

- A name box with **Create** and **Overwrite**, and a list of saved configs with **Load** and **Delete**. Overwrite and Delete ask first.
- **Load on start**, which loads the selected config automatically next time. Press it again to turn it off.
- **Export** and **Import** under "Share". Export puts the config text in the box so the player can copy it with Ctrl+A, Ctrl+C. Import loads whatever is pasted there.

Call it **after** you create your elements, so the autoload can find all of them.

The returned object has `:Save(name, overwrite)`, `:Load(name)`, `:Delete(name)`, `:List()`, `:Refresh()`, `:SetAutoload(name or nil)` and `:LoadAutoload()`.

**Where configs are stored.** LocalScripts can't write files. By default configs live in `shared`, so they survive re-running the script but are lost when the player leaves. To keep them, pass a `Storage` table with four functions (they may yield):

```lua
-- example: a DataStore behind a RemoteFunction (the server Script is yours to write)
local Remote = game.ReplicatedStorage:WaitForChild("ConfigRemote")
RebornUI:AddConfigManager(Tabs.Settings, {
	Storage = {
		List = function() return Remote:InvokeServer("List") end,              -- { "name", ... }
		Read = function(name) return Remote:InvokeServer("Read", name) end,    -- string or nil
		Write = function(name, data) Remote:InvokeServer("Write", name, data) end,
		Delete = function(name) Remote:InvokeServer("Delete", name) end,
	},
})
```

The manager stores the autoload choice under the reserved name `.autoload`. `List` may return it; names starting with a dot are hidden. The [Home page](#home-page-and-favourites) keeps favourites under `.favorites`.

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
| `Accent2` | Second colour of the accent gradients. Optional: left out, it is worked out from `Accent` with the hue shifted a little (blue runs into indigo). For a single-hue gradient, set it to a lighter shade of your accent. Setting a new `Accent` without `Accent2` clears it. |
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

### Built-in themes

`Default`, `Luxe`, `Midnight`, `Ocean`, `Rose`, `Emerald`, `Mono`, `Light` and `Christmas`.

**Luxe** is near-black with a champagne-gold accent (and a gold `Accent2`), with dark knobs on gold.

```lua
RebornUI:ApplyTheme("Midnight")
print(RebornUI.ThemeName)        -- "Midnight"
print(RebornUI:GetThemes())      -- { "Default", "Midnight", ... }

RebornUI:RegisterTheme("Sunset", {   -- keys you leave out come from Default
	Accent = Color3.fromRGB(251, 146, 60),
	Background = Color3.fromRGB(20, 12, 10),
})
```

### Christmas theme

```lua
RebornUI:ApplyTheme("Christmas")   -- before or after CreateWindow
RebornUI:ApplyTheme("Default")     -- back to normal; the effects stop too
```

Deep red with a candy-red accent, plus four effects:

| Effect | What it does |
| --- | --- |
| `Snow` | Snowflakes fall across the screen behind the menu, with a few faint ones between the groupboxes. They start when the menu opens and fade out when it closes. |
| `SnowCap` | Snow slowly builds up along the top edge of the window while it is open. |
| `Lights` | Small coloured bulbs along the top edge that twinkle in turn. |
| `ClickBurst` | A few snowflakes fly out from the pointer when you click in the menu. |

The window border also gets red, white, green and gold, turning slowly.

```lua
RebornUI:SetEffects({ Lights = false })      -- one effect off
RebornUI:SetSnow(true, 1.5)                  -- more snow
RebornUI:SetSnow(true)                       -- snow works with every theme
```

`ApplyTheme` sets the effects to the ones the theme has, so call `SetEffects` after it. Touch devices without a keyboard get half as many flakes.

Your own themes can use the same keys:

```lua
RebornUI:RegisterTheme("Winter", {
	Accent = Color3.fromRGB(125, 200, 255),
	Effects = { Snow = true, SnowCap = true },
	BorderColors = { Color3.new(1, 1, 1), Color3.fromRGB(125, 200, 255), Color3.new(1, 1, 1) }, -- first = last for a smooth loop
})
```

### Theme settings in one call

```lua
RebornUI:AddThemeSettings(Tabs.Settings, {   -- a tab, sub-tab or groupbox
	Name = "Theme",
	Side = "Right",
	FlagPrefix = "Reborn_Theme_",            -- indexes of the elements it creates
	Keys = { { "Accent", "Accent colour" }, { "Background", "Background" } }, -- which colours get pickers
})
```

It adds a theme dropdown, colour pickers (accent, background, groupboxes, elements and text by default), a corner radius slider, switches for falling snow, the festive extras and [low effects mode](#low-effects-mode), a [spacing](#spacing) picker, and a **Reset theme** button. Its elements have indexes, so the theme is saved in configs. The preset loads first, then your custom colours on top.

---

## Look and feel

These are on by default. Turn each one off with its field (before creating the window) or its method (any time):

| Effect | What it does | Off |
| --- | --- | --- |
| Accent gradients | Active toggles and checkboxes, slider and progress fills, primary buttons, segmented pickers, finished stages and the "cheats" title use a two-tone gradient from `Accent` to `Accent2` (blue into indigo by default). | `RebornUI:SetGradients(false)` (flat accent) |
| Glow | A soft rounded accent halo that follows the shape of switched-on toggles and checkboxes, and the keyboard focus ring. | `RebornUI:SetGlow(false)` |
| Border shimmer | A faint accent light travels slowly around the window outline. | `RebornUI:SetAnimatedBorder(false)`, or `AnimatedBorder = false` per window |
| Staggered pages | Groupboxes fade in one after another when you switch tab or sub-tab. | `RebornUI.StaggerAnimations = false` |

Other touches that are always on: toggle knobs spring across with a small overshoot, buttons lift on hover, groupboxes have a flat fill with a faint light line along the top edge and a border that brightens under the mouse, and slider and progress numbers use a fixed-width font. Slider fills are toned down until you hover or drag them, so the bright accent colour stands for things that are on.

### Spacing

```lua
RebornUI:SetDensity("Compact")       -- or "Comfortable" (default)
```

Compact puts rows and groupboxes closer together. It works at any time and on every window. `AddThemeSettings` includes a **Spacing** picker, so players can choose for themselves.

### Low effects mode

```lua
RebornUI:SetLowEffects(true)
```

For weaker PCs and phones: turns off snow and the other seasonal effects, glows, the border shimmer, ripples, the light on progress bars and all animations. Your separate effect settings are kept and come back when you turn it off. `AddThemeSettings` includes a switch for it.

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

Supported: `CreateWindow`, `AddTab`, `AddKeyTab`, `AddLeftGroupbox`/`AddRightGroupbox`/`AddGroupbox`, `AddLeftTabbox`/`AddRightTabbox`, `UpdateWarningBox`, `AddToggle`, `AddCheckbox`, `AddButton` (with sub buttons and `DoubleClick`), `AddLabel` (with pickers), `AddDivider`, `AddSlider`, `AddInput`, `AddDropdown` (`Multi`, `Searchable`, `SpecialType`, `DisabledValues`, `FormatDisplayValue`, `AllowNull`), `AddColorPicker`, `AddKeyPicker`, `Toggles`/`Options`, `OnChanged`, `OnClick`, `GetState`, `SetValue`, `SetValueRGB`, `Notify`, `OnUnload`/`Unload`, `SetNotifySide`, `SetDPIScale`, `KeybindFrame`, `KeybindMenu:SetVisibilityControl`, `ToggleKeybind`, `ForceCheckbox`, `AddDraggableLabel`, `SetCornerRadius`, `SetWatermark`, `SetWatermarkVisibility`.

Instead of the `SaveManager` and `ThemeManager` add-ons, use `RebornUI:AddConfigManager(tab)` and `RebornUI:AddThemeSettings(tab)`. Not included: the custom cursor and the video element. Images are supported through `AddImage`.

---

## Behaviour notes

- The library makes **no sounds**. A click sound you hear comes from the game itself.
- The window scales itself down to fit small screens. A floating toggle button appears on touch devices.
- Everything is cleaned up by `RebornUI:Unload()`; the demo also resets the lighting through `OnUnload`.
- Values set with `SetValue` fire callbacks just like user input. Pass `true` as the second argument where supported to skip them.
- Changing `RebornUI.ForceCheckbox` affects toggles created afterwards.
- `RebornUI:Unload()` also removes the watermark and any open dialog.
- Only one floating card (dropdown list, colour picker, right-click menu, key mode menu) is open at a time. Opening another, clicking outside it, or closing the window closes it.
