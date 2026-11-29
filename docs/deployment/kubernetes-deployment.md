# Kubernetes Deployment

The repository uses a local single-node Kind cluster named `kind`.

## Manifests

The base manifests are in `k8s/base`:

- `applications.yaml`: PVC, deployments, ClusterIP services, and frontend NodePort.
- `external-dependencies.yaml`: external PostgreSQL and Kafka services plus manual EndpointSlices.
- `kafka-service.yaml`: a second Kafka service and EndpointSlice definition.

The namespace is `lms`.

## Cluster assumptions

- Kind context: `kind-kind`.
- Cluster name: `kind`.
- Node: one `kind-control-plane` node in the observed environment.
- PostgreSQL and Kafka are outside the Kind cluster and are referenced by Docker network addresses in EndpointSlices.
- Application images use GHCR repositories and the `latest` or SHA tags.

## Create the cluster and namespace

```powershell
kind create cluster --name kind
kubectl cluster-info --context kind-kind
kubectl create namespace lms
```

If the namespace, cluster, and external services already exist, do not recreate data-bearing infrastructure unnecessarily.

## Apply credentials and manifests

Create `lms-app-secrets` in the `lms` namespace using Kubernetes Secret tooling, not source-controlled YAML. The secret keys are:

```text
LMS_DB_USER
LMS_DB_PASSWORD
LMS_JWT_SECRET
LMS_AUTH_SERVICE_TOKEN
LMS_QUIZ_SERVICE_TOKEN
```

Then apply the base manifests:

```powershell
kubectl apply -f k8s/base/external-dependencies.yaml
kubectl apply -f k8s/base/kafka-service.yaml
kubectl apply -f k8s/base/applications.yaml
```

## Verify workloads

```powershell
kubectl get deployments,pods,services,pvc -n lms -o wide
kubectl rollout status deployment/auth-service -n lms --timeout=180s
kubectl rollout status deployment/user-service -n lms --timeout=180s
kubectl rollout status deployment/course-service -n lms --timeout=180s
kubectl rollout status deployment/quiz-service -n lms --timeout=180s
kubectl rollout status deployment/api-gateway -n lms --timeout=180s
kubectl rollout status deployment/lms-frontend -n lms --timeout=180s
```

## Access frontend

The frontend service is `NodePort` with node port `30080`:

```text
http://localhost:30080
```

The service only works while the Kind node exposes the port. Docker Desktop and Kind port forwarding behavior can differ if the node service is not reachable at localhost.

## Lens

In Lens, select context `kind-kind`, open namespace `lms`, and inspect Deployments, Pods, Services, and the `user-profile-uploads` PVC. Use Pod logs and Events for startup failures.
