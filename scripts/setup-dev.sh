#!/bin/bash

# User Management API - Development Setup Script
# This script helps set up the development environment

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "================================"
echo "Development Environment Setup"
echo "================================"
echo ""

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR/.."

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
echo -e "${BLUE}Checking prerequisites...${NC}"
echo ""

# Check Java
if command_exists java; then
    JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}')
    echo -e "${GREEN}✓ Java found: $JAVA_VERSION${NC}"
else
    echo -e "${RED}✗ Java not found. Please install Java 8 or higher.${NC}"
    exit 1
fi

# Check SBT
if command_exists sbt; then
    echo -e "${GREEN}✓ SBT found${NC}"
else
    echo -e "${YELLOW}⚠ SBT not found. Installing SBT...${NC}"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        if command_exists brew; then
            brew install sbt
        else
            echo -e "${RED}Please install Homebrew first: https://brew.sh/${NC}"
            exit 1
        fi
    else
        echo -e "${RED}Please install SBT manually: https://www.scala-sbt.org/download.html${NC}"
        exit 1
    fi
fi

# Check Docker
if command_exists docker; then
    echo -e "${GREEN}✓ Docker found${NC}"
    if ! docker info > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠ Docker is not running. Please start Docker.${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Docker not found. Docker is optional but recommended.${NC}"
fi

# Check Docker Compose
if command_exists docker-compose; then
    echo -e "${GREEN}✓ Docker Compose found${NC}"
else
    echo -e "${YELLOW}⚠ Docker Compose not found. It's optional but recommended.${NC}"
fi

echo ""
echo -e "${BLUE}Setting up project...${NC}"
echo ""

# Clean and compile
echo -e "${BLUE}Cleaning project...${NC}"
sbt clean

echo ""
echo -e "${BLUE}Downloading dependencies...${NC}"
sbt update

echo ""
echo -e "${BLUE}Compiling project...${NC}"
sbt compile

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}================================${NC}"
    echo -e "${GREEN}Setup completed successfully!${NC}"
    echo -e "${GREEN}================================${NC}"
    echo ""
    echo -e "${BLUE}Next steps:${NC}"
    echo ""
    echo "1. Start the application (in-memory mode):"
    echo "   sbt run"
    echo ""
    echo "2. Or with database support:"
    echo "   sbt 'runMain com.example.MainDB'"
    echo ""
    echo "3. Or use Docker Compose (includes PostgreSQL):"
    echo "   ./scripts/start.sh"
    echo ""
    echo "4. Access the API:"
    echo "   http://localhost:8080/users"
    echo ""
    echo "5. Access Swagger UI:"
    echo "   http://localhost:8080/docs"
    echo ""
    echo "For more information, see README.md"
else
    echo ""
    echo -e "${RED}Setup failed. Please check the errors above.${NC}"
    exit 1
fi

