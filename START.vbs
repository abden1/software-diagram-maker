Set WshShell = CreateObject("WScript.Shell")

' Get the current directory
currentDir = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)

' Kill any existing processes on ports 5555 and 3333
WshShell.Run "powershell -WindowStyle Hidden -Command ""Get-Process | Where-Object {$_.ProcessName -eq 'python'} | Stop-Process -Force""", 0, True
WshShell.Run "powershell -WindowStyle Hidden -Command ""Get-Process | Where-Object {$_.ProcessName -eq 'node'} | Stop-Process -Force""", 0, True

' Wait a bit for processes to close
WScript.Sleep 2000

' Start Backend (hidden)
WshShell.Run "cmd /c cd """ & currentDir & "\backend"" && pythonw app.py", 0, False

' Wait for backend to load (30 seconds)
WScript.Sleep 30000

' Start Frontend (hidden)
WshShell.Run "cmd /c cd """ & currentDir & "\frontend"" && start /B npm run dev", 0, False

' Wait for frontend to start (5 seconds)
WScript.Sleep 5000

' Open browser
WshShell.Run "http://localhost:3333", 1, False

' Show completion message
MsgBox "AI Mermaid Diagram Generator Started!" & vbCrLf & vbCrLf & _
       "Backend: http://localhost:5555" & vbCrLf & _
       "Frontend: http://localhost:3333" & vbCrLf & vbCrLf & _
       "The servers are running in the background." & vbCrLf & _
       "Close this message to continue.", vbInformation, "Started Successfully"
