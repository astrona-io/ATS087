# Overview: Network Metrics From Nodes And Pods (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.35.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-010-01)"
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

- Open the Prometheus API from `shuttle` with `kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/targets` and count the active targets per job.
- Query `rate(node_network_receive_bytes_total[2m])` and find the device that carries the pod traffic.
- Query `sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m]))` and compare the `fetcher` pod with the `files` pod.
- Compare `container_network_transmit_bytes_total` with the receive metric for both pods.
