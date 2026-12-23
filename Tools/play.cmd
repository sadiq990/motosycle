@echo off
rem Runs the game. "play.cmd edit" opens the project in the Godot editor.
setlocal
set "GODOT=%~dp0godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
  echo Godot not found at "%GODOT%". See Docs\TECH_STACK.md.
  exit /b 1
)
if not exist "%~dp0..\GameProject\.godot" "%GODOT%" --headless --path "%~dp0..\GameProject" --import
if /i "%~1"=="edit" (
  start "" "%GODOT%" --editor --path "%~dp0..\GameProject"
) else (
  start "" "%GODOT%" --path "%~dp0..\GameProject"
)
