# Runbook 03: Storage & Scheduling Errors (Errors 12–15)

## 12. Pods Stuck in `Pending`
* **Symptom:** Pod never gets scheduled onto a node.
* **Diagnose:**
  ```bash
  kubectl describe pod <pod> -n <ns>
  ```
* **Fix:** Read the `FailedScheduling` message. Scale up the node pool, reduce CPU/memory requests, or add matching `tolerations` / `nodeSelector`.

## 13. PVC Stuck in `Pending` / `FailedMount`
* **Symptom:** Azure Disk or Azure File volume fails to bind or mount (often Availability Zone mismatch).
* **Diagnose:**
  ```bash
  kubectl describe pvc <pvc-name> -n <ns>
  ```
* **Fix:** Ensure the StorageClass matches the pod's availability zone (use `managed-csi` with `WaitForFirstConsumer`). Never blindly delete a PVC to avoid data loss.

## 14. HPA Not Scaling (`<unknown>/70%`)
* **Symptom:** Horizontal Pod Autoscaler shows `<unknown>` metrics and does not add replicas.
* **Diagnose:**
  ```bash
  kubectl get hpa -n <ns>
  kubectl top nodes
  ```
* **Fix:** Ensure every container defines `resources.requests.cpu` (or memory) and verify `metrics-server` is running in `kube-system`.

## 15. Cluster Autoscaler Failing (`SubnetIsFull` / `QuotaExceeded`)
* **Symptom:** Pending pods do not trigger new AKS nodes.
* **Diagnose:**
  ```bash
  kubectl get cm cluster-autoscaler-status -n kube-system -o yaml
  ```
* **Fix:** Request a vCPU quota increase in Azure Portal or expand/add a secondary node pool subnet.