Set WshShell = CreateObject("WScript.Shell")

' Kill all Python processes (backend)
WshShell.Run "powershell -WindowStyle Hidden -Command ""Get-Process | Where-Object {$_.ProcessName -eq 'python' -or $_.ProcessName -eq 'pythonw'} | Stop-Process -Force""", 0, True

' Kill all Node processes (frontend)
WshShell.Run "powershell -WindowStyle Hidden -Command ""Get-Process | Where-Object {$_.ProcessName -eq 'node'} | Stop-Process -Force""", 0, True

' Show completion message
MsgBox "AI Mermaid Diagram Generator Stopped!" & vbCrLf & vbCrLf & _
       "All servers have been terminated.", vbInformation, "Stopped Successfully"
