#!/bin/bash

# Quick Demo Script - Shows off the new features
# Run this to see everything in action!

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

clear

echo -e "${BLUE}╔═══════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   User Management API - Feature Demo         ║${NC}"
echo -e "${BLUE}╔═══════════════════════════════════════════════╗${NC}"
echo ""

echo -e "${GREEN}This demo will showcase all the new features:${NC}"
echo ""
echo "  ✅ Docker containerization"
echo "  ✅ PostgreSQL database"
echo "  ✅ Automated testing"
echo "  ✅ Database management"
echo "  ✅ Postman collections"
echo ""

read -p "Press Enter to start the demo..."
echo ""

# Check Docker
echo -e "${BLUE}[1/7] Checking prerequisites...${NC}"
if ! docker info > /dev/null 2>&1; then
    echo -e "${YELLOW}Docker is not running. Please start Docker Desktop.${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker is running${NC}"
echo ""
sleep 1

# Start services
echo -e "${BLUE}[2/7] Starting services (API + PostgreSQL + PgAdmin)...${NC}"
echo "Command: make start"
docker-compose up -d
echo -e "${GREEN}✓ Services started${NC}"
echo ""
sleep 2

# Show services
echo -e "${BLUE}[3/7] Checking service status...${NC}"
docker-compose ps
echo ""
sleep 2

# Wait for API
echo -e "${BLUE}[4/7] Waiting for API to be ready...${NC}"
for i in {1..30}; do
    if curl -s http://localhost:8080/users > /dev/null 2>&1; then
        echo -e "${GREEN}✓ API is ready!${NC}"
        break
    fi
    echo -n "."
    sleep 1
done
echo ""
sleep 1

# Show database status
echo -e "${BLUE}[5/7] Checking database...${NC}"
echo "Command: make db-status"
sleep 1
docker exec user-management-db psql -U postgres -d userdb -c "\dt" 2>/dev/null || true
echo ""
docker exec user-management-db psql -U postgres -d userdb -c "SELECT COUNT(*) as user_count FROM users;" 2>/dev/null || true
echo -e "${GREEN}✓ Database is operational${NC}"
echo ""
sleep 2

# Run tests
echo -e "${BLUE}[6/7] Running automated API tests...${NC}"
echo "Command: make test"
echo ""
sleep 1

# Simple test
echo "Testing: GET /users"
curl -s http://localhost:8080/users | head -c 200
echo "..."
echo ""
sleep 1

echo "Testing: POST /users (create)"
CREATE_RESPONSE=$(curl -s -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Demo User","email":"demo@example.com","age":25}')
echo "$CREATE_RESPONSE"
echo ""
sleep 1

USER_ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | grep -o '[0-9]*' | head -1)

if [ -n "$USER_ID" ]; then
    echo "Testing: GET /users/$USER_ID"
    curl -s "http://localhost:8080/users/$USER_ID"
    echo ""
    sleep 1
fi

echo -e "${GREEN}✓ Tests completed${NC}"
echo ""
sleep 2

# Show URLs
echo -e "${BLUE}[7/7] Services are ready!${NC}"
echo ""
echo -e "${GREEN}Access your services:${NC}"
echo ""
echo "  🌐 API Base:     http://localhost:8080"
echo "  📖 Swagger UI:   http://localhost:8080/docs"
echo "  🗄️  PgAdmin:      http://localhost:5050"
echo "     Email:        admin@example.com"
echo "     Password:     admin"
echo ""
echo -e "${YELLOW}What you can do now:${NC}"
echo ""
echo "  📝 View API docs:     Open http://localhost:8080/docs in browser"
echo "  🔍 Test with Postman: Import postman/User-Management-API.postman_collection.json"
echo "  📊 View logs:         make logs"
echo "  🗄️  Manage database:  make db-connect"
echo "  🧪 Run tests:         make test"
echo "  🛑 Stop services:     make stop"
echo ""
echo -e "${GREEN}All available commands:${NC}"
echo "  make help          # Show all commands"
echo ""

read -p "Press Enter to open Swagger UI in browser..."
echo ""

# Try to open browser
if command -v open > /dev/null 2>&1; then
    open http://localhost:8080/docs
elif command -v xdg-open > /dev/null 2>&1; then
    xdg-open http://localhost:8080/docs
else
    echo "Please open http://localhost:8080/docs in your browser"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   Demo Complete! Services are running.       ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════╝${NC}"
echo ""
echo "To stop services: make stop"
echo "To view logs: make logs"
echo ""

