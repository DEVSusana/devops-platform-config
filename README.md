# devops-platform-config

Central platform and infrastructure repository for the enterprise DevOps/DevSecOps lab.

## Contents

- `kind/` — 2-node Kubernetes (`kind`) cluster configuration (`infra` node + `apps` node) and bootstrap scripts.
- `argocd/` — Declarative Helm values and install script pinning ArgoCD exclusively to the `infra` node.
- `charts/generic-microservice/` — Reusable Helm Chart for FastAPI/HTTP microservices (Phase 2).
- `.github/workflows/` — Reusable CI/DevSecOps GitHub Actions workflows (`workflow_call`) (Phase 3–4).

## Quick Start (Phase 1)

```bash
# 1. Create the 2-node kind cluster (infra + apps)
./kind/create-cluster.sh

# 2. Install ArgoCD pinned to the infra node
./argocd/install-argocd.sh
```
