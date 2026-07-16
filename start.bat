@echo off
title BY BOTS - Unified Launcher
color 0b

echo.
echo Checking Python installation...
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH
    pause
    exit /b 1
)

echo Checking dependencies...
python -c "import discord, playwright, flask" >nul 2>&1
if errorlevel 1 (
    echo ERROR: Required dependencies missing. Install with:
    echo pip install -r config/requirements.txt
    pause
    exit /b 1
)

:menu
cls
echo.
echo =================================================================
echo                     BY BOTS - Unified Control Panel
echo =================================================================

REM Check bot status via lock file (written to project root by bot.py)
set "bot_status=STOPPED"
if exist ".bybots.lock" (
    set "bot_status=RUNNING"
)

echo   Bot Status: %bot_status%
echo   [1] Desktop GUI Dashboard
echo   [2] Web Dashboard (Browser Interface)
echo   [3] Start Bot (Command Line)
echo   [4] Start Bot with Watchdog (Auto-restart)
echo   [5] Setup and Configuration
echo   [6] Troubleshooting and Maintenance
echo   [7] Force Stop All Bot Processes
echo   [8] Exit
echo =================================================================

set /p choice="Select an option (1-8): "

if "%choice%"=="1" goto gui
if "%choice%"=="2" goto dashboard
if "%choice%"=="3" goto start_bot
if "%choice%"=="4" goto start_watchdog
if "%choice%"=="5" goto setup
if "%choice%"=="6" goto troubleshoot
if "%choice%"=="7" goto force_stop
if "%choice%"=="8" goto exit_app

echo Invalid option. Please try again.
timeout /t 2 /nobreak >nul
goto menu

:gui
echo Starting GUI Dashboard...
echo =================================================================
start "" python src\gui.py
echo GUI Dashboard started.
pause
goto menu

:dashboard
echo Starting Web Dashboard...
echo =================================================================
echo The dashboard will be available at: http://localhost:5000
echo Press Ctrl+C in this window to stop the dashboard.
start "" python src\dashboard.py --port 5000
echo Web Dashboard started. Opening browser...
timeout /t 3 /nobreak >nul
start http://localhost:5000
pause
goto menu

:start_bot
echo Starting BY BOTS (Command Line Mode)...
echo =================================================================
echo The bot is now running. Press Ctrl+C to stop.
echo Check logs\bybots.log for detailed information.
python src\bot.py
echo.
echo Bot has stopped. Check logs\bybots.log for details.
pause
goto menu

:start_watchdog
echo Starting BY BOTS with Watchdog (Auto-restart)...
echo =================================================================
echo The bot will automatically restart if it crashes.
echo Press Ctrl+C to stop the watchdog.
echo Check logs\bybots.log and logs\watchdog.log for information.
python watchdog.py
echo.
echo [INFO] Watchdog stopped.
pause
goto menu

:setup
cls
echo Setup and Configuration...
echo =================================================================
echo [1] Edit Configuration (.env)
echo [2] View Current Configuration
echo [3] Test Discord Connection
echo [4] Reset Facebook Cookies
echo [5] Install / Reinstall Playwright Browser
echo [6] Back to Main Menu
echo.
set /p setup_choice="Select option (1-6): "

if "%setup_choice%"=="1" (
    echo Opening configuration file...
    notepad config\.env
    goto setup
)
if "%setup_choice%"=="2" (
    echo Current Configuration:
    echo =================================================================
    type config\.env
    echo.
    pause
    goto setup
)
if "%setup_choice%"=="3" (
    echo Testing Discord connection...
    python -c "import sys; sys.path.insert(0,'src'); import config; print('Discord Token (first 20 chars):', config.DISCORD_TOKEN[:20]+'...')"
    pause
    goto setup
)
if "%setup_choice%"=="4" (
    echo Clearing Facebook cookies...
    if exist "cookies\facebook_cookies.json" (
        del "cookies\facebook_cookies.json"
        echo Facebook cookies cleared.
    ) else (
        echo No Facebook cookies found.
    )
    pause
    goto setup
)
if "%setup_choice%"=="5" (
    echo Installing Playwright Chromium browser...
    python -m playwright install chromium
    echo Done.
    pause
    goto setup
)
if "%setup_choice%"=="6" goto menu

echo Invalid option.
timeout /t 2 /nobreak >nul
goto setup

:troubleshoot
cls
echo Troubleshooting and Maintenance...
echo =================================================================
echo [1] View Recent Logs (Bot)
echo [2] View Recent Logs (Watchdog)
echo [3] Clear All Logs
echo [4] Check Database Status
echo [5] Force Remove Lock File
echo [6] Back to Main Menu
echo.
set /p trouble_choice="Select option (1-6): "

if "%trouble_choice%"=="1" (
    echo Recent Bot Logs (last 20 lines):
    echo =================================================================
    powershell -Command "Get-Content 'logs\bybots.log' -Tail 20 -ErrorAction SilentlyContinue"
    pause
    goto troubleshoot
)
if "%trouble_choice%"=="2" (
    echo Recent Watchdog Logs (last 20 lines):
    echo =================================================================
    if exist "logs\watchdog.log" (
        powershell -Command "Get-Content 'logs\watchdog.log' -Tail 20"
    ) else (
        echo No watchdog logs found.
    )
    pause
    goto troubleshoot
)
if "%trouble_choice%"=="3" (
    echo Clearing logs...
    if exist "logs\bybots.log" del "logs\bybots.log"
    if exist "logs\watchdog.log" del "logs\watchdog.log"
    echo Logs cleared.
    pause
    goto troubleshoot
)
if "%trouble_choice%"=="4" (
    echo Database Status:
    echo =================================================================
    if exist "database.db" (
        echo Database file found: database.db
        python -c "import sqlite3; conn=sqlite3.connect('database.db'); rows=conn.execute('SELECT name FROM sqlite_master WHERE type=\"table\";').fetchall(); print('Tables:', [r[0] for r in rows]); total=conn.execute('SELECT COUNT(*) FROM posts').fetchone()[0] if 'posts' in [r[0] for r in rows] else 0; print('Total posts stored:', total); conn.close()"
    ) else (
        echo Database file not found (will be created on first run).
    )
    pause
    goto troubleshoot
)
if "%trouble_choice%"=="5" (
    echo Removing lock file...
    if exist ".bybots.lock" (
        del ".bybots.lock"
        echo Lock file removed.
    ) else (
        echo No lock file found.
    )
    pause
    goto troubleshoot
)
if "%trouble_choice%"=="6" goto menu

echo Invalid option.
timeout /t 2 /nobreak >nul
goto troubleshoot

:force_stop
echo Force stopping all bot processes...
echo =================================================================
taskkill /f /im python.exe >nul 2>&1
if exist ".bybots.lock" del ".bybots.lock" >nul 2>&1
echo All Python processes stopped and lock file removed.
pause
goto menu

:exit_app
echo.
echo Thank you for using BY BOTS!
echo.
pause
exit /b 0
