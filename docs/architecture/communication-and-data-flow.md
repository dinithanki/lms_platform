# Communication and Data Flow

## Authentication flow

```mermaid
sequenceDiagram
    actor User
    participant UI as React frontend
    participant Gateway as API Gateway
    participant Auth as Auth Service
    participant Services as Protected services

    User->>UI: Submit credentials
    UI->>Gateway: POST /api/auth/login
    Gateway->>Auth: Route login
    Auth-->>UI: JWT and user identity
    UI->>UI: Store session and restore auth
    UI->>Gateway: Request with Bearer JWT
    Gateway->>Services: Route to service
    Services->>Services: Validate JWT, role and ownership
```

## Synchronous communication

- Auth service calls the user service for profile synchronization.
- Quiz service calls the course service to persist quiz results.
- Frontend requests pass through the gateway.
- Course catalog reads are public; mutating and identity-specific endpoints apply backend authorization.

## Asynchronous communication

The course service stores enrollment events in `outbox_events`, with an outbox publisher sending `lms.course.student-enrolled` to Kafka. The user service is the consumer. Kafka is external infrastructure: the LMS Compose file attaches to the existing `kafka_default` network but does not create Kafka.

## Local addresses

- Direct Java services: backend ports 8081-8084 and gateway 8080.
- Docker Compose: gateway `8085`, frontend `3001`, Prometheus `9091`, Grafana `3003` on this repository's current defaults.
- Kubernetes: frontend NodePort `30080`; internal service ports remain 8080-8084.
