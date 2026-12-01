---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Alert On DNS Failures With A Prometheus Rule

Solve this question on: `terminal`

The pod `fetcher` in `starfleet` keeps asking the cluster DNS server for the name `nosuch`, which does not exist. CoreDNS answers each of these queries with the response code NXDOMAIN (name does not exist) and counts it. The platform team wants an alert that notices when the cluster returns NXDOMAIN answers.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-02-01)"
```

Prometheus in the namespace `monitoring` reads its rule files from the ConfigMap `prometheus-rules`. Change that ConfigMap so Prometheus loads a new alerting rule with these properties:

1. The alert name is `DnsNxdomainResponses`, in a rule group named `dns-health`.
2. The expression is true when the per-second rate of `coredns_dns_responses_total` with `rcode="NXDOMAIN"` over 1 minute, summed over all series, is greater than 0.
3. The alert uses `for: 1m`.

Keep the existing group `starfleet-baseline`. Then make Prometheus reload its configuration. Prometheus was started with the lifecycle API enabled, so an HTTP POST to `/-/reload` on port 9090 does it.

Prometheus must report the rule as healthy, and the alert must be pending or firing. Do not change any workload.
