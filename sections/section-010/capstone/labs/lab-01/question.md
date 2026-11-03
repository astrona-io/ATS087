---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Network Health Metrics Capstone

Solve this question on: `terminal`

The platform team wants a network health baseline for the cluster. Prometheus in the namespace `monitoring` already scrapes node-exporter, cAdvisor (the container metrics collector inside the kubelet) and CoreDNS. In `starfleet`, the pod `fetcher` downloads a 2 MiB file from the Service `files` in a loop. Prometheus answers HTTP queries at `http://prometheus.monitoring.svc.cluster.local:9090`, and the pod `shuttle` in `starfleet` has `curl`.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-cap)"
```

Do these three things:

1. Add a recording rule to the ConfigMap `prometheus-rules` in `monitoring`. The rule name is `pod:network_receive_bytes:rate1m`. It records the receive rate in bytes per second over 1 minute from `container_network_receive_bytes_total`, summed by `pod`, for the namespace `starfleet`. Keep the existing group `starfleet-baseline`. Reload Prometheus with an HTTP POST to `/-/reload` on port 9090.
2. Read the busiest pod from the recorded metric, not from the raw counter. Create the ConfigMap `network-baseline` in `starfleet` with the key `busiest-receiver-pod` holding that pod name.
3. Add the key `node-drop-query` to the same ConfigMap. Its value is a PromQL query that returns the rate of received packets dropped per network device from node-exporter. The grader runs the query and expects at least one series.

Do not change any workload.
