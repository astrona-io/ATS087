---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Record The Saturation Signals Of A Node

Solve this question on: `terminal`

Prometheus in `monitoring` scrapes the node metrics. The platform team wants a short report of the saturation signals of the node, written as the metric names and a query that they can reuse in a dashboard.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-03-01)"
```

Create the ConfigMap `saturation-report` in the namespace `starfleet` with these three keys:

1. `conntrack-limit-metric`: the name of the node-exporter metric that holds the size of the conntrack table.
2. `retransmission-query`: a PromQL query that returns the ratio of retransmitted TCP segments to sent TCP segments over 5 minutes. The grader runs the query and expects it to be accepted by Prometheus.
3. `targets-up`: the number of Prometheus targets that are up now, as a plain number.

Do not change any workload or the Prometheus configuration.
