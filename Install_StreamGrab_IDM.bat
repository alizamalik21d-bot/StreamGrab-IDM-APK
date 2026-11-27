@echo off
title StreamGrab IDM v4.2 - 1-Click Installer
cd /d "%~dp0"
echo ====================================================
echo   StreamGrab IDM v4.2 - 1-Click Windows Setup
echo ====================================================
echo.

python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python is not installed or not in PATH!
    echo Please install Python 3.11+ from https://www.python.org/downloads/
    echo Make sure to tick "Add Python to PATH" during installation.
    pause
    exit /b 1
)

echo [1/4] Installing / Updating engine (yt-dlp, UI, System Tray)...
python -m pip install --upgrade pip >nul 2>&1
python -m pip install --upgrade -r "%~dp0desktop_app\requirements.txt"

echo.
echo [2/4] Checking FFmpeg (works on ALL Windows 10/11 PCs, even without winget)...
set "APP_DIR=%~dp0desktop_app"
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    if not exist "%APP_DIR%\ffmpeg.exe" (
        echo [INFO] Downloading FFmpeg directly into desktop_app folder...
        powershell -NoProfile -ExecutionPolicy Bypass -Command ^
          "$ProgressPreference='SilentlyContinue'; " ^
          "$zip = Join-Path $env:TEMP 'sg_ffmpeg.zip'; " ^
          "$ext = Join-Path $env:TEMP 'sg_ffmpeg_ext'; " ^
          "if (Test-Path $ext) { Remove-Item $ext -Recurse -Force }; " ^
          "Invoke-WebRequest -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile $zip; " ^
          "Expand-Archive -Path $zip -DestinationPath $ext -Force; " ^
          "$ff = Get-ChildItem -Path $ext -Recurse -Filter 'ffmpeg.exe' | Select-Object -First 1; " ^
          "$fp = Get-ChildItem -Path $ext -Recurse -Filter 'ffprobe.exe' | Select-Object -First 1; " ^
          "if ($ff) { Copy-Item $ff.FullName '%APP_DIR%\ffmpeg.exe' -Force }; " ^
          "if ($fp) { Copy-Item $fp.FullName '%APP_DIR%\ffprobe.exe' -Force }; " ^
          "Remove-Item $zip -Force -ErrorAction SilentlyContinue; " ^
          "Remove-Item $ext -Recurse -Force -ErrorAction SilentlyContinue;"
    )
)
if exist "%APP_DIR%\ffmpeg.exe" (
    echo [OK] FFmpeg ready inside desktop_app!
) else (
    echo [OK] FFmpeg ready on system PATH!
)

echo.
echo [3/4] Creating Desktop Shortcut and Windows Auto-Start...
for /f "delims=" %%i in ('where pythonw 2^>nul') do (
    set "PYTHONW=%%i"
    goto :found_pythonw
)
for /f "delims=" %%i in ('where python 2^>nul') do (
    set "PYTHONW=%%i"
    goto :found_pythonw
)
:found_pythonw

set "MAIN_PY=%APP_DIR%\main.py"
set "ICON_PATH=%APP_DIR%\streamgrab.ico"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ws = New-Object -ComObject WScript.Shell; " ^
  "$desk = [Environment]::GetFolderPath('Desktop'); " ^
  "$s1 = $ws.CreateShortcut((Join-Path $desk 'StreamGrab IDM.lnk')); " ^
  "$s1.TargetPath = '%PYTHONW%'; " ^
  "$s1.Arguments = '\"%MAIN_PY%\"'; " ^
  "$s1.WorkingDirectory = '%APP_DIR%'; " ^
  "$s1.IconLocation = '%ICON_PATH%'; " ^
  "$s1.Description = 'StreamGrab IDM v4.2 - Auto 4K Video Downloader'; " ^
  "$s1.Save(); " ^
  "$startup = [Environment]::GetFolderPath('Startup'); " ^
  "$s2 = $ws.CreateShortcut((Join-Path $startup 'StreamGrab IDM.lnk')); " ^
  "$s2.TargetPath = '%PYTHONW%'; " ^
  "$s2.Arguments = '\"%MAIN_PY%\" --minimized'; " ^
  "$s2.WorkingDirectory = '%APP_DIR%'; " ^
  "$s2.IconLocation = '%ICON_PATH%'; " ^
  "$s2.Description = 'StreamGrab IDM Background Service'; " ^
  "$s2.Save();"

echo [OK] Desktop shortcut "StreamGrab IDM" created!
echo [OK] Auto-Start with Windows enabled!

echo.
echo [4/4] Launching StreamGrab IDM now...
start "" "%PYTHONW%" "%MAIN_PY%"

echo.
echo ====================================================
echo   DONE! StreamGrab IDM is installed and running!
echo ====================================================
pause
