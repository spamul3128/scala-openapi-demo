# Multi-stage Dockerfile for Scala application
# Stage 1: Build the application
FROM eclipse-temurin:11-jdk-jammy AS builder

# Install SBT
RUN apt-get update && \
    apt-get install -y curl gnupg && \
    echo "deb https://repo.scala-sbt.org/scalasbt/debian all main" | tee /etc/apt/sources.list.d/sbt.list && \
    echo "deb https://repo.scala-sbt.org/scalasbt/debian /" | tee /etc/apt/sources.list.d/sbt_old.list && \
    curl -sL "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x2EE0EA64E40A89B84B2DF73499E82A75642AC823" | apt-key add && \
    apt-get update && \
    apt-get install -y sbt && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy build files first for better caching
COPY build.sbt .
COPY project ./project

# Download dependencies (cached layer if build.sbt hasn't changed)
RUN sbt update

# Copy source code
COPY src ./src

# Build and create fat JAR with sbt assembly (includes all dependencies)
RUN sbt clean assembly

# Verify the JAR was created
RUN ls -lh /app/target/scala-2.13/

# Stage 2: Create the runtime image
FROM eclipse-temurin:11-jre-jammy

# Install useful utilities
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    curl \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Create app directory
WORKDIR /app

# Copy application fat JAR from builder (includes all dependencies)
COPY --from=builder /app/target/scala-2.13/scala-openapi-demo.jar /app/app.jar

# Create a non-root user
RUN useradd -m -u 1001 appuser && \
    chown -R appuser:appuser /app

USER appuser

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD curl -f http://localhost:8080/users || exit 1

# Set environment variables
ENV JAVA_OPTS="-Xmx512m -Xms256m"
ENV SERVER_PORT=8080
ENV DB_HOST=postgres
ENV DB_PORT=5432
ENV DB_NAME=userdb
ENV DB_USER=postgres
ENV DB_PASSWORD=postgres

# Run the application (fat JAR with proper manifest and all dependencies)
CMD ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]

