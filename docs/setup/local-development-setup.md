# Local Development Setup

This workflow runs the LMS on the host without Kubernetes.

## 1. Clone and open

```powershell
git clone <repository-url>
cd <repository-directory>\lms_platform
code .
```

Use `lms_platform` as the project root for Docker Compose and the service folders.

## 2. Start PostgreSQL

Direct local execution requires databases to exist: `auth_db`, `user_db`, `course_db`, and `quiz_db`. Docker can provide PostgreSQL even while Java services run on the host:

```powershell
docker compose --project-name lms-platform --file docker-compose.lms.yml up -d lms-postgres
docker compose --project-name lms-platform --file docker-compose.lms.yml ps
```

PostgreSQL is not published to the host in the Compose file, so direct services should use a host-running PostgreSQL instance or map a port explicitly. The simplest repository-supported setup is to run the full LMS through Docker Compose. For direct Java execution, configure `SPRING_DATASOURCE_*` with an accessible PostgreSQL server.

## 3. Start Kafka

Kafka is required for the course enrollment event flow. The user service can start with Kafka unavailable, but published enrollment events cannot be consumed until Kafka is running.

```powershell
docker compose -f infra/kafka/compose.yml up -d
docker compose -f infra/kafka/compose.yml ps
```

Set `KAFKA_BOOTSTRAP_SERVERS=localhost:9092` for Java processes on Windows. For container processes, the Compose address is `kafka:29092`.

## 4. Configure environment variables

Use a single PowerShell window with all variables:

```powershell
$env:SPRING_DATASOURCE_USERNAME = "lms_app"
$env:SPRING_DATASOURCE_PASSWORD = "<database-password>"
$env:LMS_JWT_SECRET = "<at-least-32-byte-random-value>"
$env:LMS_AUTH_SERVICE_TOKEN = "<at-least-32-byte-random-value>"
$env:LMS_QUIZ_SERVICE_TOKEN = "<at-least-32-byte-random-value>"
$env:KAFKA_BOOTSTRAP_SERVERS = "localhost:9092"
```

## 5. Run backend services

Open a separate PowerShell window for each service.

```powershell
cd auth-service
.\mvnw.cmd spring-boot:run
```

```powershell
cd user-service
.\mvnw.cmd spring-boot:run
```

```powershell
cd course-service
.\mvnw.cmd spring-boot:run
```

```powershell
cd quiz-service
.\mvnw.cmd spring-boot:run
```

```powershell
cd api-gateway
.\mvnw.cmd spring-boot:run
```

The gateway defaults to port `8080`. Direct backend ports are 8081, 8082, 8083, and 8084.

## 6. Run the frontend

```powershell
cd lms-frontend
npm ci
npm run dev
```

Vite prints its host and port, normally `http://localhost:5173`. Development API calls default to `http://localhost:8080`.

## 7. Verify services

```powershell
Invoke-WebRequest http://localhost:8080/actuator/health
Invoke-WebRequest http://localhost:8081/actuator/health
Invoke-WebRequest http://localhost:8082/actuator/health
Invoke-WebRequest http://localhost:8083/courses
Invoke-WebRequest http://localhost:8084/actuator/health
```

Open `http://localhost:5173` and register or sign in. Verify public course reads through `http://localhost:8080/api/courses`.

## 8. Stop services

Press `Ctrl+C` in each Java and Vite terminal. Stop Kafka if it was started only for this workspace:

```powershell
docker compose -f infra/kafka\compose.yml stop
```

Do not use Compose volume flags for routine shutdown.
