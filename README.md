# AI Code Assistant

A powerful web-based AI code assistant powered by Google Gemini API. This application helps developers with code generation, explanation, debugging, and optimization.

## Features

- **Code Generation**: Generate code snippets based on natural language descriptions
- **Code Explanation**: Get detailed explanations of existing code
- **Code Debugging**: Identify and fix issues in your code
- **Code Optimization**: Improve code performance and readability
- **Multi-language Support**: Supports JavaScript, Python, Java, C++, Go, Rust, and more
- **Syntax Highlighting**: Beautiful code presentation with syntax highlighting
- **Responsive Design**: Works seamlessly on desktop and mobile devices

## Tech Stack

- **Frontend**: React 18, React Syntax Highlighter, React Icons, Axios
- **Backend**: Node.js, Express.js, Google Generative AI SDK
- **Containerization**: Docker, Docker Compose
- **Cloud**: AWS (ECR, ECS Fargate, CloudFormation)

## Quick Start

### Prerequisites

- Node.js 18+ and npm
- Docker and Docker Compose
- AWS CLI (for deployment)
- Google Gemini API Key (provided: `AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4`)

### Local Development

1. **Clone the repository**:
   ```bash
   cd ai-code-assistant
   ```

2. **Install dependencies**:
   ```bash
   # Install backend dependencies
   npm install
   
   # Install frontend dependencies
   cd client
   npm install
   cd ..
   ```

3. **Set up environment variables**:
   The `.env` file is already configured with the Gemini API key.

4. **Run the application**:

   Option A - Run separately:
   ```bash
   # Terminal 1 - Start backend
   npm start
   
   # Terminal 2 - Start frontend
   cd client
   npm start
   ```

   Option B - Using Docker Compose:
   ```bash
   docker-compose up --build
   ```

5. **Access the application**:
   - Frontend: http://localhost:3000
   - Backend API: http://localhost:3001

## Docker Deployment

### Build and Run with Docker

1. **Build the Docker image**:
   ```bash
   docker build -t ai-code-assistant .
   ```

2. **Run the container**:
   ```bash
   docker run -p 3001:3001 \
     -e GEMINI_API_KEY=AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4 \
     ai-code-assistant
   ```

3. **Using Docker Compose**:
   ```bash
   docker-compose up -d
   ```

## AWS Deployment

### Method 1: Using the Deployment Script

1. **Configure AWS credentials**:
   ```bash
   aws configure
   ```

2. **Run the deployment script**:
   ```bash
   chmod +x deploy-to-aws.sh
   ./deploy-to-aws.sh
   ```

### Method 2: Using CloudFormation (Recommended)

1. **Deploy the complete stack**:
   ```bash
   aws cloudformation create-stack \
     --stack-name ai-code-assistant \
     --template-body file://cloudformation-template.yaml \
     --parameters ParameterKey=GeminiApiKey,ParameterValue=AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4 \
     --capabilities CAPABILITY_IAM
   ```

2. **Monitor stack creation**:
   ```bash
   aws cloudformation describe-stacks \
     --stack-name ai-code-assistant \
     --query 'Stacks[0].StackStatus'
   ```

3. **Get the application URL**:
   ```bash
   aws cloudformation describe-stacks \
     --stack-name ai-code-assistant \
     --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerURL`].OutputValue' \
     --output text
   ```

### Method 3: Manual ECS Deployment

1. **Build and push to ECR**:
   ```bash
   # Set variables
   export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
   export AWS_REGION=us-east-1
   
   # Authenticate Docker to ECR
   aws ecr get-login-password --region $AWS_REGION | \
     docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com
   
   # Create repository
   aws ecr create-repository --repository-name ai-code-assistant --region $AWS_REGION
   
   # Build and tag image
   docker build -t ai-code-assistant .
   docker tag ai-code-assistant:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/ai-code-assistant:latest
   
   # Push image
   docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/ai-code-assistant:latest
   ```

2. **Update ECS task definition**:
   - Edit `ecs-task-definition.json` with your AWS account ID and region
   - Register the task definition:
     ```bash
     aws ecs register-task-definition --cli-input-json file://ecs-task-definition.json
     ```

3. **Create ECS service**:
   ```bash
   aws ecs create-service \
     --cluster your-cluster-name \
     --service-name ai-code-assistant \
     --task-definition ai-code-assistant:1 \
     --desired-count 2 \
     --launch-type FARGATE \
     --network-configuration "awsvpcConfiguration={subnets=[subnet-xxx,subnet-yyy],securityGroups=[sg-xxx],assignPublicIp=ENABLED}"
   ```

### Method 4: EC2 Deployment

1. **Launch an EC2 instance** with Docker installed

2. **Copy and run the deployment script**:
   ```bash
   scp docker-run-ec2.sh ec2-user@your-ec2-ip:~/
   ssh ec2-user@your-ec2-ip
   chmod +x docker-run-ec2.sh
   ./docker-run-ec2.sh
   ```

### Method 5: Elastic Beanstalk Deployment

1. **Update Dockerrun.aws.json** with your ECR image URI

2. **Create Elastic Beanstalk application**:
   ```bash
   eb init -p docker ai-code-assistant
   eb create ai-code-assistant-env
   eb deploy
   ```

## API Endpoints

- `POST /api/generate-code` - Generate code from description
- `POST /api/explain-code` - Explain existing code
- `POST /api/debug-code` - Debug and fix code issues
- `POST /api/optimize-code` - Optimize code for performance
- `GET /api/health` - Health check endpoint

## API Usage Examples

### Generate Code
```bash
curl -X POST http://localhost:3001/api/generate-code \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Create a function to check if a number is prime",
    "language": "python"
  }'
```

### Explain Code
```bash
curl -X POST http://localhost:3001/api/explain-code \
  -H "Content-Type: application/json" \
  -d '{
    "code": "const factorial = n => n <= 1 ? 1 : n * factorial(n - 1);",
    "language": "javascript"
  }'
```

## Security Considerations

1. **API Key Management**:
   - Store API keys in AWS Secrets Manager for production
   - Never commit API keys to version control
   - Use environment variables for local development

2. **Network Security**:
   - Use HTTPS in production (add SSL certificate to ALB)
   - Implement rate limiting to prevent abuse
   - Configure security groups to restrict access

3. **Container Security**:
   - Run containers as non-root user
   - Regularly update base images
   - Enable ECR image scanning

## Monitoring

- CloudWatch Logs: `/ecs/ai-code-assistant`
- CloudWatch Metrics: ECS service and task metrics
- Application health: `/api/health` endpoint

## Troubleshooting

### Common Issues

1. **Container fails to start**:
   - Check CloudWatch logs
   - Verify environment variables
   - Ensure sufficient memory/CPU

2. **API requests failing**:
   - Check API key validity
   - Verify network connectivity
   - Review rate limits

3. **Build failures**:
   - Clear Docker cache: `docker system prune -a`
   - Check Node.js version compatibility
   - Verify npm dependencies

## Cost Optimization

1. Use Fargate Spot for non-critical workloads (70% cost savings)
2. Implement auto-scaling based on CPU/memory metrics
3. Use CloudFront CDN for static assets
4. Set appropriate CloudWatch log retention periods

## Contributing

Feel free to submit issues and enhancement requests!

## License

MIT License

## Support

For issues or questions, please create an issue in the repository.

---

Built with ❤️ using React, Node.js, and Google Gemini AI