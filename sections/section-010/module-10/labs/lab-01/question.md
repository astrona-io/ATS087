---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Find The Busiest Pod From Network Metrics

Solve this question on: `terminal`

Prometheus runs in the `monitoring` namespace and scrapes the node metrics and the container metrics of the cluster. In `starfleet`, the pod `fetcher` downloads a file from the Service `files` every few seconds. The platform team asks which pod receives the most data, so they can size the link for it. Read the answer from the metrics. Do not guess it.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-01-01)"
```

Prometheus answers HTTP queries at `http://prometheus.monitoring.svc.cluster.local:9090`. The pod `shuttle` in `starfleet` has `curl`, so you can send queries from it.

Create the ConfigMap `network-report` in the namespace `starfleet` with these three keys:

1. `busiest-receiver-pod`: the name of the pod in the namespace `starfleet` that has the highest receive rate in bytes per second, averaged over the last 2 minutes.
2. `receive-drop-metric`: the name of the node-exporter metric that counts packets dropped on receive, per network device.
3. `pod-receive-query`: a PromQL query that returns the receive rate in bytes per second for each pod in the namespace `starfleet`. The grader runs this query against Prometheus and expects at least one series.

Wait about two minutes after the cluster starts so that Prometheus holds enough samples. Do not change any workload or the Prometheus configuration.
