# === Stage 1: Build the application ===
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Cache dependencies first to speed up subsequent builds
COPY pom.xml .
RUN mvn dependency:go-offline

# Copy source code and package the JAR
COPY src ./src
RUN mvn clean package -DskipTests

# === Stage 2: Create the lightweight runtime image ===
FROM eclipse-temurin:21-jre
WORKDIR /app

# Create a non-root user for security
RUN addgroup --system spring && adduser --system --ingroup spring spring
USER spring:spring

# Copy only the built JAR from the build stage
COPY --from=build /app/target/*.jar app.jar

# Document the default Spring Boot port
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "app.jar"]
