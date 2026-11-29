# Known Limitations

- The project is actively developed and some UI and backend workflows may be incomplete.
- No root license file was found. Documentation should not claim an open-source license.
- Direct local PostgreSQL setup is not automated by the LMS scripts: the Compose file publishes no PostgreSQL host port.
- Kafka is external to `docker-compose.lms.yml`; developers must start `infra/kafka/compose.yml` first or provide Kafka at `kafka:29092`.
- The Compose startup batch file prints Grafana `3002` and Prometheus `9090`, while the Compose file actually publishes Grafana `3003` and Prometheus `9091`.
- Kubernetes PostgreSQL and Kafka EndpointSlices contain environment-specific Docker network IP addresses. They may require updating after Docker network recreation.
- Kubernetes external dependencies are Service/EndpointSlice definitions rather than in-cluster PostgreSQL or Kafka Deployments.
- The course service does not expose module deletion.
- The frontend defines no dedicated INSTRUCTOR-only route; course management is presented to `ADMIN`, and backend ownership rules determine what course owner may mutate.
- Some context tests require real PostgreSQL and can fail if Flyway or database variables are misconfigured.
- Frontend unit tests are not defined; verification is currently build/lint-oriented.
- Live Docker and Kubernetes observations are environment snapshots, not permanent guarantees.
