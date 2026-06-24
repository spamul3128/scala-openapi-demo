#!/bin/bash

# User Management API - Test Script
# This script runs automated tests against the API

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
API_URL="${API_URL:-http://localhost:8080}"
MAX_RETRIES=30
RETRY_DELAY=2

echo "================================"
echo "Testing User Management API"
echo "================================"
echo ""

# Function to check if API is ready
check_api_ready() {
    local retries=0
    echo -e "${BLUE}Waiting for API to be ready...${NC}"

    while [ $retries -lt $MAX_RETRIES ]; do
        if curl -s -o /dev/null -w "%{http_code}" "$API_URL/users" | grep -q "200"; then
            echo -e "${GREEN}✓ API is ready!${NC}"
            return 0
        fi

        retries=$((retries + 1))
        echo "Attempt $retries/$MAX_RETRIES - API not ready yet..."
        sleep $RETRY_DELAY
    done

    echo -e "${RED}✗ API failed to become ready after $MAX_RETRIES attempts${NC}"
    return 1
}

# Function to run a test
run_test() {
    local test_name="$1"
    local expected_status="$2"
    local curl_cmd="$3"

    echo -e "${BLUE}Testing: ${test_name}${NC}"

    response=$(eval $curl_cmd)
    actual_status=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n-1)

    if [ "$actual_status" == "$expected_status" ]; then
        echo -e "${GREEN}✓ PASS${NC} - Status: $actual_status"
        echo "  Response: $body"
    else
        echo -e "${RED}✗ FAIL${NC} - Expected: $expected_status, Got: $actual_status"
        echo "  Response: $body"
        return 1
    fi
    echo ""
}

# Check if API is ready
if ! check_api_ready; then
    echo -e "${RED}Cannot proceed with tests - API is not available${NC}"
    exit 1
fi

echo ""
echo -e "${BLUE}Running API tests...${NC}"
echo ""

# Test 1: List all users
run_test "GET /users - List all users" \
    "200" \
    "curl -s -w '\n%{http_code}' '$API_URL/users'"

# Test 2: Get user by ID
run_test "GET /users/1 - Get specific user" \
    "200" \
    "curl -s -w '\n%{http_code}' '$API_URL/users/1'"

# Test 3: Create new user
run_test "POST /users - Create new user" \
    "201" \
    "curl -s -w '\n%{http_code}' -X POST '$API_URL/users' -H 'Content-Type: application/json' -d '{\"name\":\"Test User\",\"email\":\"test@example.com\",\"age\":25}'"

# Test 4: Update user
run_test "PUT /users/1 - Update user" \
    "200" \
    "curl -s -w '\n%{http_code}' -X PUT '$API_URL/users/1' -H 'Content-Type: application/json' -d '{\"name\":\"Updated User\",\"email\":\"updated@example.com\",\"age\":30}'"

# Test 5: Get non-existent user
run_test "GET /users/99999 - Non-existent user" \
    "404" \
    "curl -s -w '\n%{http_code}' '$API_URL/users/99999'"

# Test 6: Delete user
run_test "DELETE /users/2 - Delete user" \
    "204" \
    "curl -s -w '\n%{http_code}' -X DELETE '$API_URL/users/2'"

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}All tests completed!${NC}"
echo -e "${GREEN}================================${NC}"

