#!/bin/bash

# User Management API - Stop Script
# This script stops the application and cleans up containers

set -e

echo "================================"
echo "Stopping User Management API"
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

# Check if docker-compose.yml exists
if [ ! -f "docker-compose.yml" ]; then
    echo -e "${RED}Error: docker-compose.yml not found!${NC}"
    exit 1
fi

# Parse command line arguments
REMOVE_VOLUMES=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --clean|-c)
            REMOVE_VOLUMES="-v"
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --clean,-c   Remove volumes (deletes all data)"
            echo "  --help,-h    Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}Stopping services...${NC}"

# Stop services
docker-compose down $REMOVE_VOLUMES

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ Services stopped successfully!${NC}"

    if [ -n "$REMOVE_VOLUMES" ]; then
        echo -e "${YELLOW}⚠ All data volumes have been removed${NC}"
    else
        echo -e "${BLUE}Data volumes preserved. Use --clean to remove all data${NC}"
    fi
else
    echo -e "${RED}✗ Failed to stop services!${NC}"
    exit 1
fi

