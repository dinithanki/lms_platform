# Deployment Commands

## Docker Compose

```powershell
cd lms_platform
.\scripts\new-lms-env.ps1
docker compose -f infra/kafka/compose.yml up -d
docker compose --project-name lms-platform --file docker-compose.lms.yml build
docker compose --project-name lms-platform --file docker-compose.lms.yml up -d
docker compose --project-name lms-platform --file docker-compose.lms.yml ps
```

## Kind application deployment

Apply configuration:

```powershell
kubectl config use-context kind-kind
kubectl get namespace lms
kubectl apply -f k8s/base/external-dependencies.yaml
kubectl apply -f k8s/base/kafka-service.yaml
kubectl apply -f k8s/base/applications.yaml
```

## Update one or more deployed images

Use the repository script for interactive, commit-SHA-based updates:

```powershell
.\deploy\deploy.ps1
```

The script:

- Requires kubectl, Docker, and Kind.
- Refuses a context other than `kind-kind`.
- Refuses a missing `kind` cluster.
- Requires a full 40-character Git commit SHA.
- Pulls and loads selected GHCR images into Kind.
- Supports post-update rollback to the previously recorded image.

## Manual image update

```powershell
docker pull ghcr.io/<owner>/<repository>-<service>:sha-<full-40-character-sha>
kind load docker-image ghcr.io/<owner>/<repository>-<service>:sha-<full-40-character-sha> --name kind
kubectl set image deployment/<deployment> <container>=<image> -n lms
kubectl rollout status deployment/<deployment> -n lms --timeout=180s
```

Use the exact repository image names listed in `k8s/base/applications.yaml`.
