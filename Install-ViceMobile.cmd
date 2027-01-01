@echo off
setlocal
title Vice Mobile v2.0a (test) Installer
cd /d "%~dp0"
where pwsh >nul 2>&1
if %ERRORLEVEL%==0 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-ViceMobile.ps1"
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-ViceMobile.ps1"
)
echo.
pause
