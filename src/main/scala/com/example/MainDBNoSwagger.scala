package com.example

import com.example.api.{UserEndpoints, UserServiceDB}
import com.example.db.{DatabaseConfig, UserRepository}
import cats.effect._
import cats.implicits._
import org.http4s.HttpRoutes
import org.http4s.blaze.server.BlazeServerBuilder
import org.http4s.server.Router
import sttp.tapir.server.http4s.Http4sServerInterpreter

import scala.concurrent.ExecutionContext

/**
 * Main application with database support (without Swagger UI for Docker compatibility)
 * Use this for production Docker deployments
 */
object MainDBNoSwagger extends IOApp {

  def run(args: List[String]): IO[ExitCode] = {
    DatabaseConfig.defaultTransactor.use { xa =>
      for {
        // Test database connection
        _ <- IO.println("Testing database connection...")
        connected <- DatabaseConfig.testConnection(xa)
        _ <- if (connected) {
          IO.println("✓ Database connection successful!")
        } else {
          IO.raiseError(new Exception("Failed to connect to database"))
        }

        // Initialize schema if needed
        _ <- IO.println("Initializing database schema...")
        _ <- DatabaseConfig.initializeSchema(xa)
        _ <- IO.println("✓ Database schema initialized")

        // Create repository and service
        repository = new UserRepository(xa)
        userService = new UserServiceDB(repository)

        // Convert Tapir endpoints to HTTP4s routes
        userRoutes: HttpRoutes[IO] = Http4sServerInterpreter[IO]().toRoutes(
          List(
            UserEndpoints.listUsers.serverLogic(_ => userService.listAllUsers()),
            UserEndpoints.getUser.serverLogic(id => userService.getUserById(id)),
            UserEndpoints.createUser.serverLogic(req => userService.createUser(req)),
            UserEndpoints.updateUser.serverLogic { case (id, req) => userService.updateUser(id, req) },
            UserEndpoints.deleteUser.serverLogic(id => userService.deleteUser(id))
          )
        )

        // Combine all routes (no Swagger UI - use openapi.yaml file instead)
        allRoutes = Router(
          "/" -> userRoutes
        ).orNotFound

        // Start the server
        _ <- IO.println("Starting server...")
        exitCode <- BlazeServerBuilder[IO]
          .bindHttp(8080, "0.0.0.0")
          .withHttpApp(allRoutes)
          .withExecutionContext(ExecutionContext.global)
          .serve
          .compile
          .drain
          .as(ExitCode.Success)
          .handleErrorWith { err =>
            IO {
              println(s"Server failed to start: ${err.getMessage}")
              err.printStackTrace()
            }.as(ExitCode.Error)
          }
          .flatTap(_ => IO.println("✓ Server started at http://localhost:8080"))
          .flatTap(_ => IO.println("✓ API endpoints available (see openapi.yaml for documentation)"))
      } yield exitCode
    }
  }
}

