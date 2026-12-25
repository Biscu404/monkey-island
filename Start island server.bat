@echo off
title Beyond the Reef server - keep this window open
rem Runs the island on this PC. Friends reach it through the playit tunnel (playit must be running too).
rem The island only exists while this window is open. Close it to stop. It saves every 20 seconds.
echo.
echo  BEYOND THE REEF SERVER
echo  Keep this window open while people play. The island runs only while it is open.
echo  Make sure playit is running too (it shows in the system tray).
echo.
"%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe" --headless --path "%~dp0." -- --server --save user://island-server.save
echo.
echo  The server stopped. Press any key to close.
pause >nul
