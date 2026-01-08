@echo off
title AgniBot Backend Server
color 0A
echo ========================================
echo AgniBot Backend Server
echo ========================================
echo.
echo Starting FastAPI server on port 8000...
echo.
echo Press Ctrl+C to stop the server
echo ========================================
echo.

cd /d "%~dp0"
cd Server
python start_server.py

pause








