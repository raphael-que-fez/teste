@echo off
chcp 65001 >nul
title GPS Tracker - Modo 4G/5G (Tunel Externo)
cd /d "%~dp0"

echo ========================================================
echo   GPS TRACKER - ACESSO EXTERNO 4G/5G (FORA DO WI-FI)
echo ========================================================
echo.
echo [1/2] Iniciando servidor local na porta 8765...
start "GPS Tracker Backend" cmd /c "cd /d "%~dp0server" && python -m uvicorn main:app --host 0.0.0.0 --port 8765"

timeout /t 3 >nul
start "" "http://localhost:8765"

echo [2/2] Iniciando tunel HTTPS gratuito (Cloudflare Quick Tunnel)...
echo Copie o link https://xxxx.trycloudflare.com que aparecer abaixo
echo e cole no campo "URL do Servidor" do aplicativo no celular!
echo.

where cloudflared >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    cloudflared tunnel --url http://localhost:8765
) else (
    npx.cmd -y cloudflared tunnel --url http://localhost:8765
)
pause
