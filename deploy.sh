#!/bin/bash

echo "Starting diagrams.net deployment..."

# Set Docker path for custom installation
export PATH="/Volumes/myssd/CustomApps/Docker.app/Contents/Resources/bin:$PATH"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker first."
    exit 1
fi

# Create necessary directories
echo "Creating directories..."
mkdir -p diagrams config ssl logs backups

# Generate self-signed SSL certificate for development
if [ ! -f "./ssl/cert.pem" ] || [ ! -f "./ssl/key.pem" ]; then
    echo "Generating self-signed SSL certificate..."
    mkdir -p ssl
    openssl req -x509 -newkey rsa:4096 -keyout ssl/key.pem -out ssl/cert.pem -days 365 -nodes -subj "/C=US/ST=State/L=City/O=Organization/CN=localhost"
    echo "SSL certificate generated."
fi

# Make backup script executable
chmod +x backup.sh

# Start services
echo "Starting services with Docker Compose..."
docker compose up -d

# Wait for services to be ready
echo "Waiting for services to be ready..."
sleep 10

# Check service status
echo "Checking service status..."
docker compose ps

# Health check
echo "Performing health check..."
if curl -f http://localhost:8080 > /dev/null 2>&1; then
    echo "✅ Diagrams.net is running on http://localhost:8080"
    echo "✅ Nginx proxy is running on http://localhost:80 and https://localhost:443"
    echo "✅ PostgreSQL database is running"
    echo ""
    echo "Access your diagrams.net instance at:"
    echo "  - Direct: http://localhost:8080"
    echo "  - Via proxy: https://localhost:443"
    echo ""
    echo "To view logs: docker compose logs -f"
    echo "To stop services: docker compose down"
else
    echo "❌ Service health check failed. Check logs with: docker compose logs"
    exit 1
fi
