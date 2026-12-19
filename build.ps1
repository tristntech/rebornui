# Rebuilds example.lua (a single self-contained LocalScript) from
# src/RebornUI.lua + examples/demo.lua.  Run from the repo root:
#   powershell -ExecutionPolicy Bypass -File build.ps1

$root    = Split-Path -Parent $MyInvocation.MyCommand.Path
$library = Get-Content -Raw -Encoding UTF8 (Join-Path $root "src/RebornUI.lua")
$demo    = Get-Content -Raw -Encoding UTF8 (Join-Path $root "examples/demo.lua")

$header = @"
--[[
	reborncheats  -  RebornUI example (single LocalScript)
	https://github.com/tristntech/rebornui

	Put this in a LocalScript inside StarterPlayer > StarterPlayerScripts.
	The library is bundled below so nothing else is needed.

	GENERATED FILE - edit src/RebornUI.lua or examples/demo.lua, then run build.ps1
]]

local RebornUI = (function()

"@

$middle = @"

end)()


"@

$out = $header + $library.TrimEnd() + "`n" + $middle + $demo
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Join-Path $root "example.lua"), $out.Replace("`r`n", "`n"), $utf8NoBom)
Write-Host "example.lua rebuilt"
