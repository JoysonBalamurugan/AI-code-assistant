#!/bin/bash

# Script to run the AI Code Assistant on EC2 instance
# Run this script on your EC2 instance after pulling the image from ECR

set -e

# Configuration
AWS_REGION=${AWS_REGION:-"us-east-1"}
AWS_ACCOUNT_ID=${AWS_ACCOUNT_ID:-""}
ECR_REPOSITORY="ai-code-assistant"
IMAGE_TAG=${IMAGE_TAG:-"latest"}
CONTAINER_NAME="ai-code-assistant"
PORT=3001

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}Starting AI Code Assistant on EC2...${NC}"

# Get AWS Account ID if not set
if [ -z "$AWS_ACCOUNT_ID" ]; then
    echo -e "${YELLOW}Getting AWS Account ID...${NC}"
    AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
fi

# Authenticate Docker to ECR
echo -e "${YELLOW}Authenticating Docker to ECR...${NC}"
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Pull the latest image
IMAGE_URI="$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPOSITORY:$IMAGE_TAG"
echo -e "${YELLOW}Pulling image: $IMAGE_URI${NC}"
docker pull $IMAGE_URI

# Stop and remove existing container if it exists
echo -e "${YELLOW}Stopping existing container if running...${NC}"
docker stop $CONTAINER_NAME 2>/dev/null || true
docker rm $CONTAINER_NAME 2>/dev/null || true

# Run the container
echo -e "${YELLOW}Starting new container...${NC}"
docker run -d \
  --name $CONTAINER_NAME \
  --restart unless-stopped \
  -p $PORT:$PORT \
  -e NODE_ENV=production \
  -e PORT=$PORT \
  -e GEMINI_API_KEY="${GEMINI_API_KEY:-AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4}" \
  $IMAGE_URI

# Check if container is running
sleep 5
if docker ps | grep -q $CONTAINER_NAME; then
    echo -e "${GREEN}✓ Container is running!${NC}"
    echo -e "${GREEN}Access the application at: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):$PORT${NC}"
    
    # Show container logs
    echo -e "${YELLOW}Container logs:${NC}"
    docker logs --tail 20 $CONTAINER_NAME
else
    echo -e "${RED}✗ Container failed to start${NC}"
    echo -e "${YELLOW}Container logs:${NC}"
    docker logs $CONTAINER_NAME
    exit 1
fi