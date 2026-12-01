# Overview: Proxy, Conntrack And Saturation Metrics (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.37.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-010-03)"
```

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Exports the network counters of each node |
| `starfleet` | Deployment `files`, Deployment `fetcher`, Pod `shuttle` | A web server, a client that downloads from it, and a pod with `curl` for sending queries |

The **Prometheus** browser tab opens the web interface of the Prometheus server, forwarded from the Service `prometheus` in `monitoring`. Use its query page to run PromQL and see the result as a table or a graph, and its **Status** pages to see the targets, rules and alerts. The same queries also work from `shuttle` with `curl`, which shows the raw JSON answer of the HTTP API.

## Practice tasks

- Query `node_network_speed_bytes` and compare the link speed with the busiest rate from `node_network_receive_bytes_total`.
- Query `node_nf_conntrack_entries` and `node_nf_conntrack_entries_limit` and divide the first by the second.
- Query `rate(node_netstat_Tcp_RetransSegs[2m])` and divide it by `rate(node_netstat_Tcp_OutSegs[2m])`.
- Run `kubectl -n kube-system get configmap kube-proxy -o jsonpath='{.data.config\.conf}'` and find the field `metricsBindAddress`.
