# Application Insights KQL Queries

```kusto
// 1. Failed HTTP Requests by Microservice (last 30 mins)
requests
| where timestamp > ago(30m) and success == false
| summarize FailedCount=count() by cloud_RoleName, resultCode, name
| order by FailedCount desc

// 2. Slow or Failing Downstream Dependencies
dependencies
| where timestamp > ago(30m)
| summarize AvgDurationMs=avg(duration), P95Ms=percentile(duration, 95), FailureRate=round(100.0*countif(success==false)/count(), 2) by cloud_RoleName, target, type
| order by P95Ms desc
```