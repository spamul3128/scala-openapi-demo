package com.example.api

import com.example.model._
import com.example.db.UserRepository
import cats.effect.IO

/**
 * User service with database support
 */
class UserServiceDB(repository: UserRepository) {

  /**
   * List all users
   */
  def listAllUsers(): IO[Either[ErrorResponse, List[User]]] = {
    repository.findAll()
      .map(users => Right(users))
      .handleErrorWith { err =>
        IO.pure(Left(ErrorResponse(s"Failed to fetch users: ${err.getMessage}", 500)))
      }
  }

  /**
   * Get user by ID
   */
  def getUserById(id: Long): IO[Either[ErrorResponse, User]] = {
    repository.findById(id).flatMap {
      case Some(user) => IO.pure(Right(user))
      case None => IO.pure(Left(ErrorResponse(s"User with id $id not found", 404)))
    }.handleErrorWith { err =>
      IO.pure(Left(ErrorResponse(s"Failed to fetch user: ${err.getMessage}", 500)))
    }
  }

  /**
   * Create a new user
   */
  def createUser(request: CreateUserRequest): IO[Either[ErrorResponse, User]] = {
    // Validate email format
    if (!isValidEmail(request.email)) {
      return IO.pure(Left(ErrorResponse("Invalid email format", 400)))
    }

    // Check if email already exists
    repository.emailExists(request.email).flatMap {
      case true =>
        IO.pure(Left(ErrorResponse(s"User with email ${request.email} already exists", 400)))
      case false =>
        repository.create(request)
          .map(user => Right(user))
          .handleErrorWith { err =>
            IO.pure(Left(ErrorResponse(s"Failed to create user: ${err.getMessage}", 500)))
          }
    }
  }

  /**
   * Update an existing user
   */
  def updateUser(id: Long, request: CreateUserRequest): IO[Either[ErrorResponse, User]] = {
    // Validate email format
    if (!isValidEmail(request.email)) {
      return IO.pure(Left(ErrorResponse("Invalid email format", 400)))
    }

    repository.update(id, request).flatMap {
      case Some(user) => IO.pure(Right(user))
      case None => IO.pure(Left(ErrorResponse(s"User with id $id not found", 404)))
    }.handleErrorWith { err =>
      IO.pure(Left(ErrorResponse(s"Failed to update user: ${err.getMessage}", 500)))
    }
  }

  /**
   * Delete a user
   */
  def deleteUser(id: Long): IO[Either[ErrorResponse, Unit]] = {
    repository.delete(id).flatMap {
      case true => IO.pure(Right(()))
      case false => IO.pure(Left(ErrorResponse(s"User with id $id not found", 404)))
    }.handleErrorWith { err =>
      IO.pure(Left(ErrorResponse(s"Failed to delete user: ${err.getMessage}", 500)))
    }
  }

  /**
   * Validate email format (simple validation)
   */
  private def isValidEmail(email: String): Boolean = {
    val emailRegex = """^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$""".r
    emailRegex.matches(email)
  }
}

