# Prerequisites

The repository's Java modules compile with Java 17. The CI workflow explicitly uses Temurin 17 for backend tests and Node.js 22 for frontend builds.

| Requirement | Use | Repository evidence |
|---|---|---|
| Java 17 | Run or test Spring Boot services | All five POMs set `java.version` to 17 |
| Maven Wrapper | Build backend modules | `mvnw`/`mvnw.cmd` in every service |
| Node.js 22 recommended | Reproduce the verified frontend build | GitHub Actions uses Node.js 22 |
| npm | Install frontend dependencies | `package-lock.json` is present |
| Docker Desktop | Compose and Kind workflows | `docker-compose.lms.yml` and scripts |
| Docker Compose v2 | Start Compose projects | Commands use `docker compose` |
| PostgreSQL client | Optional database verification and backup restoration | `psql`/`pg_restore` used by scripts |
| Kind and kubectl | Kubernetes/Kind deployment | Deployment script requires both |
| Helm | Kubernetes Prometheus/Grafana installation | Repository contains Helm values |

Use PowerShell from the repository root for the commands in this documentation.
