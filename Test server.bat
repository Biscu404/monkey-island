@echo off
rem Runs a local island server (port 24600) plus two players that connect to it, like the real setup.
set G=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe
start "Island server" "%G%\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%~dp0." -- --server --port 24600 --save user://test-server.save
timeout /t 2 /nobreak >nul
start "" "%G%\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." -- --connect 127.0.0.1:24600 --name Biscu
start "" "%G%\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." -- --connect 127.0.0.1:24600 --name Buddy
