# Multi-stage build for optimized production image
# Stage 1: Build React frontend
FROM node:18-alpine as frontend-build

WORKDIR /app/client

# Copy frontend package files
COPY client/package.json ./

# Install dependencies and build
COPY client/ ./
RUN npm install && npm run build

# Stage 2: Setup Node.js backend with built frontend
FROM node:18-alpine

WORKDIR /app

# Install dumb-init for proper signal handling
RUN apk add --no-cache dumb-init

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

# Copy backend package files
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# Copy backend source
COPY server.js .
COPY .env .

# Copy built frontend from previous stage
COPY --from=frontend-build /app/client/build ./client/build

# Change ownership to nodejs user
RUN chown -R nodejs:nodejs /app

# Switch to non-root user
USER nodejs

# Expose port
EXPOSE 3001

# Use dumb-init to handle signals properly
ENTRYPOINT ["dumb-init", "--"]

# Start the application
CMD ["node", "server.js"]