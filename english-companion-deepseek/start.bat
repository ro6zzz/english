@echo off
cd /d "%~dp0"
npx serve . -p 8080 --no-clipboard
pause
