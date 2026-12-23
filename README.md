<p align="center"><img src="assets/logo.svg" alt="reborncheats" width="520"></p>

<p align="center"><b>RebornUI</b>: a modern, animated UI library for Roblox written in Luau.</p>

---

RebornUI gives you a clean dark interface with a sidebar, sub-tabs and two-column groupboxes. It has rounded corners, smooth tweens, two-tone accent gradients with a soft glow, and an accent colour that you can change while the game is running. It runs from a plain **LocalScript**.

You can write menus in its own style or in the **Obsidian / Linoria style** (`AddLeftGroupbox`, `AddToggle("Idx", {...})`, `Toggles`/`Options`, `:OnChanged`), so most Obsidian scripts work as they are.

## Features

- **Window**: a sidebar of categories with section headings, which folds down to icons. The open category's sub-tabs sit in the top bar, search (Ctrl+F), a notification bell with history, a status bar (menu key, time, game, FPS and ping), a folder button, a user card with the player's avatar, drag-to-move, a resize grip, a slow border shimmer and a fade + scale open animation.
- **Home page**: favourite settings, everything that is on, keybinds and quick config loading in one place. Right-click a setting to star it.
- **Command palette** (Ctrl+K): search every tab and element in the window and jump straight to it.
- **Two layouts**: two columns of groupboxes (default), or `Layout = "List"` for one column of full-width rows with dividers. Settings can have a grey description line, segmented pickers can sit inline, and tabs like Settings can be pinned to the bottom of the sidebar.
- **Tabs → Sub-tabs → Groupboxes / Tabboxes**: two columns, with optional icons, descriptions, a warning box and collapsible groupboxes. Settings can nest under a toggle, so a feature that is off folds down to one row. A dot in the sidebar marks categories with something switched on. Groupboxes fade in one after another when a page opens.
- **Elements**: Toggle (checkbox or switch) with chained colour pickers and key pickers, Slider (drag it or type the number, value bubble, optional tick marks), floating Dropdown (single, multi with tags, searchable, player/team lists), Range slider (two handles), Segmented picker, Progress bar, Stages (step tracker), Stats (value cards), Button (with sub buttons, double-click or dialog confirm), KeyPicker (Toggle/Hold/Always/Press modes), ColorPicker (floating card with presets, recent colours and a copy button, optional transparency), Input, Label, Paragraph, Divider, Image and a 3D character Viewport.
- **Notifications** in four styles, each with an icon and a timer line, on the left or right. They can have buttons, and extra ones stack behind the oldest card with a "+N more" pill.
- **Dialogs**: confirm and custom dialogs over the window, plus a confirm option on buttons.
- **Undo and redo**: Ctrl+Z takes back the last change, even a whole config or theme.
- **Right-click menu** on elements: add to favourites, reset to default, copy / paste a value, add a keybind to a toggle.
- **Keyboard and gamepad control**: arrow keys or the D-pad move through the menu, Enter / A uses an element, PageUp/PageDown or L1/R1 switch tabs.
- **Loading screen**: an animated splash with a progress bar before the menu opens.
- **Watermark**: a draggable bar with the title, FPS, ping and time.
- **Keybind list** panel showing which binds are active.
- **Tooltips**, disabled tooltips and "risky" (red) elements.
- **Configs**: export every element with an id as JSON and load it back, or add a whole config manager (save, load, delete, load on start, import / export) with one call.
- **Live theming**: 9 built-in themes (Default, Luxe black and gold, Midnight, Ocean, Rose, Emerald, Mono, Light, Christmas), a ready-made theme settings groupbox, and `RebornUI:SetTheme({...})` recolours everything with a tween. Gradients, glow and the border shimmer can each be turned off.
- **Comfortable or compact spacing**, and a **low effects mode** that turns off snow, glow and animations for weaker PCs and phones.
- **Christmas theme**: `RebornUI:ApplyTheme("Christmas")` adds falling snow while the menu is open, snow building up on the window, twinkling string lights, a festive border and a little burst of snowflakes when you click. Each effect can be turned off, or used with any other theme.
- **Icons**: 252 [Lucide](https://lucide.dev) icons by name (`"crosshair"`, `"eye"`, `"settings"`, ...), ready to use.
- **Mobile**: a floating toggle button on touch devices, and the window scales down to fit small screens.

## Quick start

### Option A: one LocalScript (easiest)

1. Copy all of [`example.lua`](example.lua).
2. In Roblox Studio, add a **LocalScript** to **StarterPlayer → StarterPlayerScripts**.
3. Paste the code into it and press Play. Press **RightShift** to open or close the menu.

`example.lua` has the whole library built in, so nothing else is needed.

### Option B: a ModuleScript (for your own scripts)

1. Add a **ModuleScript** named `RebornUI` to **ReplicatedStorage** and paste [`src/RebornUI.lua`](src/RebornUI.lua) into it.
2. Add a LocalScript to **StarterPlayerScripts**:

```lua
local RebornUI = require(game:GetService("ReplicatedStorage"):WaitForChild("RebornUI"))
local Toggles, Options = RebornUI.Toggles, RebornUI.Options

local Window = RebornUI:CreateWindow({ Footer = "My Game" })  -- title defaults to reborncheats

local Main = Window:AddTab("Main", "user")
local Box = Main:AddLeftGroupbox("General", "settings")

Box:AddToggle("Enabled", {
	Text = "Enabled",
	Callback = function(value)
		print("Enabled:", value)
	end,
}):AddKeyPicker("EnabledKey", { Default = "E", SyncToggleState = true, Mode = "Toggle" })

Box:AddSlider("Speed", { Text = "Speed", Min = 0, Max = 100, Default = 16 })

print(Toggles.Enabled.Value, Options.Speed.Value)
```

See [`examples/module_usage.client.lua`](examples/module_usage.client.lua) for the RebornUI-style version.

## Icons

Icons work out of the box: the icon sheet ([`assets/icons.png`](assets/icons.png)) is already uploaded to Roblox and set as the default (`rbxassetid://137121423191169`). Pass a Lucide name such as `"crosshair"`, `"eye"` or `"settings"` wherever an icon is accepted.

To use your own upload instead, set `RebornUI.IconSheet = "rbxassetid://YOUR_ID"` before `CreateWindow`. Details are in the [documentation](docs/DOCUMENTATION.md#icons).

## Documentation

The full API reference, with every option, method and theme key, is in **[docs/DOCUMENTATION.md](docs/DOCUMENTATION.md)**. It also has a section on [coming from Obsidian](docs/DOCUMENTATION.md#coming-from-obsidian).

## Repository layout

| Path | What it is |
| --- | --- |
| `src/RebornUI.lua` | The library (ModuleScript source) |
| `examples/demo.lua` | The demo menu, without the library |
| `example.lua` | **Generated**: library + demo in one LocalScript |
| `examples/module_usage.client.lua` | Minimal example using `require` |
| `docs/DOCUMENTATION.md` | Full documentation |
| `assets/icons.png` | Icon sheet to upload to Roblox |
| `build.ps1` | Rebuilds `example.lua` from `src/` and `examples/demo.lua` |

After you edit the library or the demo, rebuild the single-file example:

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1
```

## Credits

Icons: [Lucide](https://lucide.dev), ISC licence ([`assets/LICENSE-lucide.txt`](assets/LICENSE-lucide.txt)).
