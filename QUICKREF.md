# Quick Reference Card - Scala OpenAPI Demo

## 🚀 Quick Start Commands

```bash
# Navigate to project
cd /Users/spamul002c@cable.comcast.com/Scala-Practice/scala-openapi-demo

# Compile
sbt compile

# Generate OpenAPI spec
sbt "runMain com.example.OpenAPIGenerator"

# Run server
sbt run
# Server: http://localhost:8080
# Swagger: http://localhost:8080/docs

# Use interactive menu
./quickstart.sh
```

## 📁 Project Structure

```
scala-openapi-demo/
├── build.sbt                    # Dependencies & build config
├── quickstart.sh                # Interactive helper script
├── README.md                    # Project overview
├── GUIDE.md                     # Comprehensive tutorial
├── openapi.yaml                 # Generated OpenAPI spec
├── src/main/scala/com/example/
│   ├── Main.scala              # HTTP server entry point
│   ├── OpenAPIGenerator.scala  # OpenAPI spec generator
│   ├── model/
│   │   └── Models.scala        # Data models (User, etc.)
│   └── api/
│       ├── UserEndpoints.scala # Tapir endpoint definitions
│       └── UserService.scala   # Business logic
└── src/main/resources/
    └── logback.xml             # Logging configuration
```

## 🌐 API Endpoints

| Method | Endpoint      | Description      | Example                                          |
|--------|---------------|------------------|--------------------------------------------------|
| GET    | /users        | List all users   | `curl http://localhost:8080/users`               |
| GET    | /users/{id}   | Get user by ID   | `curl http://localhost:8080/users/1`             |
| POST   | /users        | Create user      | `curl -X POST http://localhost:8080/users -H "Content-Type: application/json" -d '{"name":"John","email":"john@example.com","age":28}'` |
| PUT    | /users/{id}   | Update user      | `curl -X PUT http://localhost:8080/users/1 -H "Content-Type: application/json" -d '{"name":"Jane","email":"jane@example.com","age":30}'` |
| DELETE | /users/{id}   | Delete user      | `curl -X DELETE http://localhost:8080/users/1`   |

## 🔧 SBT Commands

```bash
sbt compile                              # Compile the project
sbt run                                  # Run Main.scala
sbt "runMain com.example.OpenAPIGenerator"  # Generate OpenAPI spec
sbt clean                                # Clean build artifacts
sbt test                                 # Run tests (when added)
sbt console                              # Start Scala REPL with project loaded
```

## 📦 Key Dependencies

| Library       | Purpose                          | Version |
|---------------|----------------------------------|---------|
| Tapir         | Type-safe API definitions        | 1.9.0   |
| HTTP4s        | HTTP server & client             | 0.23.15 |
| Circe         | JSON serialization               | 0.14.6  |
| Cats Effect   | Functional effects (IO)          | 3.5.2   |
| OpenAPI Circe | OpenAPI YAML generation          | 0.7.0   |

## 🎯 Common Tasks

### Test API with curl

```bash
# List users (pretty print with jq)
curl -s http://localhost:8080/users | jq .

# Get specific user
curl -s http://localhost:8080/users/1 | jq .

# Create new user
curl -s -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alice Smith",
    "email": "alice@example.com",
    "age": 28
  }' | jq .

# Update user
curl -s -X PUT http://localhost:8080/users/2 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Bob Updated",
    "email": "bob.new@example.com",
    "age": 26
  }' | jq .

# Delete user
curl -s -X DELETE http://localhost:8080/users/3

# Verify deletion
curl -s http://localhost:8080/users | jq .
```

### View OpenAPI Spec

```bash
# View in terminal
cat openapi.yaml

# View with syntax highlighting (if bat is installed)
bat openapi.yaml

# Open Swagger UI in browser
open http://localhost:8080/docs
```

### Development Workflow

```bash
# 1. Make code changes
vim src/main/scala/com/example/api/UserEndpoints.scala

# 2. Recompile
sbt compile

# 3. Regenerate OpenAPI spec
sbt "runMain com.example.OpenAPIGenerator"

# 4. Run server
sbt run

# 5. Test in browser
open http://localhost:8080/docs
```

## 🏗️ Tapir Patterns

### Define an Endpoint
```scala
val endpoint = endpoint.get
  .in("users" / path[Long]("id"))
  .out(jsonBody[User])
  .errorOut(jsonBody[ErrorResponse])
  .description("Get user by ID")
```

### Connect to Business Logic
```scala
endpoint.serverLogic { id =>
  userService.getUser(id) // Returns IO[Either[ErrorResponse, User]]
}
```

### Generate OpenAPI
```scala
val docs = OpenAPIDocsInterpreter()
  .toOpenAPI(endpoints, "API Title", "1.0")
```

### Convert to HTTP4s Routes
```scala
val routes = Http4sServerInterpreter[IO]()
  .toRoutes(endpoint.serverLogic(logic))
```

## 🐛 Debugging

### Check if server is running
```bash
lsof -i :8080
curl -v http://localhost:8080/users
```

### View logs
```bash
# Logs appear in console when running sbt run
# Adjust log level in src/main/resources/logback.xml
```

### Common Errors

**"Port 8080 already in use"**
```bash
lsof -i :8080
kill -9 <PID>
```

**"Compilation failed"**
```bash
sbt clean compile
```

**"404 Not Found"**
- Check endpoint path matches definition
- Verify server is running
- Check Swagger UI for available endpoints

## 📚 Learning Resources

- **Tapir Docs**: https://tapir.softwaremill.com/
- **OpenAPI Spec**: https://swagger.io/specification/
- **HTTP4s Guide**: https://http4s.org/v0.23/docs/
- **Circe Tutorial**: https://circe.github.io/circe/

## 💡 Quick Tips

1. **Always start server before testing**: `sbt run`
2. **Use Swagger UI for exploration**: http://localhost:8080/docs
3. **Regenerate OpenAPI after endpoint changes**
4. **Check compile errors carefully** - they prevent runtime issues
5. **Use jq for pretty JSON**: `curl ... | jq .`
6. **Type safety is your friend** - leverage Scala's type system

## 🎓 Next Steps

1. ✅ Server running? Test with Swagger UI
2. ✅ Study the generated OpenAPI spec
3. ✅ Try all CRUD operations
4. ✅ Modify an endpoint and regenerate
5. ✅ Add a new endpoint
6. ✅ Read GUIDE.md for advanced topics

---

**Help**: Run `./quickstart.sh` for an interactive menu!

