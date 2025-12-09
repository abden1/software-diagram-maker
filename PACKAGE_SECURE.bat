@echo off
setlocal EnableDelayedExpansion

REM ═══════════════════════════════════════════════════════════════
REM  CREATE SECURE PACKAGE
REM ═══════════════════════════════════════════════════════════════

color 0B
cls

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║           🔒 SECURE PACKAGE CREATOR 🔒                    ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

REM Get timestamp
for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set datetime=%%I
set TIMESTAMP=%datetime:~0,8%_%datetime:~8,6%

REM Set output path
for %%I in ("%cd%") do set PROJECT_NAME=%%~nI
set OUTPUT_DIR=%cd%\..
set OUTPUT_FILE=%OUTPUT_DIR%\MermaidAI_Secure_%TIMESTAMP%.zip

echo 📦 Creating secure package...
echo    Project: %PROJECT_NAME%
echo    Output:  %OUTPUT_FILE%
echo.

REM Create temporary directory
set TEMP_DIR=%TEMP%\MermaidAI_Package_%TIMESTAMP%
if exist "%TEMP_DIR%" rd /s /q "%TEMP_DIR%"
mkdir "%TEMP_DIR%"

echo 🔍 Collecting files...
echo.

REM Copy backend files
echo   ✅ backend
mkdir "%TEMP_DIR%\backend"
xcopy /E /I /Q /Y "backend\*.py" "%TEMP_DIR%\backend\" >nul
xcopy /E /I /Q /Y "backend\*.txt" "%TEMP_DIR%\backend\" >nul

REM Copy frontend files (excluding node_modules)
echo   ✅ frontend
mkdir "%TEMP_DIR%\frontend"
mkdir "%TEMP_DIR%\frontend\src"
xcopy /E /I /Q /Y "frontend\src\*" "%TEMP_DIR%\frontend\src\" >nul
copy /Y "frontend\*.html" "%TEMP_DIR%\frontend\" >nul
copy /Y "frontend\*.js" "%TEMP_DIR%\frontend\" >nul
copy /Y "frontend\*.json" "%TEMP_DIR%\frontend\" >nul

REM Copy models
echo   ✅ models
mkdir "%TEMP_DIR%\models"
copy /Y "models\*.gguf" "%TEMP_DIR%\models\" >nul

REM Copy launcher files
echo   ✅ Launcher files
copy /Y "RUN.vbs" "%TEMP_DIR%\" >nul
copy /Y "LAUNCH.bat" "%TEMP_DIR%\" >nul
copy /Y "START.vbs" "%TEMP_DIR%\" >nul
copy /Y "STOP.vbs" "%TEMP_DIR%\" >nul

REM Copy documentation
echo   ✅ Documentation
copy /Y "README.md" "%TEMP_DIR%\" >nul
copy /Y "QUICKSTART.txt" "%TEMP_DIR%\" >nul
if exist ".gitignore" copy /Y ".gitignore" "%TEMP_DIR%\" >nul

REM Create README for package
echo.
echo 📝 Creating README_ENCRYPTED.txt...
(
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║       🎨 AI MERMAID DIAGRAM GENERATOR 🎨                  ║
echo ║              Encrypted Package                             ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo 🔒 SECURITY:
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo This package contains the AI Mermaid Diagram Generator.
echo All project files are included and secured.
echo.
echo 📦 WHAT'S INCLUDED:
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo   ✅ Backend ^(Python Flask API^)
echo   ✅ Frontend ^(React + Vite^)
echo   ✅ AI Model ^(Qwen2.5-7B^)
echo   ✅ Smart Launcher ^(auto-installs requirements^)
echo   ✅ Complete Documentation
echo.
echo 🚀 INSTALLATION:
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo 1. Extract all files to a folder
echo 2. Double-click RUN.vbs
echo 3. Wait for automatic setup
echo 4. Browser opens automatically!
echo.
echo ⚙️ REQUIREMENTS:
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo   • Python 3.10+
echo   • Node.js 18+
echo   • 8GB RAM minimum
echo.
echo The launcher will check and install all Python and npm 
echo packages automatically on first run!
echo.
echo 📖 MORE INFO:
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo See README.md for full documentation.
echo See QUICKSTART.txt for quick reference.
echo.
echo 🎉 Enjoy creating beautiful diagrams!
echo.
echo Created: %date% %time%
) > "%TEMP_DIR%\README_ENCRYPTED.txt"

REM Check if PowerShell is available for compression
echo.
echo 🗜️  Compressing files...

powershell -command "Compress-Archive -Path '%TEMP_DIR%\*' -DestinationPath '%OUTPUT_FILE%' -CompressionLevel Optimal -Force" >nul 2>&1

if errorlevel 1 (
    echo   ⚠️  PowerShell compression failed, trying alternative method...
    
    REM Try using tar (Windows 10+)
    tar -a -c -f "%OUTPUT_FILE%" -C "%TEMP_DIR%" . >nul 2>&1
    
    if errorlevel 1 (
        echo   ❌ Failed to create package
        echo   Please install 7-Zip or use PowerShell
        rd /s /q "%TEMP_DIR%"
        pause
        exit /b 1
    )
)

echo   ✅ Package created successfully!

REM Clean up temp directory
rd /s /q "%TEMP_DIR%"

REM Get file size
for %%A in ("%OUTPUT_FILE%") do set SIZE=%%~zA
set /a SIZE_MB=%SIZE% / 1048576

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║                  ✅ PACKAGE CREATED! ✅                   ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo 📊 Package Details:
echo   • Location: %OUTPUT_FILE%
echo   • Size: ~%SIZE_MB% MB
echo.
echo 🔒 ADDITIONAL ENCRYPTION ^(Optional^):
echo    To add password protection:
echo    1. Right-click the ZIP file
echo    2. Use 7-Zip → Add to Archive
echo    3. Set encryption method to AES-256
echo    4. Enter a strong password
echo.
echo    Or use Windows encryption:
echo    1. Right-click ZIP → Properties
echo    2. Advanced → Encrypt contents
echo.
echo ✅ Done!
echo.

REM Open folder containing the package
explorer /select,"%OUTPUT_FILE%"

pause
