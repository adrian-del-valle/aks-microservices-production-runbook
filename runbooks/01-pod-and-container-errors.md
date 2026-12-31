# Runbook 01: Pod & Container Errors (Errors 1–6)

## 1. `CrashLoopBackOff`
* **Symptom:** Container starts, crashes, and restarts with exponential backoff.
* **Diagnose:**
  ```bash
  kubectl logs <pod> -n <ns> --previous
  kubectl describe pod <pod> -n <ns>
  ```
* **Fix:** Verify environment variables, missing DB connection strings, or startup exceptions. Roll back with Helm if caused by a recent release.

## 2. `OOMKilled` (Exit Code 137)
* **Symptom:** Container terminated abruptly due to exceeding its memory limit.
* **Diagnose:**
  ```bash
  kubectl top pod <pod> -n <ns>
  kubectl get pod <pod> -n <ns> -o jsonpath='{.status.containerStatuses[*].lastState.terminated}'
  ```
* **Fix:** Increase `resources.limits.memory` in Helm `values.yaml` (keep `requests` close to `limits` for JVM/.NET tax calculation engines) and investigate memory leaks in AppInsights.

## 3. `ImagePullBackOff` / `ErrImagePull`
* **Symptom:** Pod cannot pull container image from Azure Container Registry (ACR).
* **Diagnose:**
  ```bash
  kubectl describe pod <pod> -n <ns> | grep -A 5 Events
  az acr repository show-tags --name <acr> --repository <repo>
  az aks check-acr --resource-group <rg> --name <cluster> --acr <acr>.azurecr.io
  ```
* **Fix:** Correct the image tag in Helm values or re-attach ACR to AKS (`az aks update -n <cluster> -g <rg> --attach-acr <acr>`).

## 4. `CreateContainerConfigError`
* **Symptom:** Missing ConfigMap or Secret referenced by the Deployment.
* **Diagnose:**
  ```bash
  kubectl describe pod <pod> -n <ns>
  kubectl get configmap,secret -n <ns>
  ```
* **Fix:** Create the missing Secret/ConfigMap in the target namespace or fix the key name in the Helm template.

## 5. Liveness / Readiness Probe Failures
* **Symptom:** App takes too long to start or health endpoint returns non-2xx; Kubernetes restarts the pod or removes it from Service endpoints.
* **Diagnose:**
  ```bash
  kubectl get events -n <ns> --field-selector reason=Unhealthy
  ```
* **Fix:** Add a `startupProbe` for slow-booting microservices and tune `initialDelaySeconds` and `failureThreshold`.

## 6. Init Container Stuck (`Init:0/1`)
* **Symptom:** Pre-flight check (e.g., DB migration, Vault secret fetch) is failing or hanging.
* **Diagnose:**
  ```bash
  kubectl logs <pod> -c <init-container-name> -n <ns>
  ```
* **Fix:** Resolve database connectivity, schema lock, or RBAC permissions for the init container.