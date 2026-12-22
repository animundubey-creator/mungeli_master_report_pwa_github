$ErrorActionPreference = 'SilentlyContinue'
$AppDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Port = 47891
$BaseUrl = "http://127.0.0.1:$Port/"
$AppUrl = $BaseUrl + "index.html"
$ProfileDir = Join-Path $AppDir "AppProfile"

function Find-BrowserExe {
  $candidates = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
  )
  foreach ($p in $candidates) {
    if ($p -and (Test-Path $p)) { return $p }
  }
  return $null
}

function Test-ServerAlive {
  try {
    $req = [System.Net.WebRequest]::Create($BaseUrl + "ping")
    $req.Timeout = 400
    $resp = $req.GetResponse()
    $resp.Close()
    return $true
  } catch {
    return $false
  }
}

$BrowserExe = Find-BrowserExe

# If local server is already running, simply open the app window and exit
if (Test-ServerAlive) {
  if ($BrowserExe) {
    Start-Process -FilePath $BrowserExe -ArgumentList "--app=$AppUrl", "--user-data-dir=`"$ProfileDir`"", "--window-size=1320,860"
  } else {
    Start-Process $AppUrl
  }
  exit 0
}

# Start lightweight local HTTP server using .NET HttpListener (no external dependencies)
$Listener = $null
$ServerStarted = $false
try {
  $Listener = New-Object System.Net.HttpListener
  $Listener.Prefixes.Add($BaseUrl)
  $Listener.Start()
  $ServerStarted = $true
} catch {
  $ServerStarted = $false
}

if (-not $ServerStarted) {
  # Fallback: launch index.html directly in standalone app window
  $FileUrl = "file:///" + ((Join-Path $AppDir "index.html") -replace '\\', '/')
  if ($BrowserExe) {
    Start-Process -FilePath $BrowserExe -ArgumentList "--app=$FileUrl", "--user-data-dir=`"$ProfileDir`"", "--window-size=1320,860"
  } else {
    Start-Process (Join-Path $AppDir "index.html")
  }
  exit 0
}

# Open the standalone desktop window
$AppProc = $null
if ($BrowserExe) {
  $AppProc = Start-Process -FilePath $BrowserExe -ArgumentList "--app=$AppUrl", "--user-data-dir=`"$ProfileDir`"", "--window-size=1320,860" -PassThru
} else {
  Start-Process $AppUrl
}

$MimeTypes = @{
  '.html' = 'text/html; charset=utf-8'
  '.js'   = 'application/javascript; charset=utf-8'
  '.json' = 'application/manifest+json; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.ico'  = 'image/x-icon'
  '.svg'  = 'image/svg+xml'
}

$IdleSince = [DateTime]::Now
try {
  while ($Listener.IsListening) {
    $ctxTask = $Listener.GetContextAsync()
    while (-not $ctxTask.AsyncWaitHandle.WaitOne(1000)) {
      # Auto-stop server if app window has been closed and idle for > 20 seconds
      if ($AppProc -and $AppProc.HasExited) {
        if (([DateTime]::Now - $IdleSince).TotalSeconds -gt 20) {
          break
        }
      } else {
        $IdleSince = [DateTime]::Now
      }
    }
    if (-not $ctxTask.IsCompleted) { break }

    $ctx = $ctxTask.Result
    $IdleSince = [DateTime]::Now
    $reqPath = $ctx.Request.Url.AbsolutePath.TrimStart('/')
    if ($reqPath -eq 'ping') {
      $buf = [System.Text.Encoding]::UTF8.GetBytes('ok')
      $ctx.Response.ContentType = 'text/plain'
      $ctx.Response.StatusCode = 200
      $ctx.Response.OutputStream.Write($buf, 0, $buf.Length)
      $ctx.Response.Close()
      continue
    }
    if ([string]::IsNullOrEmpty($reqPath)) { $reqPath = 'index.html' }
    $filePath = Join-Path $AppDir ($reqPath -replace '/', '\')
    if (Test-Path $filePath -PathType Leaf) {
      $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
      $ctx.Response.ContentType = if ($MimeTypes.ContainsKey($ext)) { $MimeTypes[$ext] } else { 'application/octet-stream' }
      $ctx.Response.StatusCode = 200
      $bytes = [System.IO.File]::ReadAllBytes($filePath)
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $ctx.Response.StatusCode = 404
    }
    $ctx.Response.Close()
  }
} finally {
  if ($Listener) {
    try { $Listener.Stop(); $Listener.Close() } catch {}
  }
}
