# Monitoring Overview

```mermaid
flowchart TD
    subgraph Docker[Docker Compose monitoring]
        DP[Prometheus :9090 container]
        DG[Grafana :3000 container]
        D1[Gateway :9080]
        D2[Backend service metrics :8081-8084]
        DP -->|scrape| D1
        DP -->|scrape| D2
        DG -->|Prometheus datasource| DP
    end

    subgraph Kind[Kubernetes monitoring]
        KP[Prometheus server]
        KG[Grafana]
        KS[Kube-state-metrics]
        KN[Node exporter]
        LA[LMS service annotations]
        KP -->|cluster and service scraping| KS
        KP -->|node metrics| KN
        KP -->|actuator metrics| LA
        KG -->|cluster DNS datasource| KP
    end
```

## Application metrics

The API Gateway and backend Spring Boot services expose health and Prometheus Actuator endpoints. Gateway metrics use management port `9080`; Spring service metrics use their application ports.

Useful direct endpoints:

```text
http://localhost:8081/actuator/prometheus
http://localhost:8082/actuator/prometheus
http://localhost:8083/actuator/prometheus
http://localhost:8084/actuator/prometheus
http://localhost:9080/actuator/prometheus
```

These correspond to Compose's internal service names and only expose host access if ports are forwarded or published. Compose exposes Prometheus rather than individual actuator ports.
