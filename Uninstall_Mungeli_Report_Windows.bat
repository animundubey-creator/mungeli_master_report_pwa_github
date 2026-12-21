@echo off
chcp 65001 >nul
title Uninstall Mungeli Master Report
echo Removing Desktop and Start Menu shortcuts...
del /Q "%USERPROFILE%\Desktop\Mungeli Master Report.lnk" 2>nul
del /Q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Mungeli Master Report.lnk" 2>nul
echo Removing application folder...
rmdir /S /Q "%LOCALAPPDATA%\MungeliMasterReport" 2>nul
echo Uninstall complete!
pause
