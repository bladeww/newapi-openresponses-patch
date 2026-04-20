@echo off
setlocal
cd /d "%~dp0"
set PORT=3001
start "" "%~dp0new-api-patched.exe"
echo new-api-patched started on http://127.0.0.1:%PORT%
endlocal
