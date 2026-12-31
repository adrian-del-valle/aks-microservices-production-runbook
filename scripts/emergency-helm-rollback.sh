#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Script: emergency-helm-rollback.sh
# Purpose: Safe, interactive emergency rollback for a Helm release on AKS
# Usage: ./emergency-helm-rollback.sh <release-name> <namespace> [revision]
# ==============================================================================

RELEASE="${1:?Usage: $0 <release-name> <namespace> [revision]}"
NAMESPACE="${2:?Usage: $0 <release-name> <namespace> [revision]}"
REVISION="${3:-0}" # 0 = previous revision

echo "=== Helm Release History: $RELEASE (namespace: $NAMESPACE) ==="
helm history "$RELEASE" -n "$NAMESPACE" --max 5

echo ""
read -r -p "Proceed with rollback of '$RELEASE' to revision $REVISION? (y/N): " confirm
if [[ "$confirm" =~ ^[Yy]$ ]]; then
  echo "Rolling back '$RELEASE' in '$NAMESPACE' to revision $REVISION..."
  helm rollback "$RELEASE" "$REVISION" -n "$NAMESPACE" --wait --timeout 5m

  echo -e "
--- Verifying Deployment Rollout Status ---"
  kubectl rollout status deployment -n "$NAMESPACE" -l "app.kubernetes.io/instance=$RELEASE" --timeout=3m || true

  echo -e "
--- Current Pods ---"
  kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/instance=$RELEASE" -o wide
  echo "Rollback completed."
else
  echo "Rollback aborted by user."
fi
