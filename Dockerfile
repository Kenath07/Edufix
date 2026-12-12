# syntax=docker/dockerfile:1

# ---------- build ----------
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build
COPY pom.xml .
RUN mvn -q dependency:go-offline -B
COPY src ./src
RUN mvn -q -DskipTests package

# ---------- runtime ----------
FROM eclipse-temurin:17-jre
WORKDIR /app

# Non-root user. /data/uploads is the persistent volume for files.
RUN useradd --system --create-home --uid 10001 edufix \
 && mkdir -p /data/uploads \
 && chown -R edufix:edufix /data /app
USER edufix

COPY --from=build /build/target/edufix.war /app/edufix.war

# Secrets come from the environment at runtime (see docker-compose.yml).
ENV SPRING_PROFILES_ACTIVE=prod \
    UPLOAD_DIR=/data/uploads \
    PORT=8080

EXPOSE 8080
VOLUME ["/data/uploads"]

ENTRYPOINT ["java", "-jar", "/app/edufix.war"]
