@echo off
cd /d "%~dp0"
where py >nul 2>nul
if not errorlevel 1 (set "PYTHON_CMD=py -3.12") else (set "PYTHON_CMD=python")
%PYTHON_CMD% -m scripts.demo
if errorlevel 1 (echo El pipeline fallo. Revisa el mensaje anterior.) else (echo Pipeline y despliegue simulado completados. Evidencias en evidence.)
pause
