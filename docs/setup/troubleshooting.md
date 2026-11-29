# Troubleshooting

## Database connection failure

- Confirm the PostgreSQL service is running.
- Confirm `SPRING_DATASOURCE_URL`, username, and password match a reachable server.
- Confirm `auth_db`, `user_db`, `course_db`, and `quiz_db` exist.
- Recheck Flyway migration logs.

## Service rejects JWT configuration

The backend expects `LMS_JWT_SECRET` and matching internal credentials. Regenerate independent values and restart every affected process.

## Gateway cannot reach a service

- Verify gateway variables `AUTH_SERVICE_URL`, `USER_SERVICE_URL`, `COURSE_SERVICE_URL`, and `QUIZ_SERVICE_URL`.
- Direct local defaults point to `localhost:8081` through `8084`.
- Compose addresses use service names such as `auth-service:8081`.
- Do not mix direct and Compose host values.

## Kafka consumer or publisher issues

- Start Kafka before enrollment events are exercised.
- Direct Java processes use `localhost:9092`.
- Compose and Kubernetes processes use `kafka:29092`.
- Inspect broker logs and wait for the Kafka health check.

## Frontend calls fail

- Direct Vite mode calls `http://localhost:8080` unless `VITE_API_BASE_URL` is set.
- Compose production builds use an empty API base and the Nginx gateway proxy configuration, depending on the image build.
- Check browser network requests and gateway health.

## Docker port conflict

The Compose defaults are `3001` for the frontend and `8085` for the gateway. Change `LMS_FRONTEND_PORT` or `LMS_GATEWAY_PORT` in `.env` to available ports.

## Kubernetes pod restart loop

Inspect events and logs:

```powershell
kubectl get pods -n lms
kubectl describe pod <pod-name> -n lms
kubectl logs <pod-name> -n lms --all-containers
kubectl get endpointslices -n lms
```

Check that external PostgreSQL and Kafka EndpointSlices still point to reachable Docker network addresses.
