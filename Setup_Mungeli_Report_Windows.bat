@echo off
chcp 65001 >nul
title Mungeli Master Report - Windows Laptop Setup
color 0A
echo.
echo  ================================================================
echo    MUNGELI MASTER REPORT - WINDOWS LAPTOP INSTALLER (v91)
echo  ================================================================
echo.

if not exist "%~dp0index.html" (
  color 0C
  echo  [ERROR] index.html file is missing!
  echo.
  echo  Please FIRST right-click the ZIP file and select "Extract All...",
  echo  then open the extracted folder and double-click:
  echo    Setup_Mungeli_Report_Windows.bat
  echo.
  pause
  exit /b 1
)

echo  Installing Mungeli Master Report on this laptop...
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install_Mungeli_Report.ps1" -SourceDir "%~dp0"
if errorlevel 1 (
  color 0C
  echo.
  echo  [ERROR] Setup could not finish. Please check the message above.
  pause
  exit /b 1
)

echo.
pause
exit /b 0
