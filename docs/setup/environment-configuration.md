# Environment Configuration

Never commit real credentials or `.env` files.

## Docker Compose `.env`

Run this from `lms_platform`:

```powershell
.\scripts\new-lms-env.ps1
```

The script refuses to overwrite an existing `.env`. It creates placeholders or random values for:

- `LMS_DB_USER`
- `LMS_DB_PASSWORD`
- `LMS_JWT_SECRET`
- `LMS_AUTH_SERVICE_TOKEN`
- `LMS_QUIZ_SERVICE_TOKEN`
- `LMS_BACKUP_DIR`
- `LMS_FRONTEND_PORT`
- `LMS_GATEWAY_PORT`
- `GRAFANA_ADMIN_PASSWORD`

The repository's `.env.example` does not contain `GRAFANA_ADMIN_PASSWORD`; add it manually if Grafana is part of the Compose stack.

Required Compose variables are checked by the Compose file. JWT and internal service tokens must be at least 32 UTF-8 bytes.

## Direct local execution

Set matching values in each PowerShell terminal or process environment:

```powershell
$env:LMS_DB_USER = "lms_app"
$env:LMS_DB_PASSWORD = "<database-password>"
$env:LMS_JWT_SECRET = "<at-least-32-byte-random-value>"
$env:LMS_AUTH_SERVICE_TOKEN = "<at-least-32-byte-random-value>"
$env:LMS_QUIZ_SERVICE_TOKEN = "<at-least-32-byte-random-value>"
```

Generate independent values:

```powershell
$env:LMS_JWT_SECRET = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(48))
$env:LMS_AUTH_SERVICE_TOKEN = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(48))
$env:LMS_QUIZ_SERVICE_TOKEN = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(48))
```

## Frontend

Direct Vite development defaults to `http://localhost:8080`. Set `VITE_API_BASE_URL` to override it. Production builds use an empty base URL unless configured.

## Kubernetes

The application manifests read credentials from Secret `lms-app-secrets` with these keys:

- `LMS_DB_USER`
- `LMS_DB_PASSWORD`
- `LMS_JWT_SECRET`
- `LMS_AUTH_SERVICE_TOKEN`
- `LMS_QUIZ_SERVICE_TOKEN`

Create or manage this Secret outside source control. Grafana Helm configuration also uses Secret `grafana-admin`.
