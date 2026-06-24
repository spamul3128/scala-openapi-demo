# Getting Started Guide

## Welcome! 👋

This guide will help you get the User Management API up and running in minutes.

## Choose Your Path

### 🚀 Path 1: Docker (Recommended - Easiest)

**Best for**: Quick start, production-like environment, complete stack

**Requirements**: Docker Desktop installed

**Steps**:
```bash
# 1. Clone the repository
git clone <repository-url>
cd scala-openapi-demo

# 2. Start everything with one command
make start
# Or: ./scripts/start.sh

# 3. Wait ~30 seconds for services to start

# 4. Test the API
make test
# Or: ./scripts/test-api.sh
```

**That's it!** 🎉

**Access**:
- API: http://localhost:8080
- Swagger UI: http://localhost:8080/docs
- PgAdmin: http://localhost:5050 (admin@example.com / admin)

**What you get**:
- ✅ API server
- ✅ PostgreSQL database
- ✅ Database UI (PgAdmin)
- ✅ Sample data pre-loaded
- ✅ Health monitoring
- ✅ Automatic restarts

---

### 💻 Path 2: Local Development

**Best for**: Development, debugging, code changes

**Requirements**: Java 8+, SBT

**Steps**:

#### Step 1: Setup Environment
```bash
# Install prerequisites
# - Java: https://adoptopenjdk.net/
# - SBT: https://www.scala-sbt.org/download.html

# Clone and setup
git clone <repository-url>
cd scala-openapi-demo
make setup
# Or: ./scripts/setup-dev.sh
```

#### Step 2: Choose Storage Mode

**Option A: In-Memory Storage** (No database needed)
```bash
sbt run
# Or: make run
```

**Option B: PostgreSQL Database**
```bash
# Start PostgreSQL with Docker
docker-compose up -d postgres

# Run application
sbt "runMain com.example.MainDB"
# Or: make run-db
```

**Access**:
- API: http://localhost:8080
- Swagger UI: http://localhost:8080/docs

---

### 📱 Path 3: Testing with Postman

**Best for**: API testing, manual testing, test automation

**Steps**:

1. **Import collection**:
   - Open Postman
   - Click "Import"
   - Select `postman/User-Management-API.postman_collection.json`
   - Select `postman/User-Management-API-Environment.postman_environment.json`

2. **Start the API** (choose any path above)

3. **Run tests**:
   - Select environment: "User Management API - Local"
   - Open any request
   - Click "Send"
   - View automated test results

**Collection includes**:
- All CRUD operations
- Automated test assertions
- Bulk test data creation
- Error scenario testing

See [postman/README.md](postman/README.md) for details.

---

## Quick Command Reference

### Using Make (Easiest)

```bash
make help          # Show all commands
make start         # Start with Docker
make stop          # Stop services
make logs          # View logs
make test          # Run API tests
make db-status     # Check database
```

### Using Scripts

```bash
./scripts/start.sh         # Start services
./scripts/stop.sh          # Stop services
./scripts/logs.sh          # View logs
./scripts/test-api.sh      # Test API
./scripts/db-manage.sh     # Database operations
```

### Using SBT

```bash
sbt compile                        # Compile code
sbt run                           # Run (in-memory)
sbt "runMain com.example.MainDB"  # Run (with database)
```

### Using Docker

```bash
docker-compose up -d              # Start services
docker-compose down               # Stop services
docker-compose logs -f            # View logs
docker-compose ps                 # Check status
```

---

## What to Try Next

### 1. Test the API

**Using cURL**:
```bash
# List users
curl http://localhost:8080/users

# Create a user
curl -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","email":"john@example.com","age":28}'

# Get user
curl http://localhost:8080/users/1
```

**Using Swagger UI**:
1. Open http://localhost:8080/docs
2. Click any endpoint
3. Click "Try it out"
4. Fill in parameters
5. Click "Execute"

**Using Postman**:
1. Import collection
2. Run "Create User" request
3. Run "List All Users" to see result

### 2. Explore the Database

**Using PgAdmin** (if using Docker):
1. Open http://localhost:5050
2. Login: admin@example.com / admin
3. Add server:
   - Host: postgres
   - Port: 5432
   - Username: postgres
   - Password: postgres
4. Explore `userdb` database

**Using command line**:
```bash
make db-connect
# Or: ./scripts/db-manage.sh connect

# In psql:
\dt                    # List tables
SELECT * FROM users;   # View data
\q                     # Quit
```

### 3. View Logs

```bash
make logs
# Or: ./scripts/logs.sh

# Specific service
make logs SERVICE=app
./scripts/logs.sh -s app
```

### 4. Database Operations

```bash
make db-status         # Check database
make db-backup         # Create backup
make db-seed           # Add test data
make db-reset          # Reset (WARNING: deletes data)
```

---

## Troubleshooting

### Problem: "Port already in use"

**Solution**:
```bash
# Find process using port 8080
lsof -i :8080

# Kill it
kill -9 <PID>

# Or change port in docker-compose.yml
```

### Problem: "Docker not running"

**Solution**:
```bash
# Start Docker Desktop
open -a Docker  # macOS

# Check if running
docker info
```

### Problem: "Permission denied" on scripts

**Solution**:
```bash
chmod +x scripts/*.sh
```

### Problem: "Database connection failed"

**Solution**:
```bash
# Check PostgreSQL is running
docker-compose ps postgres

# Should show "Up" and "healthy"

# Restart if needed
docker-compose restart postgres
```

### Problem: API not responding

**Solution**:
```bash
# Check service status
docker-compose ps

# View logs
docker-compose logs app

# Restart
docker-compose restart app
```

### Problem: "Cannot resolve symbol doobie" in IDE

**Solution**:
```bash
# Download dependencies
sbt update

# Reload project in IDE
# IntelliJ: File > Invalidate Caches / Restart
```

---

## Understanding the Project

### Architecture

```
API Server (Tapir + HTTP4s)
    ↓
Business Logic (UserService)
    ↓
Data Access (UserRepository + Doobie)
    ↓
PostgreSQL Database
```

### Key Files

```
build.sbt                  # Dependencies and build config
src/main/scala/com/example/
  ├── Main.scala          # In-memory mode entry point
  ├── MainDB.scala        # Database mode entry point
  ├── model/Models.scala  # Data models
  ├── api/
  │   ├── UserEndpoints.scala  # API definitions
  │   └── UserServiceDB.scala  # Business logic
  └── db/
      ├── DatabaseConfig.scala    # DB connection
      └── UserRepository.scala    # DB operations
```

### Technologies Used

- **Scala**: Programming language
- **Tapir**: Type-safe API definitions
- **HTTP4s**: HTTP server
- **Circe**: JSON handling
- **Cats Effect**: Async/IO
- **Doobie**: Database library
- **PostgreSQL**: Database
- **Docker**: Containerization

---

## Next Steps

### Learn More

- **[README.md](README.md)** - Complete project documentation
- **[DOCKER.md](DOCKER.md)** - Docker deployment guide
- **[SCRIPTS.md](SCRIPTS.md)** - Scripts reference
- **[postman/README.md](postman/README.md)** - Testing guide

### Customize

1. **Modify API**:
   - Edit `UserEndpoints.scala` to add endpoints
   - Edit `Models.scala` to add fields
   - Edit `UserRepository.scala` for database operations

2. **Change Configuration**:
   - Edit `docker-compose.yml` for services
   - Edit `application.conf` for app config
   - Set environment variables in `.env` file

3. **Add Features**:
   - Authentication
   - Validation
   - Pagination
   - Search/filtering
   - More entities

### Deploy

1. **Build image**:
   ```bash
   make build
   # Or: ./scripts/build-docker.sh --tag v1.0.0
   ```

2. **Push to registry**:
   ```bash
   docker tag user-management-api:latest myregistry/app:v1.0.0
   docker push myregistry/app:v1.0.0
   ```

3. **Deploy to cloud**:
   - See [DOCKER.md](DOCKER.md) for production tips

---

## Getting Help

### Documentation

- Main README: [README.md](README.md)
- Docker Guide: [DOCKER.md](DOCKER.md)
- Scripts Guide: [SCRIPTS.md](SCRIPTS.md)
- Postman Guide: [postman/README.md](postman/README.md)

### Command Help

```bash
make help                    # Show all make commands
./scripts/start.sh --help   # Script help
./scripts/db-manage.sh help # Database commands
```

### Check Status

```bash
make status                 # Service status
make db-status             # Database status
docker-compose ps          # Container status
```

### View Logs

```bash
make logs                  # All logs
make logs SERVICE=app      # App logs
./scripts/logs.sh -s app   # App logs (script)
```

---

## Common Workflows

### Daily Development

```bash
# Start
make start

# Code changes...
# Edit src/main/scala/...

# Rebuild and restart
make restart

# Test
make test

# Stop
make stop
```

### Testing Changes

```bash
# Local run (fast iteration)
sbt ~run  # Auto-recompile on changes

# Docker run (production-like)
make rebuild
make test
```

### Database Work

```bash
# View data
make db-connect
SELECT * FROM users;

# Make backup before changes
make db-backup

# Make changes...

# Reset if needed
make db-reset
make db-seed
```

---

## Success Checklist ✅

After setup, verify everything works:

- [ ] Services start without errors: `make start`
- [ ] API responds: `curl http://localhost:8080/users`
- [ ] Swagger UI loads: Open http://localhost:8080/docs
- [ ] Tests pass: `make test`
- [ ] Database works: `make db-status`
- [ ] Logs accessible: `make logs`

If all checkmarks are complete, you're ready to go! 🚀

---

## Quick Tips

1. **Use Makefile**: Simplest way to run commands
2. **Check logs first**: Most issues show up in logs
3. **Use Swagger UI**: Easiest way to test API
4. **Backup before reset**: `make db-backup` before `make db-reset`
5. **Read error messages**: They usually tell you the problem

---

## Summary

**Simplest path**:
```bash
make start    # Start everything
make test     # Verify it works
```

Open http://localhost:8080/docs and explore!

For any issues, run `make logs` to see what's happening.

Happy coding! 🎉

