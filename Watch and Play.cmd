@echo off
setlocal
cd /d "%~dp0" || exit /b 1
title Echoes of Vaeloth - Watch and Play
echo This runs new code from MichaelStoikopoulos/EchoesOfVaeloth main.
echo Keep this window open only while you trust everyone with push access.
echo Close the game to check for the next update. Close this window to stop.
where git.exe >nul 2>nul
if errorlevel 1 (
    for /d %%D in ("%LOCALAPPDATA%\GitHubDesktop\app-*") do (
        if exist "%%D\resources\app\git\cmd\git.exe" set "PATH=%%D\resources\app\git\cmd;%PATH%"
    )
)
where git.exe >nul 2>nul
if errorlevel 1 (
    echo Git not found. Install Git for Windows and try again.
    pause
    exit /b 1
)
if not defined GODOT_EXE (
    for /f "delims=" %%G in ('where godot.exe 2^>nul') do if not defined GODOT_EXE set "GODOT_EXE=%%G"
)
if not defined GODOT_EXE (
    echo Select your Godot 4.8 Standard executable.
    for /f "delims=" %%G in ('powershell.exe -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $p = New-Object System.Windows.Forms.OpenFileDialog; $p.Title = 'Select Godot 4.8 Standard'; $p.Filter = 'Godot executable (*.exe)|*.exe'; if ($p.ShowDialog() -eq 'OK') { $p.FileName }"') do set "GODOT_EXE=%%G"
)
if not defined GODOT_EXE exit /b 0
if not exist "%GODOT_EXE%" (
    echo Cannot find GODOT_EXE. Check its path.
    pause
    exit /b 1
)
(
    "%GODOT_EXE%" --headless --path . --script tools/watch.gd
    if errorlevel 1 pause
    exit /b
)
