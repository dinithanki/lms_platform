
@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ==========================================
echo           LMS PLATFORM UPDATE
echo ==========================================

echo.
echo [1/5] Checking Docker...
docker info >nul 2>&1
if errorlevel 1 goto docker_error

echo.
echo [2/5] Checking Git...
git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 goto git_error

echo Checking for uncommitted changes...
set "GIT_CHANGES="

for /f "delims=" %%i in ('git status --porcelain') do set "GIT_CHANGES=1"

if defined GIT_CHANGES goto git_changes_error

echo Working tree is clean.

echo.
echo [3/5] Pulling latest GitHub code...
git pull --ff-only
if errorlevel 1 goto error

echo.
echo [4/5] Building LMS application images...
docker compose -f docker-compose.lms.yml build
if errorlevel 1 goto error

echo.
echo [5/5] Starting LMS platform...
call start-lms.bat
if errorlevel 1 goto error

echo.
echo ==========================================
echo          LMS UPDATE COMPLETED
echo ==========================================
echo Frontend:    http://localhost:3001
echo API Gateway: http://localhost:8085
echo Grafana:     http://localhost:3003
echo Prometheus:  http://localhost:9091
echo ==========================================
exit /b 0

:docker_error
echo ERROR: Start Docker Desktop first.
goto error

:git_error
echo ERROR: This directory is not a Git repository.
goto error

:git_changes_error
echo ERROR: You have uncommitted or untracked changes.
echo Commit, push, or safely save them before updating.
goto error

:error
echo.
echo UPDATE FAILED. Review the error above.
pause
exit /b 1
