# ─── BUILD ─────────────────────────────────
FROM eclipse-temurin:27-jdk AS build

WORKDIR /app

COPY . .

RUN chmod +x ./mvnw

RUN ./mvnw dependency:go-offline

RUN ./mvnw package -DskipTests

# ─── RUNTIME ───────────────────────────────
FROM eclipse-temurin:27-jre AS runtime

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8081

ENTRYPOINT ["tail", "-f", "/dev/null"]
