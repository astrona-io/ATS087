---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Add A Severity Label And A Duration To A Latency Alert

Solve this question on: `terminal`

Prometheus in `monitoring` reads its rules from the ConfigMap `prometheus-rules`. The platform team wants an alert for slow DNS answers. The alert must wait two minutes before it fires and must carry the label that routes it to the on-call team.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-04-01)"
```

Change the ConfigMap `prometheus-rules` in the namespace `monitoring`. Keep the group `starfleet-baseline` that is already there. Add a rule group named `dns-latency` with one alerting rule:

1. The alert is named `DnsSlowAnswers`.
2. The expression compares the 95th percentile of `coredns_dns_request_duration_seconds_bucket` over 5 minutes with 0.5 seconds, using `histogram_quantile`.
3. The alert waits 2 minutes (`for: 2m`) and has the label `severity: page`.

Reload Prometheus so that it loads the rule. Do not change any workload.
