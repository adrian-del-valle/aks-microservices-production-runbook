# Runbook 02: Networking & Ingress Errors (Errors 7–11)

## 7. `502 Bad Gateway` / `503 Service Unavailable`
* **Symptom:** Ingress cannot reach healthy backend pods.
* **Diagnose:**
  ```bash
  kubectl get endpoints <svc-name> -n <ns>
  kubectl logs -n ingress-nginx -l app.kubernetes.io/name=ingress-nginx --tail=100
  ```
* **Fix:** Align `Service.spec.selector` with `Deployment.spec.template.metadata.labels`, and verify container port matches `targetPort`.

## 8. CoreDNS Failures
* **Symptom:** Pods log `Temporary failure in name resolution`.
* **Diagnose:**
  ```bash
  kubectl get pods -n kube-system -l k8s-app=kube-dns
  kubectl run dns-test --image=busybox:1.36 --rm -it -- nslookup kubernetes.default
  ```
* **Fix:** Restart CoreDNS (`kubectl rollout restart deployment/coredns -n kube-system`) and check NSGs/Azure Firewall for UDP/TCP port 53 blocks.

## 9. Ingress TLS / Certificate Expired
* **Symptom:** HTTPS handshake failures for end users or API clients.
* **Diagnose:**
  ```bash
  kubectl get certificate -A
  kubectl describe certificate <cert-name> -n <ns>
  kubectl logs -n cert-manager -l app=cert-manager --tail=50
  ```
* **Fix:** Trigger cert-manager renewal or update the Key Vault certificate synced to the TLS secret.

## 10. NetworkPolicy / NSG Blocking Traffic
* **Symptom:** Microservice A times out connecting to Microservice B or Azure SQL.
* **Diagnose:**
  ```bash
  kubectl get networkpolicy -n <ns>
  kubectl exec -it <pod> -n <ns> -- nc -zv <target-host> <port>
  ```
* **Fix:** Add explicit ingress/egress rules in `NetworkPolicy` or update the subnet NSG via Terraform.

## 11. SNAT Port Exhaustion / Outbound Timeouts
* **Symptom:** Intermittent outbound timeouts under high concurrency.
* **Diagnose:** Check Azure Monitor metrics on the AKS Standard Load Balancer for **SNAT Connection Count** and **Failed SNAT Connections**.
* **Fix:** Scale out Managed Outbound IPs via Terraform (`managed_outbound_ip_count` or `outbound_ip_prefix_ids`).