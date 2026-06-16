@echo off
REM API Monitoring System - Quick GitHub Push for Windows

echo.
echo 🚀 Pushing to GitHub...
echo.

REM Check if git is initialized
if not exist .git (
    echo Initializing git...
    git init
    git branch -M main
    git remote add origin https://github.com/103sunil/API-Monitoring-System.git
)

REM Add all files
git add .

REM Commit
set /p msg="Commit message (default: 'Update'): "
if "%msg%"=="" set msg=Update
git commit -m "%msg%"

REM Push to main
echo Pushing to GitHub...
git push -u origin main

if %ERRORLEVEL%==0 (
    echo.
    echo ✅ Pushed to GitHub!
    echo 📱 View at: https://github.com/103sunil/API-Monitoring-System
    echo.
) else (
    echo.
    echo ❌ Push failed. Check your connection and try again.
    echo.
)

pause
