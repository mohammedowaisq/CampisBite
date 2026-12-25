@echo off
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo Please install Node.js 24 or newer, then run this file again.
  pause
  exit /b 1
)
node -e "if(Number(process.versions.node.split('.')[0])<24){console.error('Node.js 24 or newer is required.');process.exit(1)}"
if errorlevel 1 (
  pause
  exit /b 1
)
echo Open http://127.0.0.1:3000 in your browser after the server starts.
echo Keep this window open. Press Ctrl+C to stop.
echo To create an administrator, run CREATE-ADMIN.cmd first.
node server/index.js
pause
