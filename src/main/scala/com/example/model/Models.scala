package com.example.model

import io.circe.generic.semiauto._
import io.circe.{Decoder, Encoder}

// Domain models
case class User(
  id: Long,
  name: String,
  email: String,
  age: Option[Int]
)

object User {
  implicit val encoder: Encoder[User] = deriveEncoder[User]
  implicit val decoder: Decoder[User] = deriveDecoder[User]
}

case class CreateUserRequest(
  name: String,
  email: String,
  age: Option[Int]
)

object CreateUserRequest {
  implicit val encoder: Encoder[CreateUserRequest] = deriveEncoder[CreateUserRequest]
  implicit val decoder: Decoder[CreateUserRequest] = deriveDecoder[CreateUserRequest]
}

case class ErrorResponse(
  message: String,
  code: Int
)

object ErrorResponse {
  implicit val encoder: Encoder[ErrorResponse] = deriveEncoder[ErrorResponse]
  implicit val decoder: Decoder[ErrorResponse] = deriveDecoder[ErrorResponse]
}

