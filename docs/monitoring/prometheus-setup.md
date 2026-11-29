# Prometheus Setup

## Docker Compose

The Compose service uses `prom/prometheus:v3.5.0` and reads `monitoring/prometheus/prometheus.yml`.

It scrapes every 15 seconds:

| Job | Target | Metrics path |
|---|---|---|
| `api-gateway` | `api-gateway:9080` | `/actuator/prometheus` |
| `auth-service` | `auth-service:8081` | `/actuator/prometheus` |
| `user-service` | `user-service:8082` | `/actuator/prometheus` |
| `course-service` | `course-service:8083` | `/actuator/prometheus` |
| `quiz-service` | `quiz-service:8084` | `/actuator/prometheus` |

Open the Compose Prometheus UI at `http://localhost:9091`. Check targets at `/targets`.

## Kubernetes

The Kubernetes Prometheus installation is in namespace `monitoring`. Repository values enable:

- Prometheus server with a 5-day retention and 5 GiB PVC.
- Kube-state-metrics.
- Prometheus node exporter.
- Prometheus pushgateway.
- Alertmanager disabled.

Inspect it with:

```powershell
kubectl get pods,services -n monitoring
kubectl port-forward service/prometheus-server 9090:80 -n monitoring
```

Then open `http://localhost:9090`. The LMS service Pods and Services include Prometheus scrape annotations. Kubernetes node and container metrics come from the node exporter and kube-state-metrics.
