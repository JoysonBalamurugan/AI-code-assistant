@echo off
echo ===============================================
echo AI Code Assistant - Docker Deployment Script
echo ===============================================
echo.

REM Check if Docker is running
docker version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker is not running or not installed!
    echo Please start Docker Desktop and try again.
    pause
    exit /b 1
)

echo [1/4] Stopping any existing containers...
docker stop ai-code-assistant 2>nul
docker rm ai-code-assistant 2>nul

echo.
echo [2/4] Building Docker image...
echo This may take a few minutes on first build...
docker build -f Dockerfile.fast -t ai-code-assistant:latest . 

if %errorlevel% neq 0 (
    echo.
    echo Build failed! Trying alternative build...
    docker build -f Dockerfile.simple -t ai-code-assistant:latest .
)

if %errorlevel% neq 0 (
    echo.
    echo ===============================================
    echo Build failed. Running without Docker instead...
    echo ===============================================
    echo Starting server directly with Node.js...
    start cmd /k "cd /d %cd% && node server.js"
    echo.
    echo Server starting on http://localhost:3001
    echo Press any key to exit...
    pause >nul
    exit /b 0
)

echo.
echo [3/4] Starting container...
docker run -d ^
    --name ai-code-assistant ^
    -p 3001:3001 ^
    -e NODE_ENV=production ^
    -e GEMINI_API_KEY=AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4 ^
    --restart unless-stopped ^
    ai-code-assistant:latest

if %errorlevel% neq 0 (
    echo ERROR: Failed to start container!
    pause
    exit /b 1
)

echo.
echo [4/4] Verifying deployment...
timeout /t 5 /nobreak >nul

curl -s http://localhost:3001/api/health >nul 2>&1
if %errorlevel% equ 0 (
    echo.
    echo ===============================================
    echo SUCCESS! AI Code Assistant is running!
    echo ===============================================
    echo.
    echo Access points:
    echo - API Server: http://localhost:3001
    echo - Test Page: Open test.html in your browser
    echo - Health Check: http://localhost:3001/api/health
    echo.
    echo Docker commands:
    echo - View logs: docker logs ai-code-assistant
    echo - Stop container: docker stop ai-code-assistant
    echo - Restart container: docker restart ai-code-assistant
    echo.
) else (
    echo.
    echo WARNING: Server may still be starting...
    echo Check status with: docker logs ai-code-assistant
    echo.
)

pause