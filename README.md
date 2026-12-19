<p align="center"><img src="assets/logo.svg" alt="reborncheats" width="520"></p>

<p align="center"><b>RebornUI</b>: a modern, animated UI library for Roblox written in Luau.</p>

---

RebornUI gives you a clean dark interface with a sidebar, sub-tabs and two-column groupboxes. It has rounded corners, smooth tweens and one accent colour that you can change while the game is running. It runs from a plain **LocalScript**.

You can write menus in its own style or in the **Obsidian / Linoria style** (`AddLeftGroupbox`, `AddToggle("Idx", {...})`, `Toggles`/`Options`, `:OnChanged`), so most Obsidian scripts work as they are.

## Features

- **Window**: sidebar tabs with icons and a sliding highlight, a page title, search (Ctrl+F) and a folder button. It also has a user card with the player's avatar, drag-to-move, a resize grip and a fade + scale open animation.
- **Tabs → Sub-tabs → Groupboxes / Tabboxes**: two columns, with optional icons, descriptions and a warning box.
- **Elements**: Toggle (switch) and Checkbox with chained colour pickers and key pickers, Slider, Dropdown (single, multi, searchable, player/team lists), Button (with sub buttons and double-click confirm), KeyPicker (Toggle/Hold/Always/Press modes), ColorPicker (with optional transparency), Input, Label, Paragraph, Divider and a 3D character Viewport.
- **Notifications** in four styles, each with a progress bar, on the left or right.
- **Keybind list** panel showing which binds are active.
- **Tooltips**, disabled tooltips and "risky" (red) elements.
- **Configs**: export every element with an id as JSON and load it back.
- **Live theming**: `RebornUI:SetAccent(color)` or `RebornUI:SetTheme({...})` recolours everything with a tween.
- **Icons**: 252 [Lucide](https://lucide.dev) icons by name (`"crosshair"`, `"eye"`, `"settings"`, ...) after a one-time upload.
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

Roblox only shows images uploaded to Roblox, so the tab icons need one upload:

1. Upload [`assets/icons.png`](assets/icons.png) (Studio → **Asset Manager → Bulk Import**, or the Creator Dashboard).
2. Copy its **image** id.
3. Add `RebornUI.IconSheet = "rbxassetid://YOUR_ID"` before `CreateWindow`, or send the id to the maintainer to make it the default.

Until then, tabs show a small ring instead of an icon. Details are in the [documentation](docs/DOCUMENTATION.md#icons).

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
