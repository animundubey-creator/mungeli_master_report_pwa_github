param(
  [string]$SourceDir = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$SourceDir = $SourceDir.TrimEnd('\', '"')
$DestDir = Join-Path $env:LOCALAPPDATA 'MungeliMasterReport'

Write-Host "  [1/4] Copying app files to: $DestDir" -ForegroundColor Cyan
if (-not (Test-Path $DestDir)) {
  New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
}

$files = @(
  'index.html',
  'manifest.json',
  'sw.js',
  'icon-192.png',
  'icon-512.png',
  'app.ico',
  'Launch_Mungeli_App.ps1',
  'Launch_Mungeli_App.vbs',
  'Uninstall_Mungeli_Report_Windows.bat',
  'README.md'
)

foreach ($fn in $files) {
  $srcFile = Join-Path $SourceDir $fn
  if (Test-Path $srcFile) {
    Copy-Item -Path $srcFile -Destination (Join-Path $DestDir $fn) -Force
  }
}

Write-Host "  [2/4] Creating Desktop & Start Menu shortcuts..." -ForegroundColor Cyan
$ws = New-Object -ComObject WScript.Shell
$desktopDir = [Environment]::GetFolderPath('Desktop')
$startMenuDir = [Environment]::GetFolderPath('Programs')
$launcherPs1 = Join-Path $DestDir 'Launch_Mungeli_App.ps1'
$iconPath = Join-Path $DestDir 'app.ico'
$shortcutArgs = '-WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File "' + $launcherPs1 + '"'

foreach ($folder in @($desktopDir, $startMenuDir)) {
  $lnkPath = Join-Path $folder 'Mungeli Master Report.lnk'
  $sc = $ws.CreateShortcut($lnkPath)
  $sc.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
  $sc.Arguments = $shortcutArgs
  $sc.WorkingDirectory = $DestDir
  if (Test-Path $iconPath) {
    $sc.IconLocation = "$iconPath,0"
  }
  $sc.Description = 'Mungeli Dhan Uparjan Master Report Software (Offline + Cloud Sync)'
  $sc.Save()
}

Write-Host "  [3/4] Registering in Windows Installed Apps (Add/Remove Programs)..." -ForegroundColor Cyan
$uninstKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\MungeliMasterReport'
if (-not (Test-Path $uninstKey)) {
  New-Item -Path $uninstKey -Force | Out-Null
}
Set-ItemProperty -Path $uninstKey -Name 'DisplayName' -Value 'Mungeli Master Report'
Set-ItemProperty -Path $uninstKey -Name 'DisplayVersion' -Value '1.0.91'
Set-ItemProperty -Path $uninstKey -Name 'Publisher' -Value 'Mungeli District Procurement Tools'
Set-ItemProperty -Path $uninstKey -Name 'InstallLocation' -Value $DestDir
if (Test-Path $iconPath) {
  Set-ItemProperty -Path $uninstKey -Name 'DisplayIcon' -Value $iconPath
}
$uninstBat = Join-Path $DestDir 'Uninstall_Mungeli_Report_Windows.bat'
Set-ItemProperty -Path $uninstKey -Name 'UninstallString' -Value ('cmd.exe /c "' + $uninstBat + '"')
Set-ItemProperty -Path $uninstKey -Name 'NoModify' -Value 1 -Type DWord
Set-ItemProperty -Path $uninstKey -Name 'NoRepair' -Value 1 -Type DWord

Write-Host "  [4/4] Launching Mungeli Master Report..." -ForegroundColor Cyan
Start-Process -FilePath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList $shortcutArgs -WindowStyle Hidden

Write-Host ""
Write-Host "  ================================================================" -ForegroundColor Green
Write-Host "    INSTALLATION COMPLETE!" -ForegroundColor Green
Write-Host "    Desktop icon 'Mungeli Master Report' is ready." -ForegroundColor Green
Write-Host "    You can open it anytime from Desktop or Start Menu." -ForegroundColor Green
Write-Host "  ================================================================" -ForegroundColor Green
