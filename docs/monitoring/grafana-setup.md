# Grafana Setup

## Docker Compose Grafana

Compose runs `grafana/grafana:12.0.0` at host `127.0.0.1:3003`, mapped to container port `3000`.

Configuration:

- Admin password from `GRAFANA_ADMIN_PASSWORD`.
- Sign-up disabled.
- Provisioning directory mounted from `monitoring/grafana/provisioning`.
- Dashboard JSON mounted from `monitoring/grafana/dashboards`.
- Datasource URL: `http://prometheus:9090`.

Open `http://localhost:3003`.

The provisioned Prometheus datasource is named `Prometheus`.

## Kubernetes Grafana

Grafana is installed in namespace `monitoring` using Helm values `grafana-values.yaml` at the workspace root.

Configuration:

- One replica.
- ClusterIP service.
- 2 GiB PVC.
- Existing Secret `grafana-admin`.
- Datasource URL: `http://prometheus-server.monitoring.svc.cluster.local`.

Access it without changing the service type:

```powershell
kubectl port-forward service/grafana 3000:80 -n monitoring
```

Open `http://localhost:3000`.
