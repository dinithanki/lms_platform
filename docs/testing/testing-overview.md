# Testing Overview

## Automated backend tests

Each Java module contains source tests. Run modules individually:

```powershell
cd api-gateway
.\mvnw.cmd test

cd ../auth-service
.\mvnw.cmd test

cd ../user-service
.\mvnw.cmd test

cd ../course-service
.\mvnw.cmd test

cd ../quiz-service
.\mvnw.cmd test
```

The tests cover areas such as authorization, ownership, internal service tokens, JWT compatibility, Kafka event consumption, enrollment outbox behavior, and certificate rendering.

Spring context tests require each configured PostgreSQL database. The CI workflow creates a separate database for every matrix service and disables the Kafka listener.

## Automated frontend verification

```powershell
cd lms-frontend
npm ci
npm run build
npm run lint
```

The CI workflow runs `npm ci` and `npm run build`. It does not currently define a frontend unit-test script.

## Docker and Kubernetes verification

Use `docker compose ps` and `kubectl get ...` as described in the deployment documents. These commands verify process readiness but do not prove every user workflow.
