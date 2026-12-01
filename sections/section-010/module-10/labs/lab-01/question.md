# Find The Busiest Pod From Network Metrics

Prometheus in `monitoring-087-010-01-01` scrapes the node and container metrics of the cluster. The platform team wants to know which pod in `starfleet-087-010-01-01` receives the most data, read from the metrics.

Create the ConfigMap `network-report` in `starfleet-087-010-01-01` with these keys:

1. `busiest-receiver-pod`: the name of the pod in `starfleet-087-010-01-01` with the highest receive rate in bytes per second over the last 2 minutes;
2. `receive-drop-metric`: the name of the node-exporter metric that counts packets dropped on receive, per network device;
3. `pod-receive-query`: a PromQL query that returns the receive rate in bytes per second of each pod in `starfleet-087-010-01-01`.

Do not change any workload or the Prometheus configuration.
