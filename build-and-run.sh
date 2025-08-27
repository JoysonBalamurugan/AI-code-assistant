#!/bin/bash

# Build and Run AI Code Assistant in Docker
set -e

echo "======================================"
echo "AI Code Assistant - Docker Deployment"
echo "======================================"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Step 1: Installing backend dependencies...${NC}"
npm install

echo -e "${YELLOW}Step 2: Installing frontend dependencies...${NC}"
cd client
npm install

echo -e "${YELLOW}Step 3: Building React frontend...${NC}"
npm run build
cd ..

echo -e "${YELLOW}Step 4: Building Docker image...${NC}"
docker build -t ai-code-assistant:latest .

echo -e "${YELLOW}Step 5: Stopping any existing container...${NC}"
docker stop ai-code-assistant 2>/dev/null || true
docker rm ai-code-assistant 2>/dev/null || true

echo -e "${YELLOW}Step 6: Running Docker container...${NC}"
docker run -d \
  --name ai-code-assistant \
  -p 3001:3001 \
  -e NODE_ENV=production \
  -e PORT=3001 \
  -e GEMINI_API_KEY=AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4 \
  --restart unless-stopped \
  ai-code-assistant:latest

echo -e "${GREEN}======================================"
echo -e "✅ Deployment Complete!"
echo -e "======================================"
echo -e "🌐 Access the application at: http://localhost:3001"
echo -e "📊 View logs: docker logs ai-code-assistant"
echo -e "🛑 Stop container: docker stop ai-code-assistant"
echo -e "======================================${NC}"