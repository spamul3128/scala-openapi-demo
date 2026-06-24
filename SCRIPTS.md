# Quick Reference Scripts Guide

This document provides a quick reference for all available scripts in the project.

## Available Scripts

All scripts are located in the `scripts/` directory and are executable (`chmod +x` already applied).

### 1. Development Setup

```bash
./scripts/setup-dev.sh
```

**Purpose**: Initial development environment setup
**Actions**:
- Checks prerequisites (Java, SBT, Docker)
- Cleans and compiles project
- Downloads all dependencies
- Validates setup

**When to use**: First time setup or after cloning the repository

---

### 2. Build Docker Image

```bash
./scripts/build-docker.sh [OPTIONS]
```

**Options**:
- `--no-cache`: Build without using cache
- `--tag TAG`: Tag the image (default: latest)

**Examples**:
```bash
./scripts/build-docker.sh                    # Standard build
./scripts/build-docker.sh --no-cache         # Clean build
./scripts/build-docker.sh --tag v1.0.0       # Custom tag
```

**Purpose**: Build Docker image for the application

---

### 3. Start Services

```bash
./scripts/start.sh [OPTIONS]
```

**Options**:
- `--build`: Rebuild images before starting
- `--foreground`, `-f`: Run in foreground (show logs)
- `--help`, `-h`: Show help

**Examples**:
```bash
./scripts/start.sh                    # Start all services
./scripts/start.sh --build            # Rebuild and start
./scripts/start.sh -f                 # Start with logs visible
```

**Purpose**: Start all services using docker-compose (API + PostgreSQL + PgAdmin)

**Services started**:
- API: http://localhost:8080
- Swagger UI: http://localhost:8080/docs
- PgAdmin: http://localhost:5050

---

### 4. Stop Services

```bash
./scripts/stop.sh [OPTIONS]
```

**Options**:
- `--clean`, `-c`: Remove volumes (deletes all data)
- `--help`, `-h`: Show help

**Examples**:
```bash
./scripts/stop.sh                     # Stop services, keep data
./scripts/stop.sh --clean             # Stop and delete all data
```

**Purpose**: Stop running services

---

### 5. View Logs

```bash
./scripts/logs.sh [OPTIONS]
```

**Options**:
- `--service SERVICE`, `-s SERVICE`: Show logs for specific service (app, postgres, pgadmin)
- `--no-follow`: Don't follow log output
- `--tail NUMBER`, `-n NUMBER`: Number of lines to show (default: 100)
- `--help`, `-h`: Show help

**Examples**:
```bash
./scripts/logs.sh                     # All services, follow mode
./scripts/logs.sh -s app              # Only app logs
./scripts/logs.sh --no-follow -n 50   # Last 50 lines, no follow
```

**Purpose**: View logs from Docker containers

---

### 6. Test API

```bash
./scripts/test-api.sh
```

**Environment Variables**:
- `API_URL`: Override API URL (default: http://localhost:8080)

**Examples**:
```bash
./scripts/test-api.sh                           # Test local API
API_URL=http://localhost:9090 ./scripts/test-api.sh  # Custom port
```

**Purpose**: Run automated API tests
**Tests**:
- List all users
- Get user by ID
- Create new user
- Update user
- Delete user
- Error handling (404)

---

### 7. Database Management

```bash
./scripts/db-manage.sh COMMAND [ARGS]
```

**Commands**:

#### status
```bash
./scripts/db-manage.sh status
```
Show database status and user count

#### connect
```bash
./scripts/db-manage.sh connect
```
Connect to PostgreSQL shell

#### backup
```bash
./scripts/db-manage.sh backup
```
Create database backup (saved to `db/backup-TIMESTAMP.sql`)

#### restore
```bash
./scripts/db-manage.sh restore BACKUP_FILE
```
Restore database from backup
**Example**: `./scripts/db-manage.sh restore db/backup-20260611-120000.sql`

#### reset
```bash
./scripts/db-manage.sh reset
```
Reset database (⚠️ WARNING: Deletes all data and recreates schema)

#### seed
```bash
./scripts/db-manage.sh seed
```
Add sample test data to database

#### query
```bash
./scripts/db-manage.sh query "SQL_QUERY"
```
Execute custom SQL query
**Example**: `./scripts/db-manage.sh query "SELECT * FROM users LIMIT 5;"`

#### help
```bash
./scripts/db-manage.sh help
```
Show help message

---

## Common Workflows

### 1. First Time Setup

```bash
# Clone repository
git clone <repository-url>
cd scala-openapi-demo

# Run setup (checks dependencies, compiles)
./scripts/setup-dev.sh

# Start services
./scripts/start.sh

# Test API
./scripts/test-api.sh
```

### 2. Daily Development

```bash
# Start services
./scripts/start.sh

# View logs while developing
./scripts/logs.sh -s app

# Make code changes...

# Rebuild and restart
./scripts/start.sh --build

# Test changes
./scripts/test-api.sh

# Stop when done
./scripts/stop.sh
```

### 3. Clean Restart

```bash
# Stop and remove all data
./scripts/stop.sh --clean

# Start fresh
./scripts/start.sh --build

# Seed with test data
./scripts/db-manage.sh seed
```

### 4. Debugging

```bash
# Check service status
docker-compose ps

# View logs
./scripts/logs.sh -s app

# Check database
./scripts/db-manage.sh status
./scripts/db-manage.sh connect

# Test database connection
./scripts/db-manage.sh query "SELECT COUNT(*) FROM users;"

# Check API health
curl http://localhost:8080/users
```

### 5. Production Deployment

```bash
# Build optimized image
./scripts/build-docker.sh --no-cache --tag v1.0.0

# Tag for registry
docker tag user-management-api:v1.0.0 myregistry/user-management-api:v1.0.0

# Push to registry
docker push myregistry/user-management-api:v1.0.0
```

### 6. Database Maintenance

```bash
# Create backup
./scripts/db-manage.sh backup

# View database status
./scripts/db-manage.sh status

# Add test data
./scripts/db-manage.sh seed

# Connect to database
./scripts/db-manage.sh connect

# Query data
./scripts/db-manage.sh query "SELECT name, email FROM users;"
```

### 7. Testing Workflow

```bash
# Start services
./scripts/start.sh

# Run automated tests
./scripts/test-api.sh

# Or use Postman collection
# Import: postman/User-Management-API.postman_collection.json

# Check test results in logs
./scripts/logs.sh --no-follow --tail 100
```

## Script Cheat Sheet

| Task | Command |
|------|---------|
| Setup dev environment | `./scripts/setup-dev.sh` |
| Build Docker image | `./scripts/build-docker.sh` |
| Start all services | `./scripts/start.sh` |
| Start with rebuild | `./scripts/start.sh --build` |
| Stop services | `./scripts/stop.sh` |
| Stop and clean | `./scripts/stop.sh --clean` |
| View all logs | `./scripts/logs.sh` |
| View app logs | `./scripts/logs.sh -s app` |
| Test API | `./scripts/test-api.sh` |
| DB status | `./scripts/db-manage.sh status` |
| DB connect | `./scripts/db-manage.sh connect` |
| DB backup | `./scripts/db-manage.sh backup` |
| DB seed | `./scripts/db-manage.sh seed` |
| Check services | `docker-compose ps` |
| Access Swagger UI | Open http://localhost:8080/docs |
| Access PgAdmin | Open http://localhost:5050 |

## Environment Variables

Scripts respect these environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| API_URL | http://localhost:8080 | API base URL for testing |
| DB_HOST | localhost/postgres | Database host |
| DB_PORT | 5432 | Database port |
| DB_NAME | userdb | Database name |
| DB_USER | postgres | Database user |
| DB_PASSWORD | postgres | Database password |
| DB_POOL_SIZE | 10 | Connection pool size |
| SERVER_PORT | 8080 | API server port |
| JAVA_OPTS | -Xmx512m -Xms256m | JVM options |

**Set environment variables**:
```bash
# Temporary (current session)
export DB_PASSWORD=mysecret

# Or create .env file
echo "DB_PASSWORD=mysecret" > .env
```

## Troubleshooting Scripts

### Permission Denied

```bash
chmod +x scripts/*.sh
```

### Script Not Found

```bash
# Make sure you're in project root
cd /path/to/scala-openapi-demo

# Use absolute or relative path
./scripts/start.sh
```

### Docker Not Running

```bash
# Check Docker status
docker info

# Start Docker Desktop
open -a Docker  # macOS
```

### Port Already in Use

```bash
# Find process using port
lsof -i :8080

# Kill process
kill -9 <PID>

# Or change port in docker-compose.yml
```

## Additional Resources

- **Docker Guide**: See `DOCKER.md` for detailed Docker documentation
- **Postman Guide**: See `postman/README.md` for API testing
- **Main README**: See `README.md` for project overview
- **Quick Start**: See `quickstart.sh` in project root

## Getting Help

Each script has a `--help` option:

```bash
./scripts/start.sh --help
./scripts/stop.sh --help
./scripts/logs.sh --help
./scripts/db-manage.sh help
```

For API documentation, visit: http://localhost:8080/docs

