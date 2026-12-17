#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="/usr/local/bin:$HOME/.orbstack/bin:$PATH"

echo "Adding ArgoCD Helm repository..."
helm repo add argo https://argoproj.github.io/argo-helm >/dev/null 2>&1 || true
helm repo update

echo "Installing/upgrading ArgoCD in namespace 'argocd' (pinned to node workload=infra)..."
helm upgrade --install argocd argo/argo-cd \
  --namespace argocd \
  --create-namespace \
  -f "$SCRIPT_DIR/values-infra.yaml" \
  --wait \
  --timeout 5m

echo "ArgoCD pods and node placement:"
kubectl get pods -n argocd -o wide

echo ""
echo "ArgoCD UI: http://localhost:8080"
echo "Username:  admin"
echo -n "Password:  "
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
echo ""
