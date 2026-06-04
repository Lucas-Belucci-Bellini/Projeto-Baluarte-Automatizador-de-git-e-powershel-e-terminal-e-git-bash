@echo off
chcp 65001 >nul
title Project Baluarte - DevFlow
REM ============================================================
REM   Project Baluarte - DevFlow
REM   Launcher de duplo-clique para Windows.
REM   Prefere o PowerShell 7+ (pwsh); cai para o Windows
REM   PowerShell se o pwsh nao estiver instalado.
REM ============================================================
where pwsh >nul 2>nul
if %errorlevel%==0 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0baluarte-git.ps1" %*
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0baluarte-git.ps1" %*
)
echo.
pause
