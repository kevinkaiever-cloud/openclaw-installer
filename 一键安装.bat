@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ========================================
echo   OpenClaw 一键安装
echo ========================================
echo.
echo 将自动从 GitHub 克隆并安装
echo 或使用同目录下的便携包（若有）
echo.

powershell -ExecutionPolicy Bypass -File "%~dp0OpenClaw-Setup.ps1"

pause
