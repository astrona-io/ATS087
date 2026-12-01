# Record The Receive Rate Of Each Pod

Prometheus in `monitoring-087-010-02-02` scrapes node-exporter and the cAdvisor metrics of the kubelet, and reads its rules from the ConfigMap `prometheus-rules`. The platform team wants a network health baseline for `starfleet-087-010-02-02`.

1. Add a rule group `network-baseline` with the recording rule `pod:network_receive_bytes:rate1m`, keep the group `starfleet-baseline`, and reload Prometheus.
2. The rule records the receive rate in bytes per second over 1 minute from `container_network_receive_bytes_total`, summed by `pod`, for the namespace `starfleet-087-010-02-02`.
3. Create the ConfigMap `network-baseline` in `starfleet-087-010-02-02` with the key `busiest-receiver-pod`: the busiest receiver, read from the recorded metric.
4. Add the key `node-drop-query`: a PromQL query that returns the rate of received packets dropped per network device, from node-exporter.

Do not change any workload or the Prometheus Deployment.
