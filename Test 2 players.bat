@echo off
rem Opens two game windows on this PC: you host as Biscu, a second window joins as Buddy.
start "" "%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." -- --host --name Biscu
timeout /t 2 /nobreak >nul
start "" "%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." -- --join 127.0.0.1 --name Buddy
