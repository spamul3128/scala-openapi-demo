#!/bin/bash

# Complete Fix Verification Script
# Tests both compilation and Docker build fixes

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

clear
echo -e "${BLUE}╔═════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Complete Fix Verification                      ║${NC}"
echo -e "${BLUE}║  Testing: Compilation + Docker Build            ║${NC}"
echo -e "${BLUE}╚═════════════════════════════════════════════════╝${NC}"
echo ""

PASS=0
TOTAL=0

# Test 1: Check Scala compilation
echo -e "${BLUE}[1/5] Testing Scala compilation...${NC}"
TOTAL=$((TOTAL + 1))
if sbt compile > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Scala code compiles successfully${NC}"
    PASS=$((PASS + 1))
else
    echo -e "${RED}✗ Compilation failed${NC}"
fi
echo ""

# Test 2: Check Dockerfile syntax
echo -e "${BLUE}[2/5] Checking Dockerfile...${NC}"
TOTAL=$((TOTAL + 1))
if grep -q "eclipse-temurin:11-jre-jammy" Dockerfile && \
   grep -q "eclipse-temurin:11-jdk-jammy" Dockerfile && \
   grep -q "sbt clean compile package" Dockerfile; then
    echo -e "${GREEN}✓ Dockerfile updated correctly${NC}"
    echo "  • Using Eclipse Temurin images"
    echo "  • Using 'sbt package' (not 'sbt stage')"
    PASS=$((PASS + 1))
else
    echo -e "${RED}✗ Dockerfile has issues${NC}"
fi
echo ""

# Test 3: Docker daemon check
echo -e "${BLUE}[3/5] Checking Docker...${NC}"
TOTAL=$((TOTAL + 1))
if docker info > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Docker is running${NC}"
    PASS=$((PASS + 1))
else
    echo -e "${RED}✗ Docker is not running${NC}"
    echo "  Please start Docker Desktop"
fi
echo ""

# Test 4: Docker build test
echo -e "${BLUE}[4/5] Testing Docker build...${NC}"
TOTAL=$((TOTAL + 1))
echo "  (This may take a few minutes on first run)"
if docker build -t user-management-api:verify-test . > /tmp/docker-verify.log 2>&1; then
    echo -e "${GREEN}✓ Docker build successful!${NC}"
    SIZE=$(docker images user-management-api:verify-test --format "{{.Size}}")
    echo "  Image size: $SIZE"
    PASS=$((PASS + 1))
else
    echo -e "${RED}✗ Docker build failed${NC}"
    echo "  See /tmp/docker-verify.log for details"
    tail -20 /tmp/docker-verify.log
fi
echo ""

# Test 5: Verify image contents
echo -e "${BLUE}[5/5] Verifying image contents...${NC}"
TOTAL=$((TOTAL + 1))
if docker run --rm user-management-api:verify-test ls -l /app/app.jar > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Application JAR exists in image${NC}"
    docker run --rm user-management-api:verify-test ls -lh /app/app.jar
    PASS=$((PASS + 1))
else
    echo -e "${RED}✗ JAR not found in image${NC}"
fi
echo ""

# Summary
echo -e "${BLUE}═════════════════════════════════════════════════${NC}"
echo -e "${BLUE}Results: $PASS/$TOTAL tests passed${NC}"
echo -e "${BLUE}═════════════════════════════════════════════════${NC}"
echo ""

if [ $PASS -eq $TOTAL ]; then
    echo -e "${GREEN}╔═════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✓ ALL TESTS PASSED!                            ║${NC}"
    echo -e "${GREEN}╚═════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}Both issues have been fixed:${NC}"
    echo "  1. ✓ Compilation errors resolved (Cats Effect 3)"
    echo "  2. ✓ Docker image issue resolved (Eclipse Temurin)"
    echo "  3. ✓ Docker build issue resolved (sbt package)"
    echo ""
    echo -e "${BLUE}You can now:${NC}"
    echo "  • Start services: ${YELLOW}make start${NC}"
    echo "  • Test API:       ${YELLOW}make test${NC}"
    echo "  • View docs:      ${YELLOW}open http://localhost:8080/docs${NC}"
    echo ""
    echo -e "${GREEN}Everything is ready! 🚀${NC}"
    exit 0
else
    echo -e "${YELLOW}╔═════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║  ⚠ Some tests failed                            ║${NC}"
    echo -e "${YELLOW}╚═════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Passed: $PASS/$TOTAL"
    echo ""
    echo "Check the output above for details."
    exit 1
fi

