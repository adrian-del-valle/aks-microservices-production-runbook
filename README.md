# AKS Microservices Production Outage Runbook (Global Tax Platform Reference)

![Azure](https://img.shields.io/badge/Azure-AKS-0078D4?logo=microsoftazure&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-1.29%2B-326CE5?logo=kubernetes&logoColor=white)
![Helm](https://img.shields.io/badge/Helm-3.x-0F1689?logo=helm&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-1.6%2B-7B42BC?logo=terraform&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg)

An enterprise-grade Site Reliability Engineering (SRE) and Platform Engineering runbook containing step-by-step procedures, CLI commands, KQL observability queries, automation scripts, and incident templates for diagnosing and mitigating the **20 most common production outages** on **Azure Kubernetes Service (AKS)** microservices platforms (modeled after a global financial/tax platform architecture).

---

## Table of Contents

1. [Repository Structure](#repository-structure)
2. [Tech Stack & Prerequisites](#tech-stack--prerequisites)
3. [First 5 Minutes: Sev-1 Triage Checklist](#first-5-minutes-sev-1-triage-checklist)
4. [Complete Index of the 20 AKS Production Errors](#complete-index-of-the-20-aks-production-errors)
5. [Observability & Automation Quick Reference](#observability--automation-quick-reference)
6. [How to Publish & Customize Safely](#how-to-publish--customize-safely)
7. [Contributing](#contributing)
8. [License](#license)

---

## Repository Structure

```text
aks-microservices-production-runbook/
├── README.md                                 # Extended overview & master index
├── docs/
│   ├── 01-incident-response-process.md       # Sev-1/Sev-2 workflow & war room roles
│   ├── 02-architecture-and-observability.md  # AKS reference architecture & telemetry flow
│   └── 03-lens-and-azure-portal-guide.md     # Visual triage guide using Lens & Azure Portal
├── runbooks/
│   ├── 01-pod-and-container-errors.md        # Errors 1–6 (CrashLoop, OOMKilled, Probes, etc.)
│   ├── 02-networking-and-ingress.md          # Errors 7–11 (502/503, CoreDNS, TLS, SNAT)
│   ├── 03-storage-and-scheduling.md          # Errors 12–15 (Pending, PVC, HPA, Autoscaler)
│   ├── 04-helm-terraform-and-cicd.md         # Errors 16–18 (Helm locks, TF drift, Key Vault CSI)
│   └── 05-aks-node-and-control-plane.md      # Errors 19–20 (Node NotReady, PDB Drain failures)
├── queries/
│   ├── azure-monitor-kql.md                  # Container Insights KQL queries
│   └── appinsights-kql.md                    # Application Insights HTTP & dependency KQL
├── scripts/
│   ├── triage-aks-incident.sh                # Automated 60-second cluster triage script
│   └── emergency-helm-rollback.sh            # Safe interactive Helm rollback script
└── templates/
    ├── postmortem-template.md                # Blameless postmortem template
    └── war-room-comms-template.md            # Executive & stakeholder status update template
```

---

## Tech Stack & Prerequisites

Before running any commands in this repository, ensure your workstation or jumpbox has:

* **Azure CLI (`az`)** v2.55+ — authenticated via `az login`
* **Kubernetes CLI (`kubectl`)** — matching your AKS minor version ($\pm 1$)
* **Helm** v3.12+
* **Terraform** v1.6+
* **Lens (OpenLens / Freelens)** — for rapid visual pod, event, and log inspection
* **RBAC Access** — `Azure Kubernetes Service Cluster User Role` (or Admin for emergency drains) and `Log Analytics Reader` for Azure Monitor / AppInsights

---

## First 5 Minutes: Sev-1 Triage Checklist

When an outage alert fires, execute this sequence immediately:

1. **Authenticate to the affected AKS cluster:**
   ```bash
   az aks get-credentials --resource-group rg-gtp-prod --name aks-gtp-prod --overwrite-existing
   kubectl config current-context
   ```
2. **Run the automated triage script:**
   ```bash
   chmod +x scripts/triage-aks-incident.sh
   ./scripts/triage-aks-incident.sh <affected-namespace>
   ```
3. **Visual Inspection in Lens:**
   * Open **Lens** $\rightarrow$ select `aks-gtp-prod`.
   * Go to **Events** and sort by `Last Seen` to spot `Warning` events (`BackOff`, `FailedScheduling`, `Unhealthy`, `FailedMount`).
   * Go to **Workloads $\rightarrow$ Pods** and filter by `Not Running` or high restart counts.
4. **Correlate Logs & Traces:**
   * Run the queries in [`queries/azure-monitor-kql.md`](./queries/azure-monitor-kql.md) for container errors.
   * Run the queries in [`queries/appinsights-kql.md`](./queries/appinsights-kql.md) to isolate failing HTTP routes or slow downstream dependencies (Azure SQL, Service Bus, external APIs).
5. **Mitigate First, Root Cause Later:**
   * If a recent deployment triggered the outage, run `./scripts/emergency-helm-rollback.sh <release> <namespace>`.
   * Post your initial status update using [`templates/war-room-comms-template.md`](./templates/war-room-comms-template.md).

---

## Complete Index of the 20 AKS Production Errors

| # | Error / Scenario | Category | Primary Signal | Runbook |
|---|---|---|---|---|
| 1 | `CrashLoopBackOff` | Pod/Container | Pod repeatedly restarts with backoff | [`01-pod-and-container-errors.md`](./runbooks/01-pod-and-container-errors.md) |
| 2 | `OOMKilled` (Exit Code 137) | Pod/Container | Container killed by kernel OOM killer | [`01-pod-and-container-errors.md`](./runbooks/01-pod-and-container-errors.md) |
| 3 | `ImagePullBackOff` / `ErrImagePull` | Pod/Container | ACR auth failure or missing image tag | [`01-pod-and-container-errors.md`](./runbooks/01-pod-and-container-errors.md) |
| 4 | `CreateContainerConfigError` | Pod/Container | Missing Secret or ConfigMap | [`01-pod-and-container-errors.md`](./runbooks/01-pod-and-container-errors.md) |
| 5 | Liveness / Readiness Probe Failures | Pod/Container | `Unhealthy` events / pod removed from Service | [`01-pod-and-container-errors.md`](./runbooks/01-pod-and-container-errors.md) |
| 6 | Init Container Stuck (`Init:0/1`) | Pod/Container | Pre-flight DB migration or secret fetch stuck | [`01-pod-and-container-errors.md`](./runbooks/01-pod-and-container-errors.md) |
| 7 | `502 Bad Gateway` / `503 Service Unavailable` | Networking | Ingress returning 5xx / empty Service endpoints | [`02-networking-and-ingress.md`](./runbooks/02-networking-and-ingress.md) |
| 8 | CoreDNS Failures | Networking | `Temporary failure in name resolution` | [`02-networking-and-ingress.md`](./runbooks/02-networking-and-ingress.md) |
| 9 | Ingress TLS / Certificate Expired | Networking | Browser/API SSL handshake errors | [`02-networking-and-ingress.md`](./runbooks/02-networking-and-ingress.md) |
| 10 | NetworkPolicy / NSG Blocking Traffic | Networking | Connection timeouts between services/DB | [`02-networking-and-ingress.md`](./runbooks/02-networking-and-ingress.md) |
| 11 | SNAT Port Exhaustion | Networking | Outbound API timeouts under high load | [`02-networking-and-ingress.md`](./runbooks/02-networking-and-ingress.md) |
| 12 | Pods Stuck in `Pending` | Scheduling | `FailedScheduling` (CPU/Mem/Taints) | [`03-storage-and-scheduling.md`](./runbooks/03-storage-and-scheduling.md) |
| 13 | PVC Stuck in `Pending` / `FailedMount` | Storage | Volume attach or AZ mismatch error | [`03-storage-and-scheduling.md`](./runbooks/03-storage-and-scheduling.md) |
| 14 | HPA Not Scaling (`<unknown>/70%`) | Scheduling | Missing resource requests or metrics server down | [`03-storage-and-scheduling.md`](./runbooks/03-storage-and-scheduling.md) |
| 15 | Cluster Autoscaler Failing | Scheduling | `SubnetIsFull` or Azure vCPU quota exceeded | [`03-storage-and-scheduling.md`](./runbooks/03-storage-and-scheduling.md) |
| 16 | Helm Release Stuck (`pending-upgrade`) | Helm/IaC | Locked Helm secret after aborted pipeline | [`04-helm-terraform-and-cicd.md`](./runbooks/04-helm-terraform-and-cicd.md) |
| 17 | Terraform State Lock / Drift | Helm/IaC | Locked state blob or unexpected plan diff | [`04-helm-terraform-and-cicd.md`](./runbooks/04-helm-terraform-and-cicd.md) |
| 18 | Key Vault CSI Driver Sync Failure | Helm/IaC | Secret mount failure / Managed Identity RBAC | [`04-helm-terraform-and-cicd.md`](./runbooks/04-helm-terraform-and-cicd.md) |
| 19 | AKS Node `NotReady` | Node/Control | VM crash, kubelet issue, or disk pressure | [`05-aks-node-and-control-plane.md`](./runbooks/05-aks-node-and-control-plane.md) |
| 20 | `PodDrainFailure` (PDB Blocking) | Node/Control | Pod Disruption Budget blocks node upgrade/drain | [`05-aks-node-and-control-plane.md`](./runbooks/05-aks-node-and-control-plane.md) |

---

## Observability & Automation Quick Reference

* **Azure Monitor (Container Insights):** [`queries/azure-monitor-kql.md`](./queries/azure-monitor-kql.md)
* **Application Insights (APM & Dependencies):** [`queries/appinsights-kql.md`](./queries/appinsights-kql.md)
* **Incident Response Process:** [`docs/01-incident-response-process.md`](./docs/01-incident-response-process.md)
* **Architecture & Telemetry Guide:** [`docs/02-architecture-and-observability.md`](./docs/02-architecture-and-observability.md)
* **Lens & Azure Portal Guide:** [`docs/03-lens-and-azure-portal-guide.md`](./docs/03-lens-and-azure-portal-guide.md)
* **War Room Comms Template:** [`templates/war-room-comms-template.md`](./templates/war-room-comms-template.md)
* **Postmortem Template:** [`templates/postmortem-template.md`](./templates/postmortem-template.md)

---

## How to Publish & Customize Safely

Before pushing this repository to a **public** GitHub account:
1. Replace all placeholder resource names (`rg-gtp-prod`, `aks-gtp-prod`, `<acr>.azurecr.io`) with your sanitized conventions.
2. Never commit `kubeconfig` files, `.env` files, Terraform `.tfstate`, Azure subscription IDs, or client secrets.
3. Run `git status` and review `git diff --cached` before pushing.

---

## Contributing

Contributions are welcome! To add a new AKS failure scenario:
1. Fork this repository and create a feature branch (`git checkout -b docs/add-error-21`).
2. Add the scenario with **Symptom**, **Diagnose**, and **Fix** sections to the appropriate file under `runbooks/`.
3. Update the Master Index table in `README.md`.
4. Submit a Pull Request.

## License

This project is licensed under the MIT License.
