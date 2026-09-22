@echo off
rem Baut das fertige Video. Originale in "rohmaterial" werden nie veraendert.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0werkzeug\video-bauen.ps1"
echo.
pause
