# Docker Deployment

The LMS Compose file is `docker-compose.lms.yml` in `lms_platform`.

## Services

| Compose service | Purpose | Host exposure |
|---|---|---|
| `lms-postgres` | PostgreSQL 18 and LMS databases | Internal only |
| `lms-db-restore` | Optional restore profile | None |
| `kafka-ready` | Health dependency against external Kafka | Internal only |
| `auth-service` | Authentication | Internal 8081 |
| `user-service` | Profiles and Kafka consumer | Internal 8082 |
| `course-service` | Courses and enrollment | Internal 8083 |
| `quiz-service` | Quizzes | Internal 8084 |
| `api-gateway` | REST gateway | Host `${LMS_GATEWAY_PORT:-8085}` |
| `lms-frontend` | React/Nginx frontend | Host `${LMS_FRONTEND_PORT:-3001}` |
| `prometheus` | Metrics | `127.0.0.1:9091` |
| `grafana` | Dashboards | `127.0.0.1:3003` |

The Compose file uses networks `lms-platform-backend` and external network `kafka_default`.

## Prepare environment

```powershell
cd lms_platform
.\scripts\new-lms-env.ps1
docker compose --project-name lms-platform --file docker-compose.lms.yml config --quiet
```

The last command validates the Compose configuration without starting containers.

## Start Kafka and LMS

```powershell
docker compose -f infra/kafka/compose.yml up -d
docker compose --project-name lms-platform --file docker-compose.lms.yml build
docker compose --project-name lms-platform --file docker-compose.lms.yml up -d
docker compose --project-name lms-platform --file docker-compose.lms.yml ps
```

The startup script `start-lms.bat` starts Kafka and the LMS stack. It also prints monitoring URLs; its displayed Grafana and Prometheus ports are outdated, so use the ports in `docker-compose.lms.yml`: Grafana `3003` and Prometheus `9091`.

## Optional database restore

Place backups in the directory configured by `LMS_BACKUP_DIR`, then run:

```powershell
.\scripts\restore-lms-databases.ps1
```

The restore starts PostgreSQL and restores custom-format backups read-only. Existing target databases must already have the expected schema state; the script does not delete or clean database state.

## Logs and troubleshooting

```powershell
docker compose --project-name lms-platform --file docker-compose.lms.yml logs --follow
docker compose --project-name lms-platform --file docker-compose.lms.yml logs --follow api-gateway
docker compose --project-name lms-platform --file docker-compose.lms.yml ps
docker compose --project-name lms-platform --file docker-compose.lms.yml config
```

## Shutdown

```powershell
docker compose --project-name lms-platform --file docker-compose.lms.yml stop
docker compose -f infra/kafka/compose.yml stop
```

`stop-lms.bat` performs the same container stop operations and preserves named volumes. For a more complete Compose shutdown, `down` may be used when container and network removal is desired; omit `-v` so LMS and Kafka data remain available.
