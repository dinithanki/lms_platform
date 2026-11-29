# System Architecture

LearnSphere is a role-based Learning Management System using a React/Vite frontend and Spring Boot backend microservices.

```mermaid
flowchart LR
    Browser[React/Vite browser application]
    Gateway[API Gateway :8080]
    Auth[Auth Service :8081]
    User[User Service :8082]
    Course[Course Service :8083]
    Quiz[Quiz Service :8084]
    Postgres[(PostgreSQL databases)]
    Kafka[(Kafka broker)]

    Browser -->|REST| Gateway
    Gateway --> Auth
    Gateway --> User
    Gateway --> Course
    Gateway --> Quiz
    Auth -->|auth_db| Postgres
    User -->|user_db| Postgres
    Course -->|course_db| Postgres
    Quiz -->|quiz_db| Postgres
    Course -->|student-enrolled event| Kafka
    Kafka --> User
```

## Runtime boundaries

- The browser is the sole user-facing client.
- The API Gateway exposes `/api/**` routes and forwards requests to internal services.
- Authentication consumers share a configured JWT signing secret.
- Auth and user services synchronize account changes through internal HTTP and Kafka-related application flows.
- PostgreSQL databases are isolated by service.
- Kafka carries course enrollment events to the user service.

## Role model

The frontend recognizes `STUDENT`, `INSTRUCTOR`, and `ADMIN`. The implementation also contains routing and backend checks for instructor-like course ownership. Course administration currently uses `ADMIN` role checks, while course ownership checks prevent an instructor or admin from managing courses they do not own.

The persisted roles and route behavior should be verified against account data. In particular, course service ownership logic is an important distinction between role labels and actual data ownership.
