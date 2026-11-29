
@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ==========================================
echo           LMS PLATFORM SHUTDOWN
echo ==========================================

echo.
echo [1/2] Stopping LMS services...
docker compose -f docker-compose.lms.yml stop
if errorlevel 1 goto error

echo.
echo [2/2] Stopping Kafka...
docker compose -f infra\kafka\compose.yml stop
if errorlevel 1 goto error

echo.
echo ==========================================
echo          LMS PLATFORM STOPPED
echo ==========================================
echo Database and Kafka data are preserved.
echo ==========================================
pause
exit /b 0

:error
echo.
echo Shutdown encountered an error.
pause
exit /b 1
