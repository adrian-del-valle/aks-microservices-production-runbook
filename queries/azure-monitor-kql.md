# Azure Monitor (Container Insights) KQL Queries

```kusto
// 1. Warning & Error Kubernetes Events (last 1 hour)
KubeEvents
| where TimeGenerated > ago(1h)
| where KubeEventType == "Warning"
| project TimeGenerated, Namespace, Name, Reason, Message, Count
| order by TimeGenerated desc

// 2. Pods with High Restarts or Unhealthy Status
KubePodInventory
| where TimeGenerated > ago(1h)
| where ContainerRestartCount > 2 or PodStatus in ("CrashLoopBackOff", "Failed", "Pending")
| project TimeGenerated, Namespace, Name, PodStatus, ContainerRestartCount, Computer
| order by ContainerRestartCount desc

// 3. Container Error Logs (stderr)
ContainerLogV2
| where TimeGenerated > ago(30m)
| where LogSource == "stderr" or LogMessage has_any ("Exception", "Error", "Timeout", "502", "503")
| project TimeGenerated, PodNamespace, PodName, LogMessage
| order by TimeGenerated desc
```