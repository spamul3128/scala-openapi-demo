#!/bin/bash

# User Management API - Build Script
# This script builds the Docker image for the application

set -e

echo "================================"
echo "Building User Management API"
echo "================================"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}Error: Docker is not running. Please start Docker and try again.${NC}"
    exit 1
fi

# Parse command line arguments
IMAGE_NAME="user-management-api"
IMAGE_TAG="latest"
NO_CACHE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --no-cache)
            NO_CACHE="--no-cache"
            shift
            ;;
        --tag)
            IMAGE_TAG="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--no-cache] [--tag TAG]"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}Building Docker image: ${IMAGE_NAME}:${IMAGE_TAG}${NC}"

# Build the Docker image
docker build $NO_CACHE -t ${IMAGE_NAME}:${IMAGE_TAG} .

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Docker image built successfully!${NC}"
    echo -e "${GREEN}Image: ${IMAGE_NAME}:${IMAGE_TAG}${NC}"

    # Show image details
    echo ""
    echo "Image details:"
    docker images | grep ${IMAGE_NAME}

    echo ""
    echo -e "${BLUE}You can now run the application with:${NC}"
    echo "  docker run -p 8080:8080 ${IMAGE_NAME}:${IMAGE_TAG}"
    echo ""
    echo -e "${BLUE}Or use docker-compose:${NC}"
    echo "  docker-compose up"
else
    echo -e "${RED}✗ Docker image build failed!${NC}"
    exit 1
fi

