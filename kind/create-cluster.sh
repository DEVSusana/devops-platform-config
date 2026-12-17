#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLUSTER_NAME="devops-lab"

export PATH="/usr/local/bin:$HOME/.orbstack/bin:$PATH"

if kind get clusters | grep -qx "$CLUSTER_NAME"; then
  echo "Cluster '$CLUSTER_NAME' already exists."
else
  echo "Creating 2-node kind cluster '$CLUSTER_NAME' (infra + apps)..."
  kind create cluster --config "$SCRIPT_DIR/cluster-config.yaml"
fi

echo "Verifying cluster nodes and workload labels:"
kubectl get nodes --show-labels
