package com.example

import com.example.api.{UserEndpoints, UserService}
import cats.effect._
import cats.implicits._
import org.http4s.HttpRoutes
import org.http4s.blaze.server.BlazeServerBuilder
import org.http4s.server.Router
import sttp.tapir.server.http4s.Http4sServerInterpreter
import sttp.tapir.swagger.bundle.SwaggerInterpreter

import scala.concurrent.ExecutionContext

object Main extends IOApp {

  def run(args: List[String]): IO[ExitCode] = {

    val userService = new UserService()

    // Convert Tapir endpoints to HTTP4s routes
    val userRoutes: HttpRoutes[IO] = Http4sServerInterpreter[IO]().toRoutes(
      List(
        UserEndpoints.listUsers.serverLogic(_ => userService.listAllUsers()),
        UserEndpoints.getUser.serverLogic(id => userService.getUserById(id)),
        UserEndpoints.createUser.serverLogic(req => userService.createUser(req)),
        UserEndpoints.updateUser.serverLogic { case (id, req) => userService.updateUser(id, req) },
        UserEndpoints.deleteUser.serverLogic(id => userService.deleteUser(id))
      )
    )

    // Generate OpenAPI documentation with Swagger UI
    val apiEndpoints = UserEndpoints.all

    val swaggerEndpoints = SwaggerInterpreter()
      .fromEndpoints[IO](
        apiEndpoints,
        "User Management API",
        "1.0.0"
      )

    val swaggerRoutes: HttpRoutes[IO] = Http4sServerInterpreter[IO]()
      .toRoutes(swaggerEndpoints)

    // Combine all routes
    val allRoutes = Router(
      "/" -> (userRoutes <+> swaggerRoutes)
    ).orNotFound

    // Start the server
    BlazeServerBuilder[IO]
      .bindHttp(8080, "localhost")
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
      .flatTap(_ => IO.println("Server started at http://localhost:8080"))
      .flatTap(_ => IO.println("Swagger UI available at http://localhost:8080/docs"))
  }
}

