# Postmortem: [INC-XXXX] <Title>

* **Date:** YYYY-MM-DD
* **Severity:** Sev-1 / Sev-2
* **Duration:** Xh Ym
* **Impacted Services:** <Microservices>

## Executive Summary
Brief summary of user impact and resolution.

## Timeline (UTC)
* **HH:MM** – Azure Monitor alert fired.
* **HH:MM** – War room opened; IC assigned.
* **HH:MM** – Root cause identified via `<kubectl / AppInsights / Lens>`.
* **HH:MM** – Mitigation applied; service restored.

## Root Cause
Technical explanation of what failed and why.

## Action Items
| Action Item | Type (Prevent/Detect/Mitigate) | Owner | Due Date |
|---|---|---|---|
| Add `startupProbe` to deployment | Prevent | @eng | YYYY-MM-DD |
| Tune KQL alert threshold | Detect | @sre | YYYY-MM-DD |