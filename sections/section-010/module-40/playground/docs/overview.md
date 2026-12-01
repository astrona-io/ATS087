# Overview: Golden Signals, SLO Alerts And Alertmanager (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.35.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-010-04)"
```

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Exports the network counters of each node |
| `starfleet` | Deployment `files`, Deployment `fetcher`, Pod `shuttle` | A web server, a client that downloads from it, and a pod with `curl` for sending queries |
| `kube-system` | Deployment `coredns` | The cluster DNS server, with metrics on port 9153 |

The **Prometheus** browser tab opens the web interface of the Prometheus server, forwarded from the Service `prometheus` in `monitoring`. Use its query page to run PromQL and see the result as a table or a graph, and its **Status** pages to see the targets, rules and alerts. The same queries also work from `shuttle` with `curl`, which shows the raw JSON answer of the HTTP API.

## Practice tasks

- Query the request rate of CoreDNS with `sum(rate(coredns_dns_requests_total[2m]))`.
- Query the share of NXDOMAIN answers with `sum(rate(coredns_dns_responses_total{rcode="NXDOMAIN"}[2m])) / sum(rate(coredns_dns_responses_total[2m]))`.
- Compute the 95th percentile of `coredns_dns_request_duration_seconds_bucket` over 5 minutes.
- Open `http://prometheus.monitoring.svc.cluster.local:9090/api/v1/alerts` from `shuttle` and read the labels of an active alert.
