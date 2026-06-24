# Scala OpenAPI Stack - Complete Guide

## 📚 Understanding OpenAPI with Scala

OpenAPI (formerly Swagger) is a specification for describing REST APIs. In Scala, we use **Tapir** - a modern, type-safe library that allows you to:

1. **Define APIs once** in Scala code
2. **Automatically generate** OpenAPI specifications
3. **Implement servers** with various backends (HTTP4s, Akka HTTP, etc.)
4. **Generate documentation** with Swagger UI
5. **Ensure type safety** at compile time

## 🛠️ The Stack Components

### 1. **Tapir** (Type-safe API Descriptions)
- Core library for defining API endpoints
- Generates OpenAPI specs automatically
- Provides compile-time type safety
- Website: https://tapir.softwaremill.com/

```scala
// Define endpoint
val getUser = endpoint.get
  .in("users" / path[Long]("id"))
  .out(jsonBody[User])
```

### 2. **HTTP4s** (HTTP Server & Client)
- Purely functional HTTP library
- Built on Cats Effect
- Integrates seamlessly with Tapir
- Website: https://http4s.org/

### 3. **Circe** (JSON Processing)
- Fast and type-safe JSON library
- Automatic codec derivation
- Website: https://circe.github.io/circe/

### 4. **Cats Effect** (Functional Effects)
- Manages side effects functionally
- Provides IO monad for safe execution
- Website: https://typelevel.org/cats-effect/

## 📖 Key Concepts

### What is OpenAPI?

OpenAPI is a standard way to describe REST APIs. An OpenAPI specification includes:
- **Endpoints**: Available paths and operations (GET, POST, etc.)
- **Parameters**: Query params, path params, headers
- **Request/Response bodies**: Data structures and schemas
- **Authentication**: Security schemes
- **Metadata**: API info, version, tags

### Why Use Tapir?

**Traditional Approach (Problems):**
```
Define API → Write Code → Manually write OpenAPI spec → Document → Maintain sync
```
- APIs and docs drift apart
- Manual work required
- No compile-time guarantees

**Tapir Approach (Solution):**
```
Define endpoints in Scala → Auto-generate everything
```
- Single source of truth
- Always in sync
- Type-safe
- Less code duplication

## 🏗️ Project Architecture

```
API Definition (Tapir Endpoints)
         ↓
    ┌────────────┬──────────────┬─────────────┐
    ↓            ↓              ↓             ↓
Server Impl   OpenAPI Spec   Swagger UI   Client Code
(HTTP4s)      (YAML/JSON)    (Web UI)     (Optional)
```

## 🚀 Installation & Setup from Scratch

### Prerequisites
```bash
# Install Java (if not installed)
brew install openjdk@11

# Install SBT
brew install sbt

# Verify installation
java -version
sbt version
```

### Create a New Project

1. **Create project directory:**
```bash
mkdir my-scala-api
cd my-scala-api
```

2. **Create build.sbt:**
```scala
name := "my-scala-api"
version := "0.1.0"
scalaVersion := "2.13.12"

libraryDependencies ++= Seq(
  "com.softwaremill.sttp.tapir" %% "tapir-core" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-http4s-server" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-openapi-docs" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-swagger-ui-bundle" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-json-circe" % "1.9.0",
  "com.softwaremill.sttp.apispec" %% "openapi-circe-yaml" % "0.7.0",
  "org.http4s" %% "http4s-blaze-server" % "0.23.15",
  "org.http4s" %% "http4s-dsl" % "0.23.15",
  "org.http4s" %% "http4s-circe" % "0.23.15",
  "io.circe" %% "circe-core" % "0.14.6",
  "io.circe" %% "circe-generic" % "0.14.6",
  "io.circe" %% "circe-parser" % "0.14.6",
  "org.typelevel" %% "cats-effect" % "3.5.2",
  "ch.qos.logback" % "logback-classic" % "1.4.11"
)
```

3. **Create project structure:**
```bash
mkdir -p src/main/scala/com/example/{model,api}
mkdir -p src/main/resources
mkdir -p project
```

4. **Create project/build.properties:**
```properties
sbt.version=1.9.7
```

## 📝 Step-by-Step Tutorial

### Step 1: Define Your Models

```scala
// src/main/scala/com/example/model/Models.scala
package com.example.model

import io.circe.generic.semiauto._
import io.circe.{Decoder, Encoder}

case class User(id: Long, name: String, email: String)

object User {
  implicit val encoder: Encoder[User] = deriveEncoder[User]
  implicit val decoder: Decoder[User] = deriveDecoder[User]
}
```

### Step 2: Define API Endpoints with Tapir

```scala
// src/main/scala/com/example/api/Endpoints.scala
package com.example.api

import com.example.model._
import sttp.tapir._
import sttp.tapir.json.circe._
import sttp.tapir.generic.auto._

object Endpoints {
  val getUser: PublicEndpoint[Long, String, User, Any] =
    endpoint.get
      .in("users" / path[Long]("id"))
      .out(jsonBody[User])
      .errorOut(stringBody)
}
```

### Step 3: Implement Business Logic

```scala
// src/main/scala/com/example/api/Service.scala
package com.example.api

import cats.effect.IO
import com.example.model.User

class UserService {
  private val users = Map(
    1L -> User(1L, "Alice", "alice@example.com"),
    2L -> User(2L, "Bob", "bob@example.com")
  )
  
  def getUser(id: Long): IO[Either[String, User]] = {
    IO.pure(users.get(id).toRight(s"User $id not found"))
  }
}
```

### Step 4: Create Server

```scala
// src/main/scala/com/example/Main.scala
package com.example

import cats.effect._
import org.http4s.blaze.server.BlazeServerBuilder
import sttp.tapir.server.http4s.Http4sServerInterpreter
import sttp.tapir.swagger.bundle.SwaggerInterpreter

object Main extends IOApp {
  def run(args: List[String]): IO[ExitCode] = {
    val service = new UserService()
    
    val routes = Http4sServerInterpreter[IO]().toRoutes(
      Endpoints.getUser.serverLogic(id => service.getUser(id))
    )
    
    val swaggerRoutes = SwaggerInterpreter()
      .fromEndpoints[IO](List(Endpoints.getUser), "My API", "1.0")
    
    BlazeServerBuilder[IO]
      .bindHttp(8080, "localhost")
      .withHttpApp((routes <+> Http4sServerInterpreter[IO]()
        .toRoutes(swaggerRoutes)).orNotFound)
      .serve
      .compile
      .drain
      .as(ExitCode.Success)
  }
}
```

### Step 5: Generate OpenAPI Spec

```scala
// src/main/scala/com/example/GenerateOpenAPI.scala
package com.example

import sttp.apispec.openapi.circe.yaml._
import sttp.tapir.docs.openapi.OpenAPIDocsInterpreter

object GenerateOpenAPI extends App {
  val docs = OpenAPIDocsInterpreter()
    .toOpenAPI(List(Endpoints.getUser), "My API", "1.0")
  
  println(docs.toYaml)
}
```

## 🎯 Common Use Cases

### 1. Adding Authentication

```scala
val secureEndpoint = endpoint
  .securityIn(auth.bearer[String]())
  .errorOut(statusCode(StatusCode.Unauthorized))
```

### 2. Request Validation

```scala
val endpoint = endpoint.post
  .in("users")
  .in(jsonBody[CreateUserRequest]
    .validate(Validator.custom(req => 
      if (req.email.contains("@")) ValidationResult.Valid
      else ValidationResult.Invalid("Invalid email")
    ))
  )
```

### 3. Multiple Response Types

```scala
val endpoint = endpoint.get
  .out(
    oneOf[ApiResponse](
      oneOfVariant(statusCode(StatusCode.Ok).and(jsonBody[User])),
      oneOfVariant(statusCode(StatusCode.NotFound).and(jsonBody[Error]))
    )
  )
```

### 4. Query Parameters

```scala
val searchUsers = endpoint.get
  .in("users")
  .in(query[Option[String]]("name"))
  .in(query[Int]("page").default(0))
  .out(jsonBody[List[User]])
```

## 🧪 Testing Your API

### Using curl

```bash
# Get user
curl http://localhost:8080/users/1

# Create user
curl -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{"name":"John","email":"john@example.com"}'

# Update user
curl -X PUT http://localhost:8080/users/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"John Updated","email":"john@example.com"}'

# Delete user
curl -X DELETE http://localhost:8080/users/1
```

### Using Swagger UI

1. Start your server
2. Open http://localhost:8080/docs
3. Use the interactive interface to test endpoints

## 🔧 Advanced Topics

### Database Integration (with Doobie)

```scala
libraryDependencies += "org.tpolecat" %% "doobie-core" % "1.0.0-RC4"

import doobie._
import doobie.implicits._

class UserRepository(xa: Transactor[IO]) {
  def getUser(id: Long): IO[Option[User]] =
    sql"SELECT id, name, email FROM users WHERE id = $id"
      .query[User]
      .option
      .transact(xa)
}
```

### API Versioning

```scala
val v1 = endpoint.in("v1")
val v2 = endpoint.in("v2")

val getUserV1 = v1.in("users" / path[Long]).out(jsonBody[UserV1])
val getUserV2 = v2.in("users" / path[Long]).out(jsonBody[UserV2])
```

### Custom Error Handling

```scala
sealed trait ApiError
case class NotFound(resource: String) extends ApiError
case class BadRequest(message: String) extends ApiError
case class InternalError(message: String) extends ApiError

implicit val apiErrorEncoder: Encoder[ApiError] = ...
```

## 📚 Resources

- **Tapir Documentation**: https://tapir.softwaremill.com/
- **OpenAPI Specification**: https://spec.openapis.org/oas/latest.html
- **HTTP4s Tutorial**: https://http4s.org/v0.23/docs/
- **Cats Effect**: https://typelevel.org/cats-effect/
- **Circe**: https://circe.github.io/circe/

## 💡 Tips & Best Practices

1. **Start Simple**: Begin with basic CRUD operations
2. **Use Type Safety**: Let Scala's type system catch errors at compile time
3. **Document as You Go**: Add descriptions to all endpoints
4. **Version Your API**: Plan for changes from the start
5. **Test Thoroughly**: Use Swagger UI for manual testing, write unit tests
6. **Handle Errors Gracefully**: Define clear error responses
7. **Keep Endpoints Focused**: One responsibility per endpoint
8. **Use Validation**: Validate input at the API boundary

## 🎓 Learning Path

1. **Day 1**: Set up project, create simple GET endpoint
2. **Day 2**: Add POST/PUT/DELETE, understand CRUD
3. **Day 3**: Generate OpenAPI spec, explore Swagger UI
4. **Day 4**: Add validation and error handling
5. **Day 5**: Integrate database (Doobie or Slick)
6. **Week 2**: Add authentication, authorization
7. **Week 3**: Add testing, logging, monitoring
8. **Week 4**: Optimize, add caching, rate limiting

## 🐛 Troubleshooting

### Common Issues

**Port Already in Use:**
```bash
lsof -i :8080
kill -9 <PID>
```

**Compilation Errors:**
- Ensure all imports are correct
- Check Scala version compatibility
- Run `sbt clean compile`

**JSON Serialization Issues:**
- Verify Circe encoders/decoders are in scope
- Check for circular dependencies in models

## 🎉 Next Steps

Now that you have a working OpenAPI setup in Scala:

1. Experiment with different endpoint types
2. Add your own business logic
3. Connect to a real database
4. Deploy to production (Docker, Cloud)
5. Generate client SDKs from your OpenAPI spec
6. Add API documentation with examples

Happy coding! 🚀

