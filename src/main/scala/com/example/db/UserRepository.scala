package com.example.db

import com.example.model._
import cats.effect._
import doobie._
import doobie.implicits._
import doobie.postgres.implicits._

/**
 * Database repository for User operations using Doobie
 */
class UserRepository(xa: Transactor[IO]) {

  /**
   * Get all users from database
   */
  def findAll(): IO[List[User]] = {
    sql"""
      SELECT id, name, email, age
      FROM users
      ORDER BY id
    """
      .query[User]
      .to[List]
      .transact(xa)
  }

  /**
   * Find user by ID
   */
  def findById(id: Long): IO[Option[User]] = {
    sql"""
      SELECT id, name, email, age
      FROM users
      WHERE id = $id
    """
      .query[User]
      .option
      .transact(xa)
  }

  /**
   * Find user by email
   */
  def findByEmail(email: String): IO[Option[User]] = {
    sql"""
      SELECT id, name, email, age
      FROM users
      WHERE email = $email
    """
      .query[User]
      .option
      .transact(xa)
  }

  /**
   * Create a new user
   */
  def create(request: CreateUserRequest): IO[User] = {
    sql"""
      INSERT INTO users (name, email, age)
      VALUES (${request.name}, ${request.email}, ${request.age})
      RETURNING id, name, email, age
    """
      .query[User]
      .unique
      .transact(xa)
  }

  /**
   * Update an existing user
   */
  def update(id: Long, request: CreateUserRequest): IO[Option[User]] = {
    sql"""
      UPDATE users
      SET name = ${request.name},
          email = ${request.email},
          age = ${request.age},
          updated_at = CURRENT_TIMESTAMP
      WHERE id = $id
      RETURNING id, name, email, age
    """
      .query[User]
      .option
      .transact(xa)
  }

  /**
   * Delete a user by ID
   */
  def delete(id: Long): IO[Boolean] = {
    sql"""
      DELETE FROM users
      WHERE id = $id
    """
      .update
      .run
      .transact(xa)
      .map(_ > 0)
  }

  /**
   * Count total users
   */
  def count(): IO[Long] = {
    sql"""
      SELECT COUNT(*)
      FROM users
    """
      .query[Long]
      .unique
      .transact(xa)
  }

  /**
   * Check if user exists by ID
   */
  def exists(id: Long): IO[Boolean] = {
    sql"""
      SELECT EXISTS(SELECT 1 FROM users WHERE id = $id)
    """
      .query[Boolean]
      .unique
      .transact(xa)
  }

  /**
   * Check if email already exists
   */
  def emailExists(email: String): IO[Boolean] = {
    sql"""
      SELECT EXISTS(SELECT 1 FROM users WHERE email = $email)
    """
      .query[Boolean]
      .unique
      .transact(xa)
  }

  /**
   * Bulk insert users (for testing/seeding)
   */
  def bulkInsert(users: List[CreateUserRequest]): IO[Int] = {
    val sql = "INSERT INTO users (name, email, age) VALUES (?, ?, ?)"
    Update[CreateUserRequest](sql)
      .updateMany(users)
      .transact(xa)
  }
}

