@echo off
chcp 65001 >nul
title Uninstall Mungeli Master Report
echo.
echo  Removing Mungeli Master Report shortcuts and installed files...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ws=New-Object -ComObject WScript.Shell; foreach($f in @([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('Programs'))){ $p=Join-Path $f 'Mungeli Master Report.lnk'; if(Test-Path $p){Remove-Item $p -Force} }; Remove-Item -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\MungeliMasterReport' -Recurse -Force -ErrorAction SilentlyContinue"
set "DEST=%LOCALAPPDATA%\MungeliMasterReport"
if exist "%DEST%" (
  echo  Removing folder: %DEST%
  rmdir /S /Q "%DEST%"
)
echo.
echo  Uninstalled successfully!
timeout /t 3 >nul
exit /b 0
