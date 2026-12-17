#!/usr/bin/env bash
set -euo pipefail

# Installs GitHub Actions Runner Controller (ARC) in the local kind cluster
# pinned strictly to the 'infra' node (workload=infra).
#
# Prerequisites:
#   A GitHub Personal Access Token (PAT) with 'repo' scope exported as GITHUB_PAT.
#   Example:
#     GITHUB_PAT="ghp_..." ./install-arc.sh

if [ -z "${GITHUB_PAT:-}" ]; then
  echo "Error: export GITHUB_PAT (with 'repo' scope) before running this script."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="/usr/local/bin:$HOME/.orbstack/bin:$PATH"

echo "1. Installing ARC controller in namespace 'arc-systems' (pinned to infra node)..."
helm upgrade --install arc \
  --namespace arc-systems --create-namespace \
  --set nodeSelector.workload=infra \
  --set 'tolerations[0].key=node-role.kubernetes.io/control-plane' \
  --set 'tolerations[0].operator=Exists' \
  --set 'tolerations[0].effect=NoSchedule' \
  oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller \
  --wait

echo "2. Creating GitHub PAT secret in namespace 'arc-runners'..."
kubectl create namespace arc-runners --dry-run=client -o yaml | kubectl apply -f -
kubectl -n arc-runners create secret generic arc-github-secret \
  --from-literal=github_token="${GITHUB_PAT}" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "3. Installing Runner Scale Set 'arc-devops-lab' (pinned to infra node)..."
helm upgrade --install arc-devops-lab \
  --namespace arc-runners \
  -f "$SCRIPT_DIR/values-runner-infra.yaml" \
  oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set \
  --wait

echo "ARC installed! Set runs_on: arc-devops-lab in your caller workflow to run jobs in your infra node."
kubectl get pods -n arc-systems -o wide
kubectl get pods -n arc-runners -o wide
