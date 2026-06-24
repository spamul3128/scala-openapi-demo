# Makefile for User Management API
# Provides convenient shortcuts for common commands

.PHONY: help setup build start stop restart logs test clean db-status db-connect db-backup db-seed compile run docker-build docker-up docker-down

# Default target
.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)User Management API - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(BLUE)For more details, see:$(NC)"
	@echo "  - SCRIPTS.md - Detailed script documentation"
	@echo "  - DOCKER.md  - Docker deployment guide"
	@echo "  - README.md  - Project overview"

## Development Commands

setup: ## Setup development environment
	./scripts/setup-dev.sh

compile: ## Compile the project
	sbt compile

run: ## Run the application (in-memory mode)
	sbt run

run-db: ## Run the application with database support
	sbt "runMain com.example.MainDB"

test: ## Run automated API tests
	./scripts/test-api.sh

clean: ## Clean build artifacts
	sbt clean

## Docker Commands

docker-build: ## Build Docker image
	./scripts/build-docker.sh

docker-up: ## Start all Docker services
	./scripts/start.sh

docker-down: ## Stop all Docker services
	./scripts/stop.sh

docker-restart: ## Restart Docker services
	./scripts/stop.sh && ./scripts/start.sh

docker-logs: ## View Docker container logs
	./scripts/logs.sh

docker-clean: ## Stop services and remove all data
	./scripts/stop.sh --clean

## Shortcuts (same as docker commands)

build: docker-build ## Alias for docker-build

start: docker-up ## Alias for docker-up

stop: docker-down ## Alias for docker-down

restart: docker-restart ## Alias for docker-restart

logs: docker-logs ## Alias for docker-logs

## Database Commands

db-status: ## Show database status
	./scripts/db-manage.sh status

db-connect: ## Connect to database shell
	./scripts/db-manage.sh connect

db-backup: ## Create database backup
	./scripts/db-manage.sh backup

db-restore: ## Restore database from backup (requires BACKUP_FILE variable)
	@if [ -z "$(BACKUP_FILE)" ]; then \
		echo "Error: Please specify BACKUP_FILE variable"; \
		echo "Usage: make db-restore BACKUP_FILE=db/backup-20260611-120000.sql"; \
		exit 1; \
	fi
	./scripts/db-manage.sh restore $(BACKUP_FILE)

db-reset: ## Reset database (WARNING: deletes all data)
	./scripts/db-manage.sh reset

db-seed: ## Seed database with test data
	./scripts/db-manage.sh seed

db-query: ## Execute SQL query (requires QUERY variable)
	@if [ -z "$(QUERY)" ]; then \
		echo "Error: Please specify QUERY variable"; \
		echo "Usage: make db-query QUERY='SELECT * FROM users;'"; \
		exit 1; \
	fi
	./scripts/db-manage.sh query "$(QUERY)"

## Integration Commands

all: setup compile docker-build docker-up test ## Complete setup and test

dev: docker-up logs ## Start services and show logs

quick-test: docker-up test docker-down ## Quick test cycle

rebuild: docker-down docker-build docker-up ## Clean rebuild and restart

## Information Commands

urls: ## Display service URLs
	@echo "$(BLUE)Service URLs:$(NC)"
	@echo "  API:        http://localhost:8080"
	@echo "  Swagger UI: http://localhost:8080/docs"
	@echo "  PgAdmin:    http://localhost:5050"
	@echo ""
	@echo "$(BLUE)PgAdmin Credentials:$(NC)"
	@echo "  Email:      admin@example.com"
	@echo "  Password:   admin"

status: ## Show status of all services
	@docker-compose ps

ps: status ## Alias for status

