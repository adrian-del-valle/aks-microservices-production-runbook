# Visual Triage Guide: Lens & Azure Portal

## Using Lens During an Outage
1. **Cluster Overview:** Check live CPU/Memory utilization across all node pools.
2. **Events View:** Filter by `Warning` and sort by `Last Seen` to immediately identify failing components.
3. **Workloads $\rightarrow$ Pods:** Filter by namespace and sort by `Restarts` or `Status` (`CrashLoopBackOff`, `Pending`, `OOMKilled`).
4. **Pod Logs & Shell:** Click any pod $\rightarrow$ **Logs** (enable *Previous* toggle for crashed containers) or **Shell** for quick network checks.
5. **Helm $\rightarrow$ Releases:** Visually inspect release statuses (`deployed`, `failed`, `pending-upgrade`) and trigger rollbacks.

## Using Azure Portal Diagnostics
1. Navigate to your **AKS Cluster** $\rightarrow$ **Diagnose and solve problems**.
2. Use the built-in checks for:
   * *Cluster Insights* (Node health, API server availability)
   * *Connectivity Issues* (SNAT exhaustion, DNS, NSG blocks)
   * *CRUD / Scaling Issues* (Cluster Autoscaler, quota limits)