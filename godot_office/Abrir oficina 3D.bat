@echo off
setlocal
set "APP=%~dp0..\release\Pixel Agents.exe"
if exist "%APP%" (
    start "PIXEL AGENTS" "%APP%"
    exit /b
)
set "APPDATA=%~dp0.user\Roaming"
set "LOCALAPPDATA=%~dp0.user\Local"
start "PIXEL AGENTS · EDITOR" "%~dp0tools\Godot_v4.7.2-stable_win64.exe" --path "%~dp0"
endlocal
