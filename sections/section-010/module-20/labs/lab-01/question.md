# Alert On DNS Failures With A Prometheus Rule

The pod `fetcher` in `starfleet-087-010-02-01` keeps asking the cluster DNS server for a name that does not exist, and CoreDNS answers with NXDOMAIN. Prometheus in `monitoring-087-010-02-01` reads its rules from the ConfigMap `prometheus-rules`.

Change that ConfigMap and reload Prometheus so that:

1. a rule group `dns-health` holds an alerting rule `DnsNxdomainResponses`, and the group `starfleet-baseline` stays;
2. the expression is true when the per-second rate of `coredns_dns_responses_total` with `rcode="NXDOMAIN"` over 1 minute, summed over all series, is greater than 0;
3. the alert uses `for: 1m` and is pending or firing.

Do not change any workload or the Prometheus Deployment.
