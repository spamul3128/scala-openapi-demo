# Docker Guide for User Management API

## Overview

This guide covers Docker deployment of the User Management API with PostgreSQL database support.

## Quick Start

### Option 1: Docker Compose (Recommended)

Start all services (API + PostgreSQL + PgAdmin):

```bash
./scripts/start.sh
```

Stop all services:

```bash
./scripts/stop.sh
```

### Option 2: Manual Docker Build

Build the Docker image:

```bash
./scripts/build-docker.sh
```

Run with Docker:

```bash
docker run -p 8080:8080 user-management-api:latest
```

## Docker Compose Services

### Services Included

1. **app** - The Scala API application
   - Port: 8080
   - Depends on PostgreSQL
   - Auto-restarts on failure

2. **postgres** - PostgreSQL 15 database
   - Port: 5432
   - Persistent volume for data
   - Auto-initializes schema on first run

3. **pgadmin** - Database management UI
   - Port: 5050
   - Credentials: admin@example.com / admin

## Architecture

```
┌─────────────────────────────────────────┐
│          Docker Network                  │
│                                          │
│  ┌──────────────┐    ┌──────────────┐  │
│  │              │    │              │  │
│  │   Scala API  │───▶│  PostgreSQL  │  │
│  │   (Port 8080)│    │  (Port 5432) │  │
│  │              │    │              │  │
│  └──────────────┘    └──────────────┘  │
│         │                    │          │
│         │            ┌───────┴───────┐  │
│         │            │   PgAdmin     │  │
│         │            │  (Port 5050)  │  │
│         │            └───────────────┘  │
└─────────┼────────────────────┼──────────┘
          │                    │
          ▼                    ▼
    localhost:8080       localhost:5050
```

## Environment Variables

### Application (app)

| Variable | Default | Description |
|----------|---------|-------------|
| DB_HOST | postgres | PostgreSQL host |
| DB_PORT | 5432 | PostgreSQL port |
| DB_NAME | userdb | Database name |
| DB_USER | postgres | Database user |
| DB_PASSWORD | postgres | Database password |
| SERVER_PORT | 8080 | API server port |
| JAVA_OPTS | -Xmx512m -Xms256m | JVM options |

### Database (postgres)

| Variable | Default | Description |
|----------|---------|-------------|
| POSTGRES_DB | userdb | Database name |
| POSTGRES_USER | postgres | Database user |
| POSTGRES_PASSWORD | postgres | Database password |

### PgAdmin (pgadmin)

| Variable | Default | Description |
|----------|---------|-------------|
| PGADMIN_DEFAULT_EMAIL | admin@example.com | Login email |
| PGADMIN_DEFAULT_PASSWORD | admin | Login password |

## Customizing Configuration

### Override Environment Variables

Create a `.env` file in the project root:

```env
# Database
DB_PASSWORD=my_secure_password
POSTGRES_PASSWORD=my_secure_password

# JVM
JAVA_OPTS=-Xmx1g -Xms512m

# PgAdmin
PGADMIN_DEFAULT_EMAIL=your-email@example.com
PGADMIN_DEFAULT_PASSWORD=your-password
```

Then start with:

```bash
docker-compose up -d
```

### Custom docker-compose Override

Create `docker-compose.override.yml`:

```yaml
version: '3.8'

services:
  app:
    environment:
      JAVA_OPTS: "-Xmx1g -Xms512m"
    ports:
      - "9090:8080"  # Different host port
```

## Common Operations

### View Logs

All services:
```bash
./scripts/logs.sh
```

Specific service:
```bash
./scripts/logs.sh --service app
./scripts/logs.sh --service postgres
```

Without following:
```bash
./scripts/logs.sh --no-follow
```

### Database Management

Check database status:
```bash
./scripts/db-manage.sh status
```

Connect to database:
```bash
./scripts/db-manage.sh connect
```

Backup database:
```bash
./scripts/db-manage.sh backup
```

Restore from backup:
```bash
./scripts/db-manage.sh restore db/backup-20260611-120000.sql
```

Reset database (WARNING: deletes all data):
```bash
./scripts/db-manage.sh reset
```

Add sample data:
```bash
./scripts/db-manage.sh seed
```

Execute custom query:
```bash
./scripts/db-manage.sh query "SELECT * FROM users;"
```

### Scale Services

Run multiple API instances:
```bash
docker-compose up -d --scale app=3
```

### Update Application

Rebuild and restart:
```bash
docker-compose up -d --build
```

Or:
```bash
./scripts/start.sh --build
```

### Clean Up

Stop and remove containers:
```bash
docker-compose down
```

Stop and remove everything including volumes (deletes data):
```bash
./scripts/stop.sh --clean
```

Or:
```bash
docker-compose down -v
```

## Accessing Services

### API Endpoints

- **API Base URL**: http://localhost:8080
- **Swagger UI**: http://localhost:8080/docs
- **Health Check**: http://localhost:8080/users

### Database

**Via psql (from host)**:
```bash
psql -h localhost -p 5432 -U postgres -d userdb
```

**Via PgAdmin**:
1. Open http://localhost:5050
2. Login with admin@example.com / admin
3. Add server:
   - Name: user-management-db
   - Host: postgres
   - Port: 5432
   - Username: postgres
   - Password: postgres

**Via Docker exec**:
```bash
docker exec -it user-management-db psql -U postgres -d userdb
```

## Health Checks

Both services have health checks configured:

### Application Health Check
```bash
curl http://localhost:8080/users
```

Expected: HTTP 200 with user list

### Database Health Check
```bash
docker exec user-management-db pg_isready -U postgres
```

Expected: `accepting connections`

### Check Health Status
```bash
docker-compose ps
```

Look for "healthy" status

## Troubleshooting

### API Not Starting

1. Check if database is ready:
   ```bash
   docker-compose ps postgres
   ```

2. View API logs:
   ```bash
   docker-compose logs app
   ```

3. Verify database connection:
   ```bash
   docker exec user-management-db psql -U postgres -d userdb -c "SELECT 1;"
   ```

### Database Connection Issues

1. Check database is running:
   ```bash
   docker-compose ps postgres
   ```

2. Test connection from app container:
   ```bash
   docker exec user-management-api nc -zv postgres 5432
   ```

3. Check environment variables:
   ```bash
   docker exec user-management-api env | grep DB_
   ```

### Port Already in Use

If port 8080 or 5432 is already in use:

1. Stop conflicting service
2. Or change port in docker-compose.yml:
   ```yaml
   ports:
     - "8081:8080"  # Use 8081 on host
   ```

### Permission Denied

If you get permission errors on scripts:
```bash
chmod +x scripts/*.sh
```

### Out of Memory

If application crashes with OOM:

1. Increase memory in docker-compose.yml:
   ```yaml
   environment:
     JAVA_OPTS: "-Xmx1g -Xms512m"
   ```

2. Or increase Docker desktop memory limit

### Database Schema Not Initialized

Reinitialize manually:
```bash
./scripts/db-manage.sh reset
```

## Production Deployment

### Security Considerations

1. **Change default passwords**:
   ```yaml
   environment:
     DB_PASSWORD: ${DB_PASSWORD}  # Use secrets
   ```

2. **Don't expose PostgreSQL port** (remove from ports section)

3. **Use secrets management**:
   ```yaml
   secrets:
     db_password:
       external: true
   ```

4. **Enable SSL/TLS** for database connections

5. **Use non-root user** (already configured in Dockerfile)

### Performance Tuning

1. **Increase connection pool**:
   ```env
   DB_POOL_SIZE=20
   ```

2. **Tune JVM**:
   ```env
   JAVA_OPTS=-Xmx2g -Xms1g -XX:+UseG1GC
   ```

3. **Configure PostgreSQL**:
   ```yaml
   command:
     - postgres
     - -c
     - max_connections=200
     - -c
     - shared_buffers=256MB
   ```

### Monitoring

Add monitoring services to docker-compose.yml:

```yaml
  prometheus:
    image: prom/prometheus
    ports:
      - "9090:9090"
    
  grafana:
    image: grafana/grafana
    ports:
      - "3000:3000"
```

## Multi-Stage Build Details

The Dockerfile uses a multi-stage build:

### Stage 1: Builder
- Base: `hseeberger/scala-sbt`
- Compiles Scala code
- Creates JAR file
- ~2GB image size

### Stage 2: Runtime
- Base: `openjdk:11-jre-slim`
- Copies only JAR and resources
- Installs minimal utilities
- ~300MB final image size

### Build Arguments

Customize build:
```bash
docker build \
  --build-arg SCALA_VERSION=2.13 \
  --build-arg SBT_VERSION=1.9.7 \
  -t user-management-api:custom .
```

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Build and Push Docker Image

on:
  push:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Build Docker image
        run: docker build -t myapp:${{ github.sha }} .
      
      - name: Run tests
        run: |
          docker-compose up -d
          sleep 10
          ./scripts/test-api.sh
          docker-compose down
      
      - name: Push to registry
        run: |
          echo ${{ secrets.DOCKER_PASSWORD }} | docker login -u ${{ secrets.DOCKER_USERNAME }} --password-stdin
          docker push myapp:${{ github.sha }}
```

## Backup and Restore

### Automated Backups

Create a backup cron job:

```bash
# Add to crontab
0 2 * * * /path/to/project/scripts/db-manage.sh backup
```

### Restore Process

1. Stop application:
   ```bash
   docker-compose stop app
   ```

2. Restore backup:
   ```bash
   ./scripts/db-manage.sh restore db/backup-20260611-120000.sql
   ```

3. Start application:
   ```bash
   docker-compose start app
   ```

## Resource Limits

Add resource limits in docker-compose.yml:

```yaml
services:
  app:
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 1G
        reservations:
          cpus: '0.5'
          memory: 512M
  
  postgres:
    deploy:
      resources:
        limits:
          cpus: '2.0'
          memory: 2G
```

## Useful Commands Reference

```bash
# Start services
./scripts/start.sh
./scripts/start.sh --build  # with rebuild
./scripts/start.sh -f       # foreground mode

# Stop services
./scripts/stop.sh
./scripts/stop.sh --clean   # remove volumes

# View logs
./scripts/logs.sh
./scripts/logs.sh -s app    # app only
./scripts/logs.sh --no-follow --tail 50

# Database
./scripts/db-manage.sh status
./scripts/db-manage.sh connect
./scripts/db-manage.sh backup
./scripts/db-manage.sh seed

# Testing
./scripts/test-api.sh

# Build image
./scripts/build-docker.sh
./scripts/build-docker.sh --no-cache
./scripts/build-docker.sh --tag v1.0.0

# Docker commands
docker-compose ps              # List services
docker-compose logs -f app     # Follow app logs
docker-compose exec app bash   # Shell into container
docker-compose restart app     # Restart service
```

## Support and Documentation

- API Documentation: http://localhost:8080/docs
- Postman Collection: `postman/README.md`
- Main README: `README.md`
- Shell Scripts: `scripts/`

For issues, check logs first:
```bash
./scripts/logs.sh
```

