# Add A Severity Label And A Duration To A Latency Alert

Prometheus in `monitoring-087-010-04-01` reads its rules from the ConfigMap `prometheus-rules`. The platform team wants an alert for slow DNS answers that waits before it fires and routes to the on-call team.

Change that ConfigMap and reload Prometheus so that:

1. a rule group `dns-latency` holds an alerting rule `DnsSlowAnswers`, and the group `starfleet-baseline` stays;
2. the expression compares the 95th percentile of `coredns_dns_request_duration_seconds_bucket` over 5 minutes, computed with `histogram_quantile`, with 0.5 seconds;
3. the alert waits 2 minutes and has the label `severity: page`.

Do not change any workload or the Prometheus Deployment.
