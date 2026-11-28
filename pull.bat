@echo off
title Centralized Order System - Pull Latest Update
cd /d "%~dp0"

set "REPO_RAW_UPDATER=https://raw.githubusercontent.com/notmhyk/Centralized-Order-System-Setup/main/update_from_github.py"
set "PYTHON_EXE="

rem 1. Locate Python (bundled portable runtime first, then .venv, then system PATH)
if exist "%~dp0python_runtime\python.exe" (
    "%~dp0python_runtime\python.exe" -c "exit(0)" >nul 2>nul
    if not errorlevel 1 (
        set "PYTHON_EXE=%~dp0python_runtime\python.exe"
        goto :python_ready
    )
)

if exist "%~dp0.venv\Scripts\python.exe" (
    "%~dp0.venv\Scripts\python.exe" -c "exit(0)" >nul 2>nul
    if not errorlevel 1 (
        set "PYTHON_EXE=%~dp0.venv\Scripts\python.exe"
        goto :python_ready
    )
)

where python >nul 2>nul
if %errorlevel% equ 0 (
    python -c "exit(0)" >nul 2>nul
    if not errorlevel 1 (
        set "PYTHON_EXE=python"
        goto :python_ready
    )
)

echo [ERROR] Python runtime not found in this folder.
echo         Please run start.bat once first to set up the runtime.
echo.
pause
exit /b 1

:python_ready
rem 2. Self-bootstrap: if pull.bat was copied alone to an older Kitchen PC, fetch update_from_github.py automatically
if not exist "%~dp0update_from_github.py" (
    echo [*] Initializing GitHub updater script...
    rem Try Windows native curl.exe first (uses Windows SChannel SSL store), then PowerShell, then Python with pip certifi CA bundle
    where curl.exe >nul 2>nul
    if not errorlevel 1 (
        curl.exe -fsSL --ssl-no-revoke -H "User-Agent: GrabUpdater" "%REPO_RAW_UPDATER%" -o "%~dp0update_from_github.py"
    )
    if not exist "%~dp0update_from_github.py" (
        powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Headers @{'User-Agent'='GrabUpdater'} -Uri '%REPO_RAW_UPDATER%' -OutFile '%~dp0update_from_github.py'"
    )
    if not exist "%~dp0update_from_github.py" (
        "%PYTHON_EXE%" -c "import ssl, urllib.request; from pip._vendor import certifi; ctx=ssl.create_default_context(cafile=certifi.where()); req=urllib.request.Request('%REPO_RAW_UPDATER%', headers={'User-Agent':'GrabUpdater'}); open('update_from_github.py','wb').write(urllib.request.urlopen(req, context=ctx, timeout=20).read())"
    )
    if not exist "%~dp0update_from_github.py" (
        echo [ERROR] Could not download update_from_github.py from GitHub.
        echo         Please check your internet connection and try again.
        echo.
        pause
        exit /b 1
    )
)

rem 3. Run the safe updater (updates code & rebuilds extension while preserving branch stores.json and Grab logins)
"%PYTHON_EXE%" -u "%~dp0update_from_github.py"
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Update did not complete. Please see the message above.
    echo.
    pause
    exit /b 1
)

echo.
choice /C YN /N /M "Do you want to start the program now? [Y/N]: "
if errorlevel 2 goto :done
if errorlevel 1 (
    call "%~dp0start.bat"
)

:done
exit /b 0
