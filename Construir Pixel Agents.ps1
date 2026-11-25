param(
	[string]$OutputPath
)

$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$project = Join-Path $root "godot_office"
$backendResource = Join-Path $project "backend\office.py"
$defaultOutputDir = Join-Path $root "release"
$outputExe = if ([string]::IsNullOrWhiteSpace($OutputPath)) { Join-Path $defaultOutputDir "Pixel Agents.exe" } else { [System.IO.Path]::GetFullPath($OutputPath) }
$outputDir = Split-Path -Parent $outputExe
$godot = Join-Path $project "tools\Godot_v4.7.2-stable_win64_console.exe"

$pythonRoot = Join-Path $env:USERPROFILE "AppData\Local\Programs\Python"
$pythonInstall = Get-ChildItem -LiteralPath $pythonRoot -Directory -Filter "Python*" -ErrorAction SilentlyContinue |
	Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "python.exe") } |
	Select-Object -First 1
if (-not $pythonInstall) {
	throw "No encuentro Python en $pythonRoot. Pixel Agents necesita Python para iniciar su servidor local."
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $backendResource), $outputDir | Out-Null
Copy-Item -LiteralPath (Join-Path $root "office.py") -Destination $backendResource -Force

$env:APPDATA = Join-Path $project ".user\Roaming"
$env:LOCALAPPDATA = Join-Path $project ".user\Local"

& $godot --headless --path $project --export-release "Windows Desktop" $outputExe
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $outputExe)) {
    throw "La exportación no terminó. Revisa los errores de Godot que aparecen arriba."
}

Write-Host "Ejecutable listo: $outputExe"
Write-Host "Abre ese archivo. Ollama y Python deben estar instalados en este PC."
