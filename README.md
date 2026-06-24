# Scala OpenAPI Demo Project

This project demonstrates how to work with OpenAPI specifications in Scala using **Tapir**, a type-safe REST API library.

## Stack & Technologies

- **Scala 2.13.12**: Programming language
- **SBT 1.9.7**: Build tool
- **Tapir 1.9.0**: Type-safe API endpoint definitions with automatic OpenAPI generation
- **HTTP4s 0.23.15**: HTTP server implementation
- **Circe 0.14.6**: JSON serialization/deserialization
- **Cats Effect 3.5.2**: Functional effects library
- **OpenAPI 3.0**: API specification standard

## Project Structure

```
scala-openapi-demo/
├── build.sbt                          # SBT build configuration
├── project/
│   ├── build.properties               # SBT version
│   └── plugins.sbt                    # SBT plugins
└── src/main/scala/com/example/
    ├── Main.scala                     # HTTP server with Swagger UI
    ├── OpenAPIGenerator.scala         # Generate OpenAPI YAML spec
    ├── model/
    │   └── Models.scala               # Domain models (User, CreateUserRequest, etc.)
    └── api/
        ├── UserEndpoints.scala        # Tapir endpoint definitions
        └── UserService.scala          # Business logic implementation
```

## Features

✅ **Type-safe API definitions** with Tapir  
✅ **Automatic OpenAPI 3.0 specification generation**  
✅ **Built-in Swagger UI** for interactive API documentation  
✅ **Full CRUD operations** for User management  
✅ **JSON support** with Circe  
✅ **Functional programming** with Cats Effect  

## Getting Started

### Prerequisites

- Java 8 or higher
- SBT installed ([https://www.scala-sbt.org/download.html](https://www.scala-sbt.org/download.html))

### Installation & Running

1. **Compile the project:**
   ```bash
   sbt compile
   ```

2. **Generate OpenAPI specification (YAML):**
   ```bash
   sbt "runMain com.example.OpenAPIGenerator"
   ```
   This creates an `openapi.yaml` file in the project root.

3. **Run the HTTP server:**
   ```bash
   sbt run
   ```
   The server will start at `http://localhost:8080`

4. **Access Swagger UI:**
   Open your browser and navigate to:
   ```
   http://localhost:8080/docs
   ```

## API Endpoints

| Method | Endpoint        | Description          |
|--------|-----------------|----------------------|
| GET    | /users          | List all users       |
| GET    | /users/{id}     | Get user by ID       |
| POST   | /users          | Create a new user    |
| PUT    | /users/{id}     | Update existing user |
| DELETE | /users/{id}     | Delete a user        |

## Example API Calls

### List all users
```bash
curl http://localhost:8080/users
```

### Get a specific user
```bash
curl http://localhost:8080/users/1
```

### Create a new user
```bash
curl -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "email": "john@example.com",
    "age": 28
  }'
```

### Update a user
```bash
curl -X PUT http://localhost:8080/users/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alice Updated",
    "email": "alice.new@example.com",
    "age": 31
  }'
```

### Delete a user
```bash
curl -X DELETE http://localhost:8080/users/1
```

## How It Works

### 1. Define Endpoints with Tapir

Tapir allows you to define API endpoints in a type-safe, declarative way:

```scala
val getUser: PublicEndpoint[Long, ErrorResponse, User, Any] =
  baseEndpoint.get
    .in("users" / path[Long]("id"))
    .out(jsonBody[User])
    .name("getUser")
    .description("Get a user by ID")
```

### 2. Automatic OpenAPI Generation

Tapir automatically generates OpenAPI specifications from your endpoint definitions:

```scala
val openApiDocs = OpenAPIDocsInterpreter().toOpenAPI(
  UserEndpoints.all,
  "User Management API",
  "1.0.0"
)
```

### 3. Swagger UI Integration

The built-in Swagger UI provides interactive API documentation:

```scala
val swaggerEndpoints = SwaggerInterpreter()
  .fromEndpoints[IO](apiEndpoints, "User Management API", "1.0.0")
```

### 4. Business Logic Implementation

Connect endpoints to business logic using server interpreters:

```scala
UserEndpoints.getUser.serverLogic(id => userService.getUserById(id))
```

## Key Advantages of This Approach

1. **Single Source of Truth**: Define your API once in Scala, get both implementation and documentation
2. **Type Safety**: Compile-time verification of endpoint inputs/outputs
3. **Automatic Documentation**: OpenAPI spec is always in sync with implementation
4. **Interactive Testing**: Swagger UI allows testing without external tools
5. **Code Generation**: Can generate client code from OpenAPI spec for other languages

## 🗄️ Database Support

The application supports both in-memory and PostgreSQL storage:

### In-Memory Mode (Development/Testing)

```bash
sbt run
# Or: make run
```

Uses `UserService` with in-memory Map storage.

### Database Mode (Production)

```bash
# With Docker Compose (recommended)
make start

# Or local PostgreSQL
sbt "runMain com.example.MainDB"
# Or: make run-db
```

Uses `UserServiceDB` with PostgreSQL via Doobie.

### Database Operations

```bash
# Check database status
make db-status

# Connect to database shell
make db-connect

# Create backup
make db-backup

# Restore from backup
make db-restore BACKUP_FILE=db/backup-20260611-120000.sql

# Reset database (WARNING: deletes all data)
make db-reset

# Seed with test data
make db-seed

# Execute custom query
make db-query QUERY="SELECT * FROM users;"
```

See [db/init.sql](db/init.sql) for schema details.

## 🛠️ Available Commands

### Quick Reference (Makefile)

```bash
make help          # Show all available commands
make setup         # Setup development environment
make start         # Start all services with Docker
make stop          # Stop all services
make restart       # Restart services
make logs          # View logs
make test          # Run API tests
make build         # Build Docker image
make clean         # Clean build artifacts

# Database commands
make db-status     # Database status
make db-connect    # Connect to database
make db-backup     # Create backup
make db-seed       # Add test data

# Development
make compile       # Compile project
make run           # Run locally (in-memory)
make run-db        # Run locally (with database)
```

### Shell Scripts

All scripts are in the `scripts/` directory:

```bash
./scripts/setup-dev.sh       # Setup development environment
./scripts/build-docker.sh    # Build Docker image
./scripts/start.sh           # Start services
./scripts/stop.sh            # Stop services
./scripts/logs.sh            # View logs
./scripts/test-api.sh        # Run API tests
./scripts/db-manage.sh       # Database management
```

See [SCRIPTS.md](SCRIPTS.md) for detailed documentation.

## 📚 Documentation

- **[DOCKER.md](DOCKER.md)** - Complete Docker deployment guide
- **[SCRIPTS.md](SCRIPTS.md)** - Shell scripts reference
- **[postman/README.md](postman/README.md)** - Postman collection guide
- **[openapi.yaml](openapi.yaml)** - OpenAPI specification

## 🐳 Docker Deployment

### Docker Compose (Full Stack)

```bash
# Start all services (API + PostgreSQL + PgAdmin)
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Stop and remove data
docker-compose down -v
```

Services:
- **app**: Scala API (port 8080)
- **postgres**: PostgreSQL database (port 5432)
- **pgadmin**: Database UI (port 5050)

### Build Docker Image

```bash
# Standard build
./scripts/build-docker.sh

# Build without cache
./scripts/build-docker.sh --no-cache

# Build with custom tag
./scripts/build-docker.sh --tag v1.0.0
```

See [DOCKER.md](DOCKER.md) for comprehensive Docker guide.

## 🧪 Testing

### Automated Tests

```bash
# Run test script
./scripts/test-api.sh

# Or with custom URL
API_URL=http://localhost:9090 ./scripts/test-api.sh
```

### Postman Collection

Import and run the Postman collection:

1. Import `postman/User-Management-API.postman_collection.json`
2. Import `postman/User-Management-API-Environment.postman_environment.json`
3. Run the collection or individual requests

The collection includes:
- ✅ Complete CRUD operations
- ✅ Automated test assertions
- ✅ Test data fixtures
- ✅ Error scenario testing

### Newman (Postman CLI)

```bash
npm install -g newman
newman run postman/User-Management-API.postman_collection.json \
  -e postman/User-Management-API-Environment.postman_environment.json
```

## 🔧 Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DB_HOST` | localhost | PostgreSQL host |
| `DB_PORT` | 5432 | PostgreSQL port |
| `DB_NAME` | userdb | Database name |
| `DB_USER` | postgres | Database username |
| `DB_PASSWORD` | postgres | Database password |
| `DB_POOL_SIZE` | 10 | Connection pool size |
| `SERVER_PORT` | 8080 | API server port |
| `JAVA_OPTS` | -Xmx512m | JVM options |

Set via environment or `.env` file:

```bash
export DB_PASSWORD=mysecret
# Or create .env file
```

### Configuration File

See `src/main/resources/application.conf` for configuration.

## 🏗️ Architecture

### Application Layers

```
┌─────────────────────────────────────────┐
│           HTTP Layer (Tapir)             │
│  ┌────────────────────────────────────┐ │
│  │   UserEndpoints (API Definition)   │ │
│  └────────────────────────────────────┘ │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│        Business Logic Layer             │
│  ┌────────────────────────────────────┐ │
│  │  UserService / UserServiceDB       │ │
│  └────────────────────────────────────┘ │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│         Data Access Layer               │
│  ┌────────────────────────────────────┐ │
│  │  UserRepository (Doobie)           │ │
│  └────────────────────────────────────┘ │
└──────────────────┬──────────────────────┘
                   │
           ┌───────▼────────┐
           │   PostgreSQL   │
           └────────────────┘
```

### Database Schema

```sql
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    age INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## 📊 Monitoring & Health Checks

### Health Endpoints

```bash
# Application health
curl http://localhost:8080/users

# Database health (from container)
docker exec user-management-db pg_isready -U postgres

# Service status
docker-compose ps
```

### Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f app

# Using script
./scripts/logs.sh -s app
```

## 🚀 Next Steps & Enhancements

Potential improvements:
- ✅ ~~Add database integration~~ (Complete)
- ✅ ~~Docker deployment~~ (Complete)
- ✅ ~~API testing tools~~ (Complete)
- Add authentication & authorization (JWT)
- Add validation with Tapir validators
- Add pagination for list endpoints
- Add filtering and search
- Generate client SDKs from OpenAPI spec
- Add API versioning
- Add rate limiting and caching
- Add metrics and monitoring (Prometheus/Grafana)
- Add integration tests
- Add CI/CD pipeline

## 📚 Complete Documentation Index

### Getting Started
- **[GETTING_STARTED.md](GETTING_STARTED.md)** - Step-by-step guide for new users
- **[IDE_SETUP.md](IDE_SETUP.md)** - IDE configuration and troubleshooting

### Guides
- **[DOCKER.md](DOCKER.md)** - Complete Docker deployment guide (400+ lines)
- **[SCRIPTS.md](SCRIPTS.md)** - Shell scripts reference (400+ lines)
- **[postman/README.md](postman/README.md)** - Postman testing guide

### Reference
- **[ENHANCEMENTS.md](ENHANCEMENTS.md)** - Complete list of features added
- **[openapi.yaml](openapi.yaml)** - OpenAPI 3.1 specification
- **[Makefile](Makefile)** - Command shortcuts reference

### Quick Links
- Swagger UI: http://localhost:8080/docs
- API Base: http://localhost:8080
- PgAdmin: http://localhost:5050

## 🎓 Learning Resources

### External Documentation
- [Tapir Documentation](https://tapir.softwaremill.com/) - Type-safe API endpoints
- [Doobie Documentation](https://tpolecat.github.io/doobie/) - Functional JDBC
- [HTTP4s Documentation](https://http4s.org/) - HTTP server
- [Cats Effect Documentation](https://typelevel.org/cats-effect/) - Functional effects
- [OpenAPI Specification](https://swagger.io/specification/) - API standard

### Tutorials in This Project
- Type-safe API development with Tapir
- Functional database access with Doobie
- Docker containerization
- Docker Compose orchestration
- API testing with Postman
- Shell script automation
- Production deployment practices

## 🤝 Contributing

Contributions are welcome! This project demonstrates:
- Scala web development best practices
- Functional programming patterns
- Docker deployment strategies
- Testing methodologies
- DevOps automation

## 📝 License

MIT License - Feel free to use this for learning and projects!

## 🙏 Acknowledgments

Built with excellent technologies:
- **Tapir** by SoftwareMill
- **HTTP4s** by Typelevel
- **Doobie** by Rob Norris
- **Cats Effect** by Typelevel
- **Circe** by Travis Brown

---

## 🎯 Project Status

**Status**: Production Ready ✅

**Features**:
- ✅ Complete CRUD API
- ✅ Database integration
- ✅ Docker deployment
- ✅ Automated testing
- ✅ Comprehensive documentation
- ✅ Shell automation
- ✅ Health monitoring
- ✅ Backup/restore utilities

**Use Cases**:
- Learning Scala web development
- Starting new projects (use as template)
- Teaching Docker and DevOps
- Portfolio demonstration
- Production deployment

---

**Made with ❤️ using Scala, Tapir, and functional programming**

