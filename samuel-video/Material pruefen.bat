@echo off
rem Prueft ffmpeg (installiert es falls noetig) und listet das Material auf.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0werkzeug\material-pruefen.ps1"
echo.
pause
