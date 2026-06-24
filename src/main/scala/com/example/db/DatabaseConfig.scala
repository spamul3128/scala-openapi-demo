package com.example.db

import cats.effect._
import cats.implicits._
import doobie._
import doobie.hikari.HikariTransactor
import doobie.implicits._
import scala.concurrent.ExecutionContext

/**
 * Database configuration and transactor setup
 */
object DatabaseConfig {

  case class DbConfig(
    driver: String = "org.postgresql.Driver",
    url: String = {
      // Build URL from components or use full URL if provided
      sys.env.get("DB_URL").getOrElse {
        val host = sys.env.getOrElse("DB_HOST", "localhost")
        val port = sys.env.getOrElse("DB_PORT", "5432")
        val database = sys.env.getOrElse("DB_NAME", "userdb")
        s"jdbc:postgresql://$host:$port/$database"
      }
    },
    user: String = sys.env.getOrElse("DB_USER", "postgres"),
    password: String = sys.env.getOrElse("DB_PASSWORD", "postgres"),
    poolSize: Int = sys.env.getOrElse("DB_POOL_SIZE", "10").toInt
  )

  /**
   * Create a HikariCP connection pool transactor
   * Cats Effect 3 version - no ContextShift needed
   */
  def createTransactor(config: DbConfig): Resource[IO, HikariTransactor[IO]] = {
    for {
      xa <- HikariTransactor.newHikariTransactor[IO](
        config.driver,
        config.url,
        config.user,
        config.password,
        ExecutionContext.global
      )
    } yield xa
  }

  /**
   * Create transactor with default configuration
   */
  def defaultTransactor: Resource[IO, HikariTransactor[IO]] = {
    createTransactor(DbConfig())
  }

  /**
   * Test database connection
   */
  def testConnection(xa: Transactor[IO]): IO[Boolean] = {
    sql"SELECT 1".query[Int].unique.transact(xa).map(_ == 1).handleErrorWith { err =>
      IO {
        println(s"Database connection test failed: ${err.getMessage}")
        false
      }
    }
  }

  /**
   * Initialize database schema (if needed)
   */
  def initializeSchema(xa: Transactor[IO]): IO[Unit] = {
    val createTableSql = sql"""
      CREATE TABLE IF NOT EXISTS users (
        id BIGSERIAL PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        email VARCHAR(255) NOT NULL UNIQUE,
        age INTEGER,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    """.update.run

    val createIndexSql = sql"""
      CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)
    """.update.run

    (createTableSql *> createIndexSql).transact(xa).void
  }
}

