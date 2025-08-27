@echo off
echo ======================================
echo AI Code Assistant - Docker Deployment
echo ======================================

echo Step 1: Installing backend dependencies...
call npm install
if %errorlevel% neq 0 exit /b %errorlevel%

echo Step 2: Installing frontend dependencies...
cd client
call npm install
if %errorlevel% neq 0 exit /b %errorlevel%

echo Step 3: Building React frontend...
call npm run build
if %errorlevel% neq 0 exit /b %errorlevel%
cd ..

echo Step 4: Building Docker image...
docker build -t ai-code-assistant:latest .
if %errorlevel% neq 0 exit /b %errorlevel%

echo Step 5: Stopping any existing container...
docker stop ai-code-assistant 2>nul
docker rm ai-code-assistant 2>nul

echo Step 6: Running Docker container...
docker run -d ^
  --name ai-code-assistant ^
  -p 3001:3001 ^
  -e NODE_ENV=production ^
  -e PORT=3001 ^
  -e GEMINI_API_KEY=AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4 ^
  --restart unless-stopped ^
  ai-code-assistant:latest

if %errorlevel% neq 0 exit /b %errorlevel%

echo ======================================
echo Deployment Complete!
echo ======================================
echo Access the application at: http://localhost:3001
echo View logs: docker logs ai-code-assistant
echo Stop container: docker stop ai-code-assistant
echo ======================================

pause