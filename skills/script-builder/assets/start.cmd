@echo off
if not exist "%~dpn0.ps1" (
    echo Extract the ZIP first
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dpn0.ps1" %*
set code=%errorlevel%
if %code%==1 pause
exit /b %code%
