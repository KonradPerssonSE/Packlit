@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0revert.ps1" %*
echo.
pause
