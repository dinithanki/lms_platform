
@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

echo ==========================================
echo          LMS PLATFORM STARTUP
echo ==========================================

echo.
echo [1/3] Checking Docker...
docker info >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker Desktop is not running.
    echo Start Docker Desktop and try again.
    pause
    exit /b 1
)

echo.
echo [2/3] Starting Kafka...
docker compose -f infra\kafka\compose.yml up -d
if errorlevel 1 goto error

echo Waiting for Kafka health check...

set "KAFKA_READY="
for /L %%i in (1,1,30) do (
    set "KAFKA_READY="
    for /f "delims=" %%s in ('docker inspect kafka-kafka-1 --format "{{.State.Health.Status}}" 2^>nul') do set "KAFKA_READY=%%s"
    if "!KAFKA_READY!"=="healthy" (
        echo Kafka is healthy.
        goto start_lms
    )
    timeout /t 2 /nobreak >nul
)

echo ERROR: Kafka did not become healthy within 60 seconds.
goto error

:start_lms
echo.
echo [3/3] Starting LMS services...
docker compose -f docker-compose.lms.yml up -d
if errorlevel 1 goto error

echo.
echo ==========================================
echo          LMS PLATFORM STARTED
echo ==========================================
echo Frontend:    http://localhost:3001
echo API Gateway: http://localhost:8085
echo Grafana:     http://localhost:3002
echo Prometheus:  http://localhost:9090
echo.
docker compose -f docker-compose.lms.yml ps
echo.
echo ==========================================
pause
exit /b 0

:error
echo.
echo STARTUP FAILED. Review the error above.
pause
exit /b 1
