#!/bin/bash
# Quick Start Script for Scala OpenAPI Demo

echo "================================"
echo "Scala OpenAPI Demo - Quick Start"
echo "================================"
echo ""

# Function to check if a port is in use
check_port() {
    lsof -i :8080 >/dev/null 2>&1
    return $?
}

show_menu() {
    echo "What would you like to do?"
    echo ""
    echo "1) Compile the project"
    echo "2) Generate OpenAPI YAML specification"
    echo "3) Run the API server (http://localhost:8080)"
    echo "4) Test API endpoints (requires server running)"
    echo "5) Open Swagger UI in browser"
    echo "6) View generated OpenAPI YAML"
    echo "7) Clean build artifacts"
    echo "8) Exit"
    echo ""
    read -p "Enter your choice (1-8): " choice

    case $choice in
        1)
            echo "Compiling..."
            sbt compile
            ;;
        2)
            echo "Generating OpenAPI specification..."
            sbt "runMain com.example.OpenAPIGenerator"
            echo ""
            echo "✅ OpenAPI spec generated to: openapi.yaml"
            ;;
        3)
            if check_port; then
                echo "⚠️  Port 8080 is already in use. Please stop the existing server first."
            else
                echo "Starting server on http://localhost:8080"
                echo "Swagger UI: http://localhost:8080/docs"
                echo ""
                echo "Press Ctrl+C to stop the server"
                sbt run
            fi
            ;;
        4)
            if ! check_port; then
                echo "❌ Server is not running. Please start the server first (option 3)."
            else
                echo ""
                echo "Testing API endpoints..."
                echo ""

                echo "1. GET /users - List all users:"
                curl -s http://localhost:8080/users | jq .
                echo ""

                echo "2. GET /users/1 - Get specific user:"
                curl -s http://localhost:8080/users/1 | jq .
                echo ""

                echo "3. POST /users - Create new user:"
                curl -s -X POST http://localhost:8080/users \
                  -H "Content-Type: application/json" \
                  -d '{"name":"Jane Doe","email":"jane@example.com","age":32}' | jq .
                echo ""

                echo "4. GET /users - Verify new user added:"
                curl -s http://localhost:8080/users | jq .
                echo ""
            fi
            ;;
        5)
            if check_port; then
                echo "Opening Swagger UI..."
                open http://localhost:8080/docs 2>/dev/null || \
                xdg-open http://localhost:8080/docs 2>/dev/null || \
                echo "Please open http://localhost:8080/docs in your browser"
            else
                echo "❌ Server is not running. Please start the server first (option 3)."
            fi
            ;;
        6)
            if [ -f openapi.yaml ]; then
                echo "=== OpenAPI Specification ==="
                cat openapi.yaml
            else
                echo "❌ openapi.yaml not found. Please generate it first (option 2)."
            fi
            ;;
        7)
            echo "Cleaning build artifacts..."
            sbt clean
            rm -f openapi.yaml
            echo "✅ Clean complete"
            ;;
        8)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid choice. Please enter 1-8."
            ;;
    esac

    echo ""
    read -p "Press Enter to continue..."
    show_menu
}

# Start the menu
cd "$(dirname "$0")"
show_menu

