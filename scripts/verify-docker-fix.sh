#!/bin/bash

# Verification script for Docker fixes
# Run this to verify everything is working after the image updates

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Docker Image Fix Verification        ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Check Docker is running
echo -e "${BLUE}[1/4] Checking Docker...${NC}"
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}✗ Docker is not running${NC}"
    echo "Please start Docker Desktop and try again."
    exit 1
fi
echo -e "${GREEN}✓ Docker is running${NC}"
echo ""

# Check Dockerfile
echo -e "${BLUE}[2/4] Checking Dockerfile...${NC}"
if grep -q "eclipse-temurin:11-jre-jammy" Dockerfile; then
    echo -e "${GREEN}✓ Runtime image updated to Eclipse Temurin${NC}"
else
    echo -e "${RED}✗ Dockerfile not updated${NC}"
    exit 1
fi

if grep -q "eclipse-temurin:11-jdk-jammy" Dockerfile; then
    echo -e "${GREEN}✓ Builder image updated to Eclipse Temurin${NC}"
else
    echo -e "${RED}✗ Builder image not updated${NC}"
    exit 1
fi
echo ""

# Test docker build
echo -e "${BLUE}[3/4] Testing Docker build (this may take 5-10 minutes on first run)...${NC}"
echo "Building image..."
if docker build -t user-management-api:test . > /tmp/docker-build.log 2>&1; then
    echo -e "${GREEN}✓ Docker build successful!${NC}"

    # Show image size
    SIZE=$(docker images user-management-api:test --format "{{.Size}}")
    echo "  Image size: $SIZE"
else
    echo -e "${RED}✗ Docker build failed${NC}"
    echo "See /tmp/docker-build.log for details"
    tail -20 /tmp/docker-build.log
    exit 1
fi
echo ""

# Verify base images
echo -e "${BLUE}[4/4] Verifying base images...${NC}"
if docker images | grep -q eclipse-temurin; then
    echo -e "${GREEN}✓ Eclipse Temurin images downloaded${NC}"
    docker images | grep eclipse-temurin
else
    echo -e "${YELLOW}⚠ Eclipse Temurin images not found (they may have been cleaned up)${NC}"
fi
echo ""

# Summary
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  All Checks Passed!                    ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}What was fixed:${NC}"
echo "  • Updated from deprecated openjdk images"
echo "  • Now using Eclipse Temurin (official OpenJDK)"
echo "  • Builder: eclipse-temurin:11-jdk-jammy"
echo "  • Runtime: eclipse-temurin:11-jre-jammy"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "  1. Start services: make start"
echo "  2. Or: docker-compose up -d"
echo "  3. Test API: make test"
echo ""
echo -e "${GREEN}Docker build is working! 🚀${NC}"

