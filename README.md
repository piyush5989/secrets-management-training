# Employee Service

Minimal Spring Boot service used as an intentionally insecure starting point for
secrets-management training. The dummy database credentials are committed on
purpose; never use this pattern for real credentials.

## Prerequisites

- Java 21
- Docker with Docker Compose
- Windows PowerShell

Maven is downloaded and run by the included wrapper. Do not use global Maven.

## Setup and run

```powershell
docker compose up -d --wait
.\mvnw.cmd clean package
.\mvnw.cmd spring-boot:run
```

The final command stays in the foreground. In another PowerShell window, verify
the five seeded records:

```powershell
Invoke-RestMethod http://localhost:8080/api/employees | Format-Table
```

Expected names are Avery Chen, Jordan Patel, Morgan Rivera, Riley Thompson, and
Casey Okafor. Both PostgreSQL and the HTTP server bind to localhost.

## Cleanup

Stop the application with `Ctrl+C`, then remove the container and its database
volume:

```powershell
docker compose down -v
```
