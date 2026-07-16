@echo off
title BY BOTS - Quick Start with Watchdog
color 0a

echo.
echo ============================================================
echo          BY BOTS - Quick Start (Watchdog Mode)
echo ============================================================
echo.
echo This will start the bot with automatic restart on crash.
echo Press Ctrl+C at any time to stop.
echo.
echo Logs are written to: logs\bybots.log
echo Watchdog logs:        logs\watchdog.log
echo.

REM Verify Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH.
    echo Download from https://www.python.org/downloads/
    pause
    exit /b 1
)

REM Verify core dependencies
python -c "import discord, playwright, flask, dotenv, aiosqlite, apscheduler" >nul 2>&1
if errorlevel 1 (
    echo ERROR: One or more dependencies are missing.
    echo Run the following command to install them:
    echo.
    echo    pip install -r config\requirements.txt
    echo.
    echo Then run this script again.
    pause
    exit /b 1
)

REM Check if already running
if exist ".bybots.lock" (
    echo WARNING: Lock file found - bot may already be running.
    echo If the bot is NOT running, delete .bybots.lock and try again.
    echo Or use start.bat ^> Option 5 ^> Force Remove Lock File.
    pause
    exit /b 1
)

echo Starting BY BOTS with Watchdog...
echo ============================================================
python watchdog.py
echo.
echo ============================================================
echo Watchdog has stopped. Check logs for details.
echo ============================================================
pause
exit /b 0
