Set WshShell = CreateObject("WScript.Shell")
Set FSO = CreateObject("Scripting.FileSystemObject")

' Get current directory
currentDir = FSO.GetParentFolderName(WScript.ScriptFullName)
launchScript = currentDir & "\LAUNCH.bat"

' Run batch script with visible window
WshShell.Run """" & launchScript & """", 1, False
