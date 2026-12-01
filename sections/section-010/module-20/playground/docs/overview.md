# Overview: DNS Metrics And Alert Rules (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.37.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-010-02)"
```

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` (port 9090) | The Prometheus server. Its HTTP API accepts queries and rule reloads |
| `monitoring` | DaemonSet `node-exporter` (port 9100) | Exports the network counters of the node |
| `kube-system` | Deployment `coredns` | The cluster DNS server, with metrics on port 9153 |
| `starfleet` | Deployment `files` and Service `files` | An nginx web server that serves a 2 MiB file |
| `starfleet` | Deployment `fetcher` | A client that downloads the file every few seconds and queries a name that does not exist |
| `starfleet` | Pod `shuttle` | A client pod with `curl`, for sending queries to Prometheus |

The **Prometheus** browser tab opens the web interface of the Prometheus server, forwarded from the Service `prometheus` in `monitoring`. Use its query page to run PromQL and see the result as a table or a graph, and its **Status** pages to see the targets, rules and alerts. The same queries also work from `shuttle` with `curl`, which shows the raw JSON answer of the HTTP API.

## Practice tasks

- Query `sum by (rcode) (rate(coredns_dns_responses_total[2m]))` and find the response codes in use.
- Compute the 99th percentile of the DNS request duration with `histogram_quantile(0.99, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[2m])))`.
- Read the loaded rules with `curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/rules` from `shuttle`.
- Add an alerting rule to the ConfigMap `prometheus-rules` and reload Prometheus with a POST to `/-/reload`.
