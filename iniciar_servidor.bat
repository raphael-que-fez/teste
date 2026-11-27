@echo off
chcp 65001 >nul
title GPS Tracker - Servidor no PC
cd /d "%~dp0server"

echo ========================================================
echo   GPS TRACKER - SERVIDOR E PAINEL NO COMPUTADOR
echo ========================================================
echo.
echo Abrindo o painel no navegador em http://localhost:8765 ...
start "" "http://localhost:8765"

python -m uvicorn main:app --host 0.0.0.0 --port 8765
pause
