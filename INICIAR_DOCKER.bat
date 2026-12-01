@echo off
cd /d "%~dp0"
python -m scripts.ci
if errorlevel 1 goto error
docker compose up --build -d --wait
if errorlevel 1 goto error
start http://localhost:8080
echo Contenedor iniciado. Verifica la respuesta en el navegador.
pause
exit /b 0
:error
echo No se completo el arranque. Revisa Python 3.12, Git y Docker Desktop.
pause
exit /b 1
