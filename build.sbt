name := "scala-openapi-demo"

version := "0.1.0"

scalaVersion := "2.13.12"

libraryDependencies ++= Seq(
  // Tapir - Type-safe, declarative API endpoints
  "com.softwaremill.sttp.tapir" %% "tapir-core" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-http4s-server" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-openapi-docs" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-swagger-ui-bundle" % "1.9.0",
  "com.softwaremill.sttp.tapir" %% "tapir-json-circe" % "1.9.0",

  // OpenAPI Circe YAML support
  "com.softwaremill.sttp.apispec" %% "openapi-circe-yaml" % "0.7.0",

  // HTTP4S - HTTP server
  "org.http4s" %% "http4s-blaze-server" % "0.23.15",
  "org.http4s" %% "http4s-dsl" % "0.23.15",
  "org.http4s" %% "http4s-circe" % "0.23.15",

  // Circe - JSON library
  "io.circe" %% "circe-core" % "0.14.6",
  "io.circe" %% "circe-generic" % "0.14.6",
  "io.circe" %% "circe-parser" % "0.14.6",

  // Cats Effect for functional effects
  "org.typelevel" %% "cats-effect" % "3.5.2",

  // Doobie - Database library
  "org.tpolecat" %% "doobie-core" % "1.0.0-RC4",
  "org.tpolecat" %% "doobie-postgres" % "1.0.0-RC4",
  "org.tpolecat" %% "doobie-hikari" % "1.0.0-RC4",

  // PostgreSQL JDBC Driver
  "org.postgresql" % "postgresql" % "42.6.0",

  // Logging
  "ch.qos.logback" % "logback-classic" % "1.4.11"
)

// Compiler options
scalacOptions ++= Seq(
  "-deprecation",
  "-feature",
  "-unchecked",
  "-Xfatal-warnings"
)

// Assembly configuration for building fat JARs
assembly / assemblyJarName := "scala-openapi-demo.jar"
assembly / mainClass := Some("com.example.MainDBNoSwagger")

// Merge strategy for assembly to handle duplicate files
assembly / assemblyMergeStrategy := {
  case PathList("META-INF", "resources", "webjars", xs @ _*) => MergeStrategy.first
  case PathList("META-INF", "resources", xs @ _*) => MergeStrategy.first
  case PathList("META-INF", xs @ _*) => xs match {
    case "MANIFEST.MF" :: Nil => MergeStrategy.discard
    case "services" :: _ => MergeStrategy.concat
    case "maven" :: _ => MergeStrategy.discard
    case _ => MergeStrategy.discard
  }
  case "reference.conf" => MergeStrategy.concat
  case "application.conf" => MergeStrategy.concat
  case x if x.endsWith(".proto") => MergeStrategy.first
  case PathList("module-info.class") => MergeStrategy.discard
  case x =>
    val oldStrategy = (assembly / assemblyMergeStrategy).value
    oldStrategy(x)
}

