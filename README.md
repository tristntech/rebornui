<p align="center"><img src="assets/logo.svg" alt="reborncheats" width="520"></p>

<p align="center"><b>RebornUI</b>: a modern, animated UI library for Roblox written in Luau.</p>

---

RebornUI gives you a clean dark interface with a sidebar, sub-tabs and two-column sections. It has rounded corners, smooth tweens and one accent colour that you can change while the game is running. It runs from a plain **LocalScript** and needs no image assets.

## Features

- **Window**: sidebar tabs with a sliding highlight, a page title, search (Ctrl+F) and a folder button. It also has a user card with the player's avatar, drag-to-move, a resize grip and a fade + scale open animation.
- **Tabs → Sub-tabs → Sections**: two columns. Sections alternate left and right on their own, or you can pin them with `Side`.
- **Elements**: Toggle (with inline keybinds and colour swatches), Slider (type a value to set it exactly), Dropdown (single or multi), Button (normal or primary, with a ripple), Keybind (toggle or hold mode), ColorPicker (saturation/value square, hue bar, hex box), Input, Label, Paragraph, Divider, and a Viewport that shows a 3D preview of the player's character.
- **Notifications** in four styles (Info, Success, Warning, Error), each with a progress bar.
- **Tooltips** on any element.
- **Flags & configs**: every element with a `Flag` is saved. You can export the config as JSON and load it back.
- **Live theming**: `RebornUI:SetAccent(color)` or `RebornUI:SetTheme({...})` recolours every element with a tween.
- **Mobile**: a floating toggle button appears on touch devices, and the window scales down to fit small screens.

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

local Window = RebornUI:CreateWindow({
	Title = "reborn",
	TitleAccent = "cheats",
	Subtitle = "My Game",
})

local Main = Window:AddTab("Main")
local Section = Main:AddSection("General")

Section:AddToggle({
	Name = "Enabled",
	Flag = "Enabled",
	Callback = function(value)
		print("Enabled:", value)
	end,
})

Section:AddSlider({ Name = "Speed", Min = 0, Max = 100, Default = 16, Flag = "Speed" })
```

See [`examples/module_usage.client.lua`](examples/module_usage.client.lua) for a fuller example.

## Documentation

The full API reference, with every option, method and theme key, is in **[docs/DOCUMENTATION.md](docs/DOCUMENTATION.md)**.

## Repository layout

| Path | What it is |
| --- | --- |
| `src/RebornUI.lua` | The library (ModuleScript source) |
| `examples/demo.lua` | The demo menu, without the library |
| `example.lua` | **Generated**: library + demo in one LocalScript |
| `examples/module_usage.client.lua` | Minimal example using `require` |
| `docs/DOCUMENTATION.md` | Full documentation |
| `build.ps1` | Rebuilds `example.lua` from `src/` and `examples/demo.lua` |

After you edit the library or the demo, rebuild the single-file example:

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1
```
