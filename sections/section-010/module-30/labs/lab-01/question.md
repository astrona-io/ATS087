# Record The Saturation Signals Of A Node

Prometheus in `monitoring-087-010-03-01` scrapes node-exporter. The platform team wants the saturation signals of the node as metric names and queries they can reuse.

Create the ConfigMap `saturation-report` in `starfleet-087-010-03-01` with these keys:

1. `conntrack-limit-metric`: the name of the node-exporter metric that holds the size of the conntrack table;
2. `retransmission-query`: a PromQL query that returns the ratio of retransmitted TCP segments to sent TCP segments over 5 minutes;
3. `targets-up`: the number of Prometheus targets that are up now, as a plain number.

Do not change any workload or the Prometheus configuration.
