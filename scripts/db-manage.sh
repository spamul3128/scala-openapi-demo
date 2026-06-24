#!/bin/bash

# User Management API - Database Management Script
# This script provides utilities for database operations

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
DB_CONTAINER="user-management-db"
DB_NAME="userdb"
DB_USER="postgres"
DB_PASSWORD="postgres"

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR/.."

# Function to execute SQL command
exec_sql() {
    local sql="$1"
    docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME -c "$sql"
}

# Function to show help
show_help() {
    echo "User Management API - Database Management"
    echo ""
    echo "Usage: $0 COMMAND"
    echo ""
    echo "Commands:"
    echo "  status      Show database status"
    echo "  connect     Connect to database shell"
    echo "  backup      Backup database"
    echo "  restore     Restore database from backup"
    echo "  reset       Reset database (drops and recreates all tables)"
    echo "  seed        Seed database with sample data"
    echo "  query       Execute custom SQL query"
    echo "  help        Show this help message"
}

# Function to check if database container is running
check_db_running() {
    if ! docker ps | grep -q $DB_CONTAINER; then
        echo -e "${RED}Error: Database container is not running!${NC}"
        echo "Start it with: docker-compose up -d postgres"
        exit 1
    fi
}

# Command handling
case "${1:-help}" in
    status)
        check_db_running
        echo -e "${BLUE}Database Status:${NC}"
        echo ""
        docker exec $DB_CONTAINER psql -U $DB_USER -d $DB_NAME -c "\dt"
        echo ""
        echo -e "${BLUE}User count:${NC}"
        exec_sql "SELECT COUNT(*) FROM users;"
        ;;

    connect)
        check_db_running
        echo -e "${BLUE}Connecting to database...${NC}"
        docker exec -it $DB_CONTAINER psql -U $DB_USER -d $DB_NAME
        ;;

    backup)
        check_db_running
        BACKUP_FILE="backup-$(date +%Y%m%d-%H%M%S).sql"
        echo -e "${BLUE}Creating backup: $BACKUP_FILE${NC}"
        docker exec $DB_CONTAINER pg_dump -U $DB_USER $DB_NAME > "db/$BACKUP_FILE"
        echo -e "${GREEN}✓ Backup created successfully!${NC}"
        echo "Location: db/$BACKUP_FILE"
        ;;

    restore)
        check_db_running
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Please specify backup file${NC}"
            echo "Usage: $0 restore BACKUP_FILE"
            exit 1
        fi
        echo -e "${YELLOW}Restoring database from: $2${NC}"
        docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME < "$2"
        echo -e "${GREEN}✓ Database restored successfully!${NC}"
        ;;

    reset)
        check_db_running
        echo -e "${YELLOW}⚠ WARNING: This will delete all data!${NC}"
        read -p "Are you sure? (yes/no): " confirm
        if [ "$confirm" == "yes" ]; then
            echo -e "${BLUE}Resetting database...${NC}"
            docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME < "db/init.sql"
            echo -e "${GREEN}✓ Database reset successfully!${NC}"
        else
            echo "Operation cancelled."
        fi
        ;;

    seed)
        check_db_running
        echo -e "${BLUE}Seeding database with sample data...${NC}"
        exec_sql "INSERT INTO users (name, email, age) VALUES
            ('Sample User 1', 'sample1@example.com', 28),
            ('Sample User 2', 'sample2@example.com', 32),
            ('Sample User 3', 'sample3@example.com', 25)
            ON CONFLICT (email) DO NOTHING;"
        echo -e "${GREEN}✓ Sample data added successfully!${NC}"
        ;;

    query)
        check_db_running
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Please specify SQL query${NC}"
            echo "Usage: $0 query \"SELECT * FROM users;\""
            exit 1
        fi
        exec_sql "$2"
        ;;

    help|*)
        show_help
        ;;
esac

