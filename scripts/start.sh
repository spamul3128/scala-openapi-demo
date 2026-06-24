#!/bin/bash

# User Management API - Start Script
# This script starts the application with docker-compose

set -e

echo "================================"
echo "Starting User Management API"
echo "================================"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR/.."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}Error: Docker is not running. Please start Docker and try again.${NC}"
    exit 1
fi

# Check if docker-compose.yml exists
if [ ! -f "docker-compose.yml" ]; then
    echo -e "${RED}Error: docker-compose.yml not found!${NC}"
    exit 1
fi

# Parse command line arguments
BUILD=""
DETACH="-d"

while [[ $# -gt 0 ]]; do
    case $1 in
        --build)
            BUILD="--build"
            shift
            ;;
        --foreground|-f)
            DETACH=""
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --build         Build images before starting"
            echo "  --foreground,-f Run in foreground (show logs)"
            echo "  --help,-h       Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}Starting services with docker-compose...${NC}"

# Start services
docker-compose up $DETACH $BUILD

if [ $? -eq 0 ]; then
    if [ -n "$DETACH" ]; then
        echo ""
        echo -e "${GREEN}✓ Services started successfully!${NC}"
        echo ""
        echo "Services are running:"
        docker-compose ps
        echo ""
        echo -e "${BLUE}API is available at:${NC}"
        echo "  http://localhost:8080"
        echo ""
        echo -e "${BLUE}Swagger UI is available at:${NC}"
        echo "  http://localhost:8080/docs"
        echo ""
        echo -e "${BLUE}PgAdmin is available at:${NC}"
        echo "  http://localhost:5050"
        echo "  Email: admin@example.com"
        echo "  Password: admin"
        echo ""
        echo -e "${YELLOW}To view logs:${NC}"
        echo "  docker-compose logs -f"
        echo ""
        echo -e "${YELLOW}To stop services:${NC}"
        echo "  docker-compose down"
    fi
else
    echo -e "${RED}✗ Failed to start services!${NC}"
    exit 1
fi

