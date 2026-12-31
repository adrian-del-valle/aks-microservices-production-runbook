# Production Incident Response Process (Sev-1 / Sev-2)

## Severity Definitions
* **Sev-1 (Critical):** Total outage of tax filing/calculation microservices, data corruption risk, or >25% error rate on API Gateway. **SLA: 15 min response.**
* **Sev-2 (High):** Degraded performance, single regional node pool down, or non-critical microservice unavailable. **SLA: 30 min response.**

## War Room Roles
* **Incident Commander (IC):** Coordinates response, tracks timeline, manages escalations. Does *not* type commands.
* **Tech Lead (TL):** Drives `kubectl`, Lens, Helm, and Azure diagnostics.
* **Comms Lead:** Posts updates every 15 minutes using `templates/war-room-comms-template.md`.

## Standard Troubleshooting Workflow
1. **Determine Scope:** Single pod, deployment, namespace, node pool, or entire cluster?
2. **Check Recent Changes:** Review recent GitHub/Azure DevOps releases, Helm upgrades, and Terraform applies.
3. **Inspect State & Events:** Check Kubernetes events, pod status, and node health via `kubectl` and Lens.
4. **Inspect Logs & Traces:** Correlate container logs in Azure Monitor with failed HTTP requests in AppInsights.
5. **Mitigate First, Root Cause Later:** Roll back faulty Helm releases, scale up replicas, or cordon failing nodes.
6. **Verify Recovery:** Confirm 200 OK health checks and normal latency in AppInsights.
7. **Postmortem:** Complete `templates/postmortem-template.md` within 48 hours.