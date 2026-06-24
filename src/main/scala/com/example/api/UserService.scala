package com.example.api

import com.example.model._
import cats.effect.IO
import cats.implicits._
import scala.collection.mutable

class UserService {

  // In-memory storage (for demonstration purposes)
  private val users = mutable.Map[Long, User](
    1L -> User(1L, "Alice Johnson", "alice@example.com", Some(30)),
    2L -> User(2L, "Bob Smith", "bob@example.com", Some(25)),
    3L -> User(3L, "Charlie Brown", "charlie@example.com", None)
  )

  private var nextId: Long = 4L

  def listAllUsers(): IO[Either[ErrorResponse, List[User]]] = {
    IO.pure(Right(users.values.toList))
  }

  def getUserById(id: Long): IO[Either[ErrorResponse, User]] = {
    users.get(id) match {
      case Some(user) => IO.pure(Right(user))
      case None => IO.pure(Left(ErrorResponse(s"User with id $id not found", 404)))
    }
  }

  def createUser(request: CreateUserRequest): IO[Either[ErrorResponse, User]] = {
    IO {
      val newUser = User(nextId, request.name, request.email, request.age)
      users.put(nextId, newUser)
      nextId += 1
      Right(newUser)
    }
  }

  def updateUser(id: Long, request: CreateUserRequest): IO[Either[ErrorResponse, User]] = {
    users.get(id) match {
      case Some(_) =>
        IO {
          val updatedUser = User(id, request.name, request.email, request.age)
          users.put(id, updatedUser)
          Right(updatedUser)
        }
      case None =>
        IO.pure(Left(ErrorResponse(s"User with id $id not found", 404)))
    }
  }

  def deleteUser(id: Long): IO[Either[ErrorResponse, Unit]] = {
    users.get(id) match {
      case Some(_) =>
        IO {
          users.remove(id)
          Right(())
        }
      case None =>
        IO.pure(Left(ErrorResponse(s"User with id $id not found", 404)))
    }
  }
}

