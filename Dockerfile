FROM node:22-bookworm-slim AS frontend-build
WORKDIR /app
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npx ng build --configuration production

FROM maven:3.9-eclipse-temurin-21 AS backend-build
WORKDIR /app
COPY backend/ ./
COPY --from=frontend-build /app/dist/frontend/browser/ \
     src/main/resources/static/
RUN mvn -B -DskipTests clean package

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=backend-build \
     /app/target/backend-0.0.1-SNAPSHOT.jar app.jar
COPY backend/src/main/resources/certs/mysql-truststore.p12 /app/mysql-truststore.p12
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=55.0", "-Djavax.net.ssl.trustStore=/app/mysql-truststore.p12", "-Djavax.net.ssl.trustStorePassword=changeit", "-jar", "app.jar"]