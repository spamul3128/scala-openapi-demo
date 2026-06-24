package com.example

import com.example.api.UserEndpoints
import sttp.apispec.openapi.circe.yaml._
import sttp.tapir.docs.openapi.OpenAPIDocsInterpreter

object OpenAPIGenerator extends App {

  // Generate OpenAPI specification from Tapir endpoints
  val openApiDocs = OpenAPIDocsInterpreter().toOpenAPI(
    UserEndpoints.all,
    "User Management API",
    "1.0.0"
  )

  // Add server information
  val docsWithServers = openApiDocs.copy(
    servers = List(
      sttp.apispec.openapi.Server(
        url = "http://localhost:8080",
        description = Some("Local development server")
      )
    ),
    info = openApiDocs.info.copy(
      description = Some("REST API for managing users with full CRUD operations"),
      contact = Some(sttp.apispec.openapi.Contact(
        name = Some("API Support"),
        email = Some("support@example.com")
      ))
    )
  )

  // Convert to YAML
  val yamlString = docsWithServers.toYaml

  // Print to console
  println("=== OpenAPI Specification (YAML) ===")
  println(yamlString)
  println("\n=== OpenAPI Specification Generated Successfully ===")

  // Optionally write to file
  import java.io.PrintWriter
  val writer = new PrintWriter("openapi.yaml")
  try {
    writer.write(yamlString)
    println("OpenAPI spec written to: openapi.yaml")
  } finally {
    writer.close()
  }
}

