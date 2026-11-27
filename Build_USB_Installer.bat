@echo off
title StreamGrab IDM - 1-Click USB Portable Setup Builder
cd /d "%~dp0"
echo ============================================================
echo   StreamGrab IDM v4.2 - USB All-in-One Installer Builder
echo   (Bina Python & Bina FFmpeg Error — Har Win 10/11 PC Ke Liye)
echo ============================================================
echo.

python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Is PC par Python install hona zaroori hai sirf EXE build karne ke liye.
    echo Doosre PC par Python ki bilkul zaroorat nahi hogi!
    pause
    exit /b 1
)

echo [1/4] Updating build tools (yt-dlp, pyinstaller, pystray, Pillow)...
python -m pip install --upgrade -r "%~dp0desktop_app\requirements.txt"

echo.
echo [2/4] Ensuring ffmpeg.exe & ffprobe.exe are bundled inside EXE...
set "APP_DIR=%~dp0desktop_app"
if not exist "%APP_DIR%\ffmpeg.exe" (
    echo [INFO] Downloading official FFmpeg Essentials zip for bundling...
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

if not exist "%APP_DIR%\ffmpeg.exe" (
    echo [WARNING] FFmpeg download nahi ho saka — EXE bina FFmpeg ke ban rahi hai.
    set "FF_ARGS="
) else (
    echo [OK] ffmpeg.exe aur ffprobe.exe ready hain — EXE ke andar pack honge!
    set "FF_ARGS=--add-binary ffmpeg.exe;. --add-binary ffprobe.exe;."
)

echo.
echo [3/4] Building standalone StreamGrab_IDM.exe (2-3 minutes lag sakte hain)...
cd /d "%APP_DIR%"
python -m PyInstaller --noconfirm --onefile --windowed ^
  --name "StreamGrab_IDM" ^
  --icon "streamgrab.ico" ^
  --collect-all customtkinter ^
  --add-data "streamgrab.ico;." ^
  --add-data "streamgrab.png;." ^
  %FF_ARGS% ^
  main.py

if not exist "%APP_DIR%\dist\StreamGrab_IDM.exe" (
    echo [ERROR] EXE build fail ho gayi. Upar error check karein.
    pause
    exit /b 1
)

echo.
echo [4/4] Creating ready-to-share USB_Share_StreamGrab_IDM folder...
set "USB_DIR=%~dp0USB_Share_StreamGrab_IDM"
if exist "%USB_DIR%" rmdir /s /q "%USB_DIR%"
mkdir "%USB_DIR%"

copy /y "%APP_DIR%\dist\StreamGrab_IDM.exe" "%USB_DIR%\StreamGrab_IDM.exe" >nul
copy /y "%APP_DIR%\streamgrab.ico" "%USB_DIR%\streamgrab.ico" >nul

(
echo @echo off
echo title StreamGrab IDM - Direct 1-Click Installer
echo cd /d "%%~dp0"
echo set "DEST=%%LOCALAPPDATA%%\StreamGrab_IDM"
echo if not exist "%%DEST%%" mkdir "%%DEST%%"
echo echo Installing StreamGrab IDM ^(No Python / No FFmpeg setup needed^)...
echo taskkill /f /im StreamGrab_IDM.exe ^>nul 2^>^&1
echo copy /y "%%~dp0StreamGrab_IDM.exe" "%%DEST%%\StreamGrab_IDM.exe" ^>nul
echo copy /y "%%~dp0streamgrab.ico" "%%DEST%%\streamgrab.ico" ^>nul
echo powershell -NoProfile -ExecutionPolicy Bypass -Command "$ws = New-Object -ComObject WScript.Shell; $desk = [Environment]::GetFolderPath('Desktop'); $s1 = $ws.CreateShortcut((Join-Path $desk 'StreamGrab IDM.lnk')); $s1.TargetPath = '%%DEST%%\StreamGrab_IDM.exe'; $s1.WorkingDirectory = '%%DEST%%'; $s1.IconLocation = '%%DEST%%\streamgrab.ico'; $s1.Save(); $st = [Environment]::GetFolderPath('Startup'); $s2 = $ws.CreateShortcut((Join-Path $st 'StreamGrab IDM.lnk')); $s2.TargetPath = '%%DEST%%\StreamGrab_IDM.exe'; $s2.Arguments = '--minimized'; $s2.WorkingDirectory = '%%DEST%%'; $s2.IconLocation = '%%DEST%%\streamgrab.ico'; $s2.Save();"
echo start "" "%%DEST%%\StreamGrab_IDM.exe"
echo echo.
echo echo [DONE] StreamGrab IDM install ho gaya! Desktop shortcut ban gaya hai.
echo pause
) > "%USB_DIR%\Install_On_This_PC.bat"

echo.
echo ============================================================
echo   READY! "USB_Share_StreamGrab_IDM" folder ban gaya hai!
echo   Is folder ko USB mein copy karein — kisi bhi Windows 10/11
echo   PC par sirf "Install_On_This_PC.bat" par double-click karein!
echo   (Na Python ki zaroorat, na FFmpeg error!)
echo ============================================================
explorer "%USB_DIR%"
pause
