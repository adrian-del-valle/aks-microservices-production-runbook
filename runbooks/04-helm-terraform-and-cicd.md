# Runbook 04: Helm, Terraform & CI/CD Errors (Errors 16–18)

## 16. Helm Release Stuck in `pending-upgrade`
* **Symptom:** Aborted CI/CD pipeline leaves a locked Helm release blocking new deployments.
* **Diagnose:**
  ```bash
  helm list -n <ns> --pending
  helm history <release> -n <ns>
  ```
* **Fix:** Roll back to the last deployed revision:
  ```bash
  helm rollback <release> <last-good-rev> -n <ns>
  ```

## 17. Terraform State Lock / Drift on AKS
* **Symptom:** Pipeline fails with `Error acquiring the state lock` or `terraform plan` proposes recreating a node pool.
* **Diagnose:**
  ```bash
  terraform plan
  ```
* **Fix:** Verify no active pipeline is running, then unlock (`terraform force-unlock <LOCK_ID>`). Reconcile manual portal edits using `terraform import`.

## 18. Key Vault CSI Driver Secret Sync Failure
* **Symptom:** Pods fail to start with volume mount errors from `secrets-store.csi.k8s.io`.
* **Diagnose:**
  ```bash
  kubectl logs -n kube-system -l app=csi-secrets-store-provider-azure --tail=100
  ```
* **Fix:** Verify the Managed Identity / Workload Identity has `Key Vault Secrets User` RBAC permissions on the Key Vault.