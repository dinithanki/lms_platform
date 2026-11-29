# Verification Results

This page records observations made against the current environment. They are point-in-time and should be repeated after configuration changes.

## Docker Compose

At verification time, the LMS Compose stack reported all application, database, Kafka-ready, Prometheus, and Grafana containers as running. Application health checks included:

- PostgreSQL: healthy.
- Gateway: healthy.
- Auth, user, course, and quiz services: healthy.
- Frontend: healthy.
- Kafka-ready dependency: healthy.

Compose currently published:

| Component | URL |
|---|---|
| Frontend | `http://localhost:3001` |
| Gateway | `http://localhost:8085` |
| Prometheus | `http://127.0.0.1:9091` |
| Grafana | `http://127.0.0.1:3003` |

## Kubernetes

At verification time, namespace `lms` contained six available Deployments: auth, user, course, quiz, gateway, and frontend. Their Pods were Running and the frontend NodePort was `30080`.

Namespace `monitoring` contained Running Pods for Grafana, Prometheus server, kube-state-metrics, node exporter, and pushgateway.

## Evidence

Five screenshots and two demonstration videos already exist under `docs/evidence`. No evidence file needs to be fabricated.
