#!/bin/bash

# User Management API - View Logs Script
# This script displays logs from running containers

set -e

# Colors for output
BLUE='\033[0;34m'
RED='\033[0;31m'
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
SERVICE=""
FOLLOW="-f"
TAIL="100"

while [[ $# -gt 0 ]]; do
    case $1 in
        --service|-s)
            SERVICE="$2"
            shift 2
            ;;
        --no-follow)
            FOLLOW=""
            shift
            ;;
        --tail|-n)
            TAIL="$2"
            shift 2
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --service,-s SERVICE  Show logs for specific service (app, postgres, pgadmin)"
            echo "  --no-follow          Don't follow log output"
            echo "  --tail,-n NUMBER     Number of lines to show (default: 100)"
            echo "  --help,-h           Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}Viewing logs...${NC}"
echo ""

# View logs
if [ -n "$SERVICE" ]; then
    docker-compose logs $FOLLOW --tail=$TAIL $SERVICE
else
    docker-compose logs $FOLLOW --tail=$TAIL
fi

