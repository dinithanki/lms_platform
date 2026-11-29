# LearnSphere LMS Platform

## 🎥 Project Demo

▶️ [Watch Full Project Demo on YouTube](https://youtu.be/WP57oLHemmk)

LearnSphere is a role-based Learning Management System implemented as a React/Vite frontend with five Spring Boot services. It supports course catalogs and content, student enrollment and progress, quizzes and certificates, profile management, and administrator operations.

> The project is under active development. Setup and feature details below reflect the current source and configuration.

## Project overview

The platform separates authentication, user profiles, courses, quizzes, gateway routing, and presentation concerns into independently built services. PostgreSQL is divided into service-owned databases. Kafka carries enrollment events from the course service to the user service.

## Main objectives

- Provide a practical microservices LMS.
- Demonstrate role-based access and course ownership.
- Separate service data with dedicated PostgreSQL databases.
- Support direct local execution, Docker Compose, and Kubernetes/Kind.
- Expose Spring Boot health and metrics endpoints to Prometheus.

## Key features

- Registration and login with JWT authentication.
- Student course catalog, enrollment, progress, quizzes, and certificates.
- Instructor/course-owner course and module management.
- Admin user and course management.
- Profile images and user activity data.
- Kafka enrollment events and a course-service outbox.
- Docker and Kind deployment paths.
- Docker and Kubernetes monitoring.

## User roles

| Role | Current implementation |
|---|---|
| Student | Browse courses, view course details, enroll, track learning, take published quizzes, view own attempts and certificates. |
| Instructor | Course ownership checks exist and course administration UI routes are implemented; the actual frontend role routing primarily exposes course management to `ADMIN`. Verify user-role records before relying on instructor-specific authorization. |
| Admin | Manage users and roles, delete users, and access admin course-management UI. Course mutations also require ownership in applicable backend logic. |

## Technology stack

| Area | Technology |
|---|---|
| Frontend | React 19, Vite, React Router, Axios, Zustand, Tailwind CSS |
| Backend | Java 17, Spring Boot, Spring Security, Spring Cloud Gateway |
| Databases | PostgreSQL 18, Spring Data JPA, Flyway |
| Messaging | Apache Kafka in KRaft mode |
| Containers | Docker, Docker Compose |
| Kubernetes | Kind, kubectl, Helm values |
| Monitoring | Prometheus, Grafana |
| CI | GitHub Actions |

## Architecture overview

```mermaid
flowchart LR
    Browser[React frontend]
    Gateway[API Gateway]
    Auth[Auth Service]
    User[User Service]
    Course[Course Service]
    Quiz[Quiz Service]
    PG[(PostgreSQL)]
    Kafka[(Kafka)]
    Prometheus[Prometheus]
    Grafana[Grafana]

    Browser --> Gateway
    Gateway --> Auth
    Gateway --> User
    Gateway --> Course
    Gateway --> Quiz
    Auth -->|auth_db| PG
    User -->|user_db| PG
    Course -->|course_db| PG
    Quiz -->|quiz_db| PG
    Course -->|outbox| Kafka
    Kafka --> User
    Gateway -->|/actuator/prometheus| Prometheus
    Auth -->|metrics| Prometheus
    User -->|metrics| Prometheus
    Course -->|metrics| Prometheus
    Quiz -->|metrics| Prometheus
    Prometheus --> Grafana
```

## Microservices

| Service | Responsibility | Port |
|---|---|---:|
| `api-gateway` | Routes `/api/**` requests | 8080 |
| `auth-service` | Authentication, JWT and role operations | 8081 |
| `user-service` | Profiles, uploads and enrollment events | 8082 |
| `course-service` | Courses, modules, enrollments, progress and certificates | 8083 |
| `quiz-service` | Quizzes, questions and attempts | 8084 |

## Databases

The LMS uses `auth_db`, `user_db`, `course_db`, and `quiz_db`. The auth and user services maintain separate copies of user identity/profile fields. The course service owns enrollment, progress, certificate and outbox data. The quiz service owns quiz, question and attempt data.

## Communication and integration

Browser traffic enters the gateway. Spring services validate JWTs and apply role or ownership checks. Course enrollment publishes `lms.course.student-enrolled` through Kafka; the user service consumes it. Quiz results are posted synchronously to the course service using an independent service token.

## Docker Compose

The Compose project provides PostgreSQL, all backend services, the frontend, Prometheus, and Grafana. Kafka is external and must use the existing `kafka_default` network.

Default host ports:

- Frontend: `http://localhost:3001`
- Gateway: `http://localhost:8085`
- Prometheus: `http://localhost:9091`
- Grafana: `http://localhost:3003`

## Kubernetes and Kind

The base manifests deploy one replica of each LMS workload into namespace `lms`. Services use ClusterIP inside the cluster; the frontend is NodePort `30080`. PostgreSQL and Kafka are external dependencies represented by manual EndpointSlices.

Monitoring runs in namespace `monitoring`. Prometheus includes node and kube-state metrics; Grafana uses the in-cluster Prometheus service.

## Local development without Kubernetes

Requirements: Java 17, Node.js 22 recommended, PostgreSQL, Kafka, Docker for infrastructure, and npm.

Start infrastructure:

```powershell
cd lms_platform
docker compose --project-name lms-platform --file docker-compose.lms.yml up -d lms-postgres
docker compose -f infra/kafka/compose.yml up -d
```

Generate local secrets only in a private environment:

```powershell
$env:LMS_JWT_SECRET = "<at-least-32-byte-random-value>"
$env:LMS_AUTH_SERVICE_TOKEN = "<at-least-32-byte-random-value>"
$env:LMS_QUIZ_SERVICE_TOKEN = "<at-least-32-byte-random-value>"
$env:KAFKA_BOOTSTRAP_SERVERS = "localhost:9092"
```

Run each service in a separate terminal:

```powershell
cd auth-service; .\mvnw.cmd spring-boot:run
cd user-service; .\mvnw.cmd spring-boot:run
cd course-service; .\mvnw.cmd spring-boot:run
cd quiz-service; .\mvnw.cmd spring-boot:run
cd api-gateway; .\mvnw.cmd spring-boot:run
```

Run the frontend:

```powershell
cd lms-frontend
npm ci
npm run dev
```

Direct local ports are gateway `8080`, auth `8081`, user `8082`, course `8083`, quiz `8084`, and Vite's reported port (normally `5173`). Direct frontend API calls default to `http://localhost:8080`.

Stop Java/Vite processes with `Ctrl+C`. Stop infrastructure with Docker Compose `stop` commands.

See [Local development setup](docs/setup/local-development-setup.md).

## Environment configuration

Use `scripts/new-lms-env.ps1` to create a private Compose `.env`:

```powershell
.\scripts\new-lms-env.ps1
```

The Compose file requires database, JWT, internal-service, backup, and Grafana values. Never commit real `.env` files or Kubernetes Secret values. See [Environment configuration](docs/setup/environment-configuration.md).

## Run with Docker Compose

```powershell
cd lms_platform
.\scripts\new-lms-env.ps1
docker compose -f infra/kafka/compose.yml up -d
docker compose --project-name lms-platform --file docker-compose.lms.yml build
docker compose --project-name lms-platform --file docker-compose.lms.yml up -d
docker compose --project-name lms-platform --file docker-compose.lms.yml ps
```

Stop the stack:

```powershell
docker compose --project-name lms-platform --file docker-compose.lms.yml stop
docker compose -f infra/kafka/compose.yml stop
```

Full details: [Docker deployment](docs/deployment/docker-deployment.md).

## Deploy with Kubernetes/Kind

```powershell
kind create cluster --name kind
kubectl create namespace lms
kubectl apply -f k8s/base/external-dependencies.yaml
kubectl apply -f k8s/base/kafka-service.yaml
kubectl apply -f k8s/base/applications.yaml
kubectl get deployments,pods,services,pvc -n lms -o wide
```

Create Secret `lms-app-secrets` before applying application manifests. The frontend is available at `http://localhost:30080` when the NodePort is reachable.

Full details: [Kubernetes deployment](docs/deployment/kubernetes-deployment.md).

## Application and monitoring URLs

| Environment | Service | URL |
|---|---|---|
| Direct | Frontend | Vite terminal URL, normally `http://localhost:5173` |
| Direct | Gateway | `http://localhost:8080` |
| Docker | Frontend | `http://localhost:3001` |
| Docker | Gateway | `http://localhost:8085` |
| Docker | Prometheus | `http://localhost:9091` |
| Docker | Grafana | `http://localhost:3003` |
| Kind | Frontend | `http://localhost:30080` |
| Kind | Grafana | Port-forward from `service/grafana` |
| Kind | Prometheus | Port-forward from `service/prometheus-server` |

## Testing and verification

There are 32 backend test source files across the five Java modules. CI also runs the frontend build. Backend tests require PostgreSQL and CI disables Kafka listener startup. Live Docker and Kind status was verified in the current environment; see [Verification results](docs/testing/verification-results.md).

Backend:

```powershell
cd api-gateway; .\mvnw.cmd test
cd auth-service; .\mvnw.cmd test
cd user-service; .\mvnw.cmd test
cd course-service; .\mvnw.cmd test
cd quiz-service; .\mvnw.cmd test
```

Frontend:

```powershell
cd lms-frontend
npm ci
npm run build
npm run lint
```

## Screenshots

![Kubernetes Grafana](docs/evidence/screenshots/01-kubernetes-grafana.png)

- [01 - Kubernetes Grafana](docs/evidence/screenshots/01-kubernetes-grafana.png)
- [02 - Docker Grafana](docs/evidence/screenshots/02-docker-grafana.png)
- [03 - Docker containers](docs/evidence/screenshots/03-docker-containers.png)
- [04 - Lens Kubernetes](docs/evidence/screenshots/04-lens-kubernetes.png)
- [05 - LMS system](docs/evidence/screenshots/05-lms-system.png)

## Demonstration videos

- [01 - LMS student demo](docs/evidence/videos/01-lms-student-demo.mp4): demonstrates the student learning experience.
- [02 - LMS admin, instructor and infrastructure demo](docs/evidence/videos/02-lms-admin-instructor-infrastructure-demo.mp4): demonstrates administrative/instructor workflows and deployment infrastructure.

## Documentation index

### Architecture

| Document | Description |
|---|---|
| [System architecture](docs/architecture/system-architecture.md) | Overall runtime architecture |
| [Microservices](docs/architecture/microservices.md) | Service responsibilities and routes |
| [Database architecture](docs/architecture/database-architecture.md) | PostgreSQL databases and relationships |
| [Communication and data flow](docs/architecture/communication-and-data-flow.md) | Authentication and service communication |

### Setup and configuration

- [Prerequisites](docs/setup/prerequisites.md)
- [Local development setup](docs/setup/local-development-setup.md)
- [Environment configuration](docs/setup/environment-configuration.md)
- [Troubleshooting](docs/setup/troubleshooting.md)

### Deployment

- [Docker deployment](docs/deployment/docker-deployment.md)
- [Kubernetes deployment](docs/deployment/kubernetes-deployment.md)
- [Deployment commands](docs/deployment/deployment-commands.md)

### Monitoring

- [Prometheus setup](docs/monitoring/prometheus-setup.md)
- [Grafana setup](docs/monitoring/grafana-setup.md)
- [Monitoring overview](docs/monitoring/monitoring-overview.md)

### Testing and limitations

- [Testing overview](docs/testing/testing-overview.md)
- [Verification results](docs/testing/verification-results.md)
- [Known limitations](docs/testing/known-limitations.md)

Complete documentation index: [docs/README.md](docs/README.md).

## Known limitations

- The project is still under active development.
- No license file was found.
- The course service has no module-deletion endpoint.
- Direct PostgreSQL setup is not fully automated.
- External Docker network IPs in Kubernetes EndpointSlices can require updating.
- The `start-lms.bat` monitoring URLs are outdated compared with the Compose file.
- Automated frontend unit tests are not defined.

See [Known limitations](docs/testing/known-limitations.md) for the full list.

## Future improvements

- Complete unverified course and quiz workflows.
- Add frontend unit and end-to-end tests.
- Replace environment-specific Kubernetes EndpointSlices with stable in-cluster dependencies or Helm-managed infrastructure.
- Align startup batch scripts with Compose ports.
- Expand monitoring dashboards and alert rules.
