@echo off
chcp 65001 >nul
title Mungeli Master Report - Windows Setup Installer
color 0A
echo.
echo  ================================================================
echo    MUNGELI DHAN UPARJAN MASTER REPORT - WINDOWS DESKTOP SETUP
echo  ================================================================
echo.
set "SRC=%~dp0"
set "DEST=%LOCALAPPDATA%\MungeliMasterReport"

echo  [1/3] Installing application files to:
echo        %DEST%
if not exist "%DEST%" mkdir "%DEST%"

copy /Y "%SRC%index.html" "%DEST%\index.html" >nul
if exist "%SRC%manifest.json" copy /Y "%SRC%manifest.json" "%DEST%\manifest.json" >nul
if exist "%SRC%sw.js" copy /Y "%SRC%sw.js" "%DEST%\sw.js" >nul
if exist "%SRC%icon-192.png" copy /Y "%SRC%icon-192.png" "%DEST%\icon-192.png" >nul
if exist "%SRC%icon-512.png" copy /Y "%SRC%icon-512.png" "%DEST%\icon-512.png" >nul
if exist "%SRC%app.ico" copy /Y "%SRC%app.ico" "%DEST%\app.ico" >nul
if exist "%SRC%Launch_Mungeli_App.vbs" copy /Y "%SRC%Launch_Mungeli_App.vbs" "%DEST%\Launch_Mungeli_App.vbs" >nul
if exist "%SRC%Uninstall_Mungeli_Report_Windows.bat" copy /Y "%SRC%Uninstall_Mungeli_Report_Windows.bat" "%DEST%\Uninstall_Mungeli_Report_Windows.bat" >nul

echo  [2/3] Creating Desktop and Start Menu shortcuts...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ws = New-Object -ComObject WScript.Shell; " ^
  "$desk = [Environment]::GetFolderPath('Desktop'); " ^
  "$start = [Environment]::GetFolderPath('Programs'); " ^
  "$target = 'wscript.exe'; " ^
  "$args = '\"' + $env:LOCALAPPDATA + '\MungeliMasterReport\Launch_Mungeli_App.vbs\"'; " ^
  "$ico = $env:LOCALAPPDATA + '\MungeliMasterReport\app.ico'; " ^
  "foreach ($dir in @($desk, $start)) { " ^
  "  $sc = $ws.CreateShortcut((Join-Path $dir 'Mungeli Master Report.lnk')); " ^
  "  $sc.TargetPath = $target; " ^
  "  $sc.Arguments = $args; " ^
  "  $sc.WorkingDirectory = ($env:LOCALAPPDATA + '\MungeliMasterReport'); " ^
  "  if (Test-Path $ico) { $sc.IconLocation = $ico + ',0'; } " ^
  "  $sc.Description = 'Mungeli Dhan Uparjan Master Report Software'; " ^
  "  $sc.Save(); " ^
  "}"

echo  [3/3] Launching Mungeli Master Report Desktop App...
start "" wscript.exe "%DEST%\Launch_Mungeli_App.vbs"

echo.
echo  ================================================================
echo    SETUP COMPLETE!
echo    Desktop icon "Mungeli Master Report" has been created.
echo  ================================================================
echo.
timeout /t 4 >nul
exit /b 0
