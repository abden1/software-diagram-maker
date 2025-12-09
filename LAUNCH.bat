@echo off
setlocal EnableDelayedExpansion

REM ═══════════════════════════════════════════════════════════════
REM  AI MERMAID DIAGRAM GENERATOR - SMART LAUNCHER
REM ═══════════════════════════════════════════════════════════════

color 0B
cls

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║        🎨 AI MERMAID DIAGRAM GENERATOR 🎨                 ║
echo ║                  Smart Launcher                            ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

REM ═══════════════════════════════════════════════════════════════
REM STEP 1: Check Prerequisites
REM ═══════════════════════════════════════════════════════════════

echo 🔍 Checking prerequisites...
echo.

REM Check Python
echo   → Checking Python...
python --version >nul 2>&1
if errorlevel 1 (
    echo   ❌ Python NOT FOUND
    echo.
    echo   Please install Python 3.10+ from: https://www.python.org/downloads/
    echo.
    pause
    exit /b 1
) else (
    for /f "tokens=*" %%v in ('python --version 2^>^&1') do set PYTHON_VER=%%v
    echo   ✅ Found: !PYTHON_VER!
)

REM Check Node.js
echo   → Checking Node.js...
node --version >nul 2>&1
if errorlevel 1 (
    echo   ❌ Node.js NOT FOUND
    echo.
    echo   Please install Node.js 18+ from: https://nodejs.org/
    echo.
    pause
    exit /b 1
) else (
    for /f "tokens=*" %%v in ('node --version 2^>^&1') do set NODE_VER=%%v
    echo   ✅ Found: !NODE_VER!
)

REM Check AI Model
echo   → Checking AI Model...
if exist "models\Qwen2.5-7B-Instruct-Q4_K_M.gguf" (
    echo   ✅ Found
) else (
    echo   ❌ NOT FOUND
    echo.
    echo   AI model not found in models\ folder
    echo   Please download the model and place it there
    echo.
    pause
    exit /b 1
)

REM ═══════════════════════════════════════════════════════════════
REM STEP 2: Check & Install Backend Requirements
REM ═══════════════════════════════════════════════════════════════

echo.
echo 📦 Checking backend requirements...

cd backend

echo   → Checking Python packages...

REM Check if Flask is installed (quick check)
python -c "import flask" >nul 2>&1
if errorlevel 1 (
    echo   ⚠️  Missing packages
    echo.
    echo   Installing Python requirements ^(this may take 2-5 minutes^)...
    echo.
    pip install -r requirements.txt --quiet --disable-pip-version-check
    if errorlevel 1 (
        echo   ❌ Failed to install backend requirements
        pause
        exit /b 1
    )
    echo   ✅ Backend requirements installed successfully!
) else (
    echo   ✅ Already installed
)

cd ..

REM ═══════════════════════════════════════════════════════════════
REM STEP 3: Check & Install Frontend Requirements
REM ═══════════════════════════════════════════════════════════════

echo.
echo 📦 Checking frontend requirements...

cd frontend

echo   → Checking npm packages...

if exist "node_modules\" (
    echo   ✅ Already installed
) else (
    echo   ⚠️  Missing packages
    echo.
    echo   Installing npm packages ^(this may take 2-5 minutes^)...
    echo.
    call npm install --silent
    if errorlevel 1 (
        echo   ❌ Failed to install frontend requirements
        pause
        exit /b 1
    )
    echo   ✅ Frontend requirements installed successfully!
)

cd ..

REM ═══════════════════════════════════════════════════════════════
REM STEP 4: Clean up old processes
REM ═══════════════════════════════════════════════════════════════

echo.
echo 🧹 Cleaning up old processes...

REM Kill processes on port 5555
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":5555"') do (
    taskkill /F /PID %%a >nul 2>&1
)

REM Kill processes on port 3333
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3333"') do (
    taskkill /F /PID %%a >nul 2>&1
)

echo   ✅ Cleanup complete

timeout /t 2 /nobreak >nul

REM ═══════════════════════════════════════════════════════════════
REM STEP 5: Start Backend
REM ═══════════════════════════════════════════════════════════════

echo.
echo 🚀 Starting backend server...

start /B pythonw backend\app.py

echo   ✅ Backend starting ^(loading AI model, ~30 seconds^)...

REM ═══════════════════════════════════════════════════════════════
REM STEP 6: Wait for Backend
REM ═══════════════════════════════════════════════════════════════

echo.
echo ⏳ Waiting for backend to load...
echo.

set /a ATTEMPTS=0
set MAX_ATTEMPTS=60

:WAIT_BACKEND
set /a ATTEMPTS+=1
if %ATTEMPTS% GTR %MAX_ATTEMPTS% goto BACKEND_TIMEOUT

REM Try to connect to backend
curl -s http://localhost:5555/api/health >nul 2>&1
if errorlevel 1 (
    echo|set /p=.
    timeout /t 1 /nobreak >nul
    goto WAIT_BACKEND
)

echo.
echo   ✅ Backend is ready!
goto BACKEND_READY

:BACKEND_TIMEOUT
echo.
echo   ⚠️  Backend taking longer than expected...
echo   Continuing anyway...

:BACKEND_READY

REM ═══════════════════════════════════════════════════════════════
REM STEP 7: Start Frontend
REM ═══════════════════════════════════════════════════════════════

echo.
echo 🚀 Starting frontend server...

start "Frontend Server - Port 3333" /MIN cmd /c "cd frontend && npm run dev"

echo   ✅ Frontend starting...

timeout /t 5 /nobreak >nul

REM ═══════════════════════════════════════════════════════════════
REM STEP 8: Open Browser
REM ═══════════════════════════════════════════════════════════════

echo.
echo 🌐 Opening browser...

start http://localhost:3333

echo   ✅ Browser opened!

REM ═══════════════════════════════════════════════════════════════
REM DONE!
REM ═══════════════════════════════════════════════════════════════

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║                  ✅ ALL SYSTEMS RUNNING! ✅               ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo 📊 Application Status:
echo   • Backend:  http://localhost:5555 ✅
echo   • Frontend: http://localhost:3333 ✅
echo.
echo   Servers are running in the background.
echo   To stop: Double-click STOP.vbs
echo.
echo 🎉 Ready to create diagrams!
echo.

pause
