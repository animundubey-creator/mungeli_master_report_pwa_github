Set fso = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")

appDir = fso.GetParentFolderName(WScript.ScriptFullName)
htmlPath = appDir & "\index.html"
fileUrl = "file:///" & Replace(htmlPath, "\", "/")
profileDir = shell.ExpandEnvironmentStrings("%LOCALAPPDATA%") & "\MungeliMasterReport\AppProfile"

chromePaths = Array( _
  shell.ExpandEnvironmentStrings("%ProgramFiles%") & "\Google\Chrome\Application\chrome.exe", _
  shell.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\Google\Chrome\Application\chrome.exe", _
  shell.ExpandEnvironmentStrings("%LOCALAPPDATA%") & "\Google\Chrome\Application\chrome.exe" _
)

edgePaths = Array( _
  shell.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\Microsoft\Edge\Application\msedge.exe", _
  shell.ExpandEnvironmentStrings("%ProgramFiles%") & "\Microsoft\Edge\Application\msedge.exe" _
)

browserExe = ""
For Each p In chromePaths
  If fso.FileExists(p) Then
    browserExe = p
    Exit For
  End If
Next

If browserExe = "" Then
  For Each p In edgePaths
    If fso.FileExists(p) Then
      browserExe = p
      Exit For
    End If
  Next
End If

If browserExe <> "" Then
  cmd = """" & browserExe & """ --app=""" & fileUrl & """ --user-data-dir=""" & profileDir & """ --window-size=1280,840"
  shell.Run cmd, 1, False
Else
  shell.Run """" & htmlPath & """", 1, False
End If
