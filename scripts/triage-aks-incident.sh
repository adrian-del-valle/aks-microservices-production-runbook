#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Script: triage-aks-incident.sh
# Purpose: First-5-minutes diagnostic triage for AKS microservices outages
# Usage: ./triage-aks-incident.sh [namespace]
# ==============================================================================

NAMESPACE="${1:-default}"
TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M:%S UTC")

echo "=================================================================="
echo " AKS INCIDENT TRIAGE | Namespace: [$NAMESPACE]"
echo " Timestamp: $TIMESTAMP"
echo "=================================================================="

echo -e "
--- 1. Node Status ---"
kubectl get nodes -o wide

echo -e "
--- 2. Unhealthy / Non-Running Pods ---"
kubectl get pods -n "$NAMESPACE" \
  --field-selector=status.phase!=Running,status.phase!=Succeeded -o wide || true

echo -e "
--- 3. High Restart Count Pods (>= 2 restarts) ---"
kubectl get pods -n "$NAMESPACE" -o custom-columns='NAME:.metadata.name,STATUS:.status.phase,RESTARTS:.status.containerStatuses[*].restartCount,NODE:.spec.nodeName' || true

echo -e "
--- 4. Recent Warning Events (Last 25) ---"
kubectl get events -n "$NAMESPACE" \
  --field-selector type=Warning --sort-by='.lastTimestamp' | tail -n 25 || true

echo -e "
--- 5. Top CPU/Memory Pods ---"
kubectl top pods -n "$NAMESPACE" --sort-by=memory 2>/dev/null || echo "Metrics server unavailable"

echo -e "
--- 6. Ingress, Services & Endpoints ---"
kubectl get ingress,svc,endpoints -n "$NAMESPACE"

echo -e "
--- 7. HPA & PDB Status ---"
kubectl get hpa,pdb -n "$NAMESPACE" 2>/dev/null || echo "No HPA/PDB resources found"

echo -e "
--- 8. Pending Helm Releases (if any) ---"
helm list -n "$NAMESPACE" --pending 2>/dev/null || echo "Helm not available or no pending releases"

echo -e "
=================================================================="
echo " Triage complete. Next step: check Lens Events & AppInsights KQL."
echo "=================================================================="
