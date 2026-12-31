# Reference Architecture & Observability Flow

## High-Level Request Flow
```text
Client / Portal
   │
   ▼
Azure Front Door / WAF (TLS Termination, DDoS)
   │
   ▼
AKS Standard Load Balancer (Inbound & Outbound SNAT)
   │
   ▼
Ingress Controller (ingress-nginx / App Gateway Ingress)
   │
   ▼
Kubernetes Service (ClusterIP) ──► CoreDNS (Service Discovery)
   │
   ▼
Microservices Pods (Deployed via Helm, Secrets via Key Vault CSI)
   │
   ├──► Azure SQL / Cosmos DB / Redis / Service Bus
   └──► Telemetry ──► Azure Monitor (Container Insights) + Application Insights
```

## Where to Look First by Symptom
* **HTTP 5xx / High Latency:** Application Insights (`requests` & `dependencies` tables) $\rightarrow$ Ingress logs.
* **Pod Restarts / Scheduling:** `kubectl get events` / Lens Events $\rightarrow$ Azure Monitor (`KubeEvents`, `KubePodInventory`).
* **Node / Network / Quota:** Azure Portal AKS Diagnostics ("Diagnose and solve problems") $\rightarrow$ Load Balancer metrics (SNAT).