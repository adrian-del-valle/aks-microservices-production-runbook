# Runbook 05: AKS Node & Control Plane Errors (Errors 19–20)

## 19. AKS Node `NotReady`
* **Symptom:** One or more nodes show `NotReady` in `kubectl get nodes`.
* **Diagnose:**
  ```bash
  kubectl describe node <node-name>
  ```
  Inspect `Conditions`: `MemoryPressure`, `DiskPressure`, `PIDPressure`.
* **Fix:**
  ```bash
  kubectl cordon <node-name>
  kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data
  ```
  Restart or reimage the node VMSS instance via Azure CLI if auto-repair does not recover it.

## 20. `PodDrainFailure` (PDB Blocking Upgrades)
* **Symptom:** Node upgrades or drains hang waiting to evict pods.
* **Diagnose:**
  ```bash
  kubectl get pdb -A
  ```
* **Fix:** Temporarily increase deployment replicas or relax the PDB (`maxUnavailable: 1`) so draining can complete safely.