Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "AI Code Assistant - Docker Deployment Script" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
try {
    docker version | Out-Null
} catch {
    Write-Host "ERROR: Docker is not running or not installed!" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and try again." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "[1/4] Stopping any existing containers..." -ForegroundColor Yellow
docker stop ai-code-assistant 2>$null
docker rm ai-code-assistant 2>$null

Write-Host ""
Write-Host "[2/4] Building Docker image..." -ForegroundColor Yellow
Write-Host "This may take a few minutes on first build..." -ForegroundColor Gray

$buildSuccess = $false
# Try Dockerfile.minimal first
docker build -f Dockerfile.minimal -t ai-code-assistant:latest .
if ($LASTEXITCODE -eq 0) {
    $buildSuccess = $true
} else {
    Write-Host "First build failed, trying alternative..." -ForegroundColor Yellow
    docker build -f Dockerfile.fast -t ai-code-assistant:latest .
    if ($LASTEXITCODE -eq 0) {
        $buildSuccess = $true
    }
}

if (-not $buildSuccess) {
    Write-Host ""
    Write-Host "===============================================" -ForegroundColor Yellow
    Write-Host "Docker build failed. Running directly with Node.js..." -ForegroundColor Yellow
    Write-Host "===============================================" -ForegroundColor Yellow
    Start-Process node -ArgumentList "server.js" -NoNewWindow
    Write-Host ""
    Write-Host "Server starting on http://localhost:3001" -ForegroundColor Green
    Read-Host "Press Enter to exit"
    exit 0
}

Write-Host ""
Write-Host "[3/4] Starting container..." -ForegroundColor Yellow
docker run -d `
    --name ai-code-assistant `
    -p 3001:3001 `
    -e NODE_ENV=production `
    -e GEMINI_API_KEY=AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4 `
    --restart unless-stopped `
    ai-code-assistant:latest

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to start container!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "[4/4] Verifying deployment..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

try {
    $response = Invoke-WebRequest -Uri "http://localhost:3001/api/health" -UseBasicParsing -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host ""
        Write-Host "===============================================" -ForegroundColor Green
        Write-Host "SUCCESS! AI Code Assistant is running!" -ForegroundColor Green
        Write-Host "===============================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "Access points:" -ForegroundColor Cyan
        Write-Host "- API Server: http://localhost:3001" -ForegroundColor White
        Write-Host "- Test Page: Open test.html in your browser" -ForegroundColor White
        Write-Host "- Health Check: http://localhost:3001/api/health" -ForegroundColor White
        Write-Host ""
        Write-Host "Docker commands:" -ForegroundColor Cyan
        Write-Host "- View logs: docker logs ai-code-assistant" -ForegroundColor White
        Write-Host "- Stop container: docker stop ai-code-assistant" -ForegroundColor White
        Write-Host "- Restart container: docker restart ai-code-assistant" -ForegroundColor White
        Write-Host ""
    }
} catch {
    Write-Host ""
    Write-Host "WARNING: Server may still be starting..." -ForegroundColor Yellow
    Write-Host "Check status with: docker logs ai-code-assistant" -ForegroundColor Yellow
    Write-Host ""
}

Read-Host "Press Enter to exit"