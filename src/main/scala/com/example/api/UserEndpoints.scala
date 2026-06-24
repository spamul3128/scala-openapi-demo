package com.example.api

import com.example.model._
import sttp.tapir._
import sttp.tapir.json.circe._
import sttp.tapir.generic.auto._
import sttp.model.StatusCode

object UserEndpoints {

  // Base endpoint with common error handling
  private val baseEndpoint = endpoint
    .errorOut(
      oneOf[ErrorResponse](
        oneOfVariant(statusCode(StatusCode.NotFound).and(jsonBody[ErrorResponse])),
        oneOfVariant(statusCode(StatusCode.BadRequest).and(jsonBody[ErrorResponse])),
        oneOfVariant(statusCode(StatusCode.InternalServerError).and(jsonBody[ErrorResponse]))
      )
    )

  // GET /users - List all users
  val listUsers: PublicEndpoint[Unit, ErrorResponse, List[User], Any] =
    baseEndpoint.get
      .in("users")
      .out(jsonBody[List[User]])
      .name("listUsers")
      .description("Get all users")
      .tag("Users")

  // GET /users/{id} - Get a specific user
  val getUser: PublicEndpoint[Long, ErrorResponse, User, Any] =
    baseEndpoint.get
      .in("users" / path[Long]("id").description("User ID"))
      .out(jsonBody[User])
      .name("getUser")
      .description("Get a user by ID")
      .tag("Users")

  // POST /users - Create a new user
  val createUser: PublicEndpoint[CreateUserRequest, ErrorResponse, User, Any] =
    baseEndpoint.post
      .in("users")
      .in(jsonBody[CreateUserRequest].description("User creation request"))
      .out(statusCode(StatusCode.Created).and(jsonBody[User]))
      .name("createUser")
      .description("Create a new user")
      .tag("Users")

  // PUT /users/{id} - Update an existing user
  val updateUser: PublicEndpoint[(Long, CreateUserRequest), ErrorResponse, User, Any] =
    baseEndpoint.put
      .in("users" / path[Long]("id").description("User ID"))
      .in(jsonBody[CreateUserRequest].description("User update request"))
      .out(jsonBody[User])
      .name("updateUser")
      .description("Update an existing user")
      .tag("Users")

  // DELETE /users/{id} - Delete a user
  val deleteUser: PublicEndpoint[Long, ErrorResponse, Unit, Any] =
    baseEndpoint.delete
      .in("users" / path[Long]("id").description("User ID"))
      .out(statusCode(StatusCode.NoContent))
      .name("deleteUser")
      .description("Delete a user by ID")
      .tag("Users")

  // All endpoints as a list
  val all = List(listUsers, getUser, createUser, updateUser, deleteUser)
}

