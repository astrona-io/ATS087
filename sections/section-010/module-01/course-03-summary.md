---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Summary

Prometheus collects metrics by pulling them. It sends an HTTP request to each target at every scrape interval, stores the answer as time series and records the `up` metric for each scrape. A counter only grows, a gauge goes up and down, and a histogram counts observations in buckets.

## What you learned

Two exporters give network data. node-exporter runs on every node and publishes the counters of each interface of the node, such as received and transmitted bytes, packets, errors and drops. cAdvisor is built into the kubelet and publishes the counters of each pod network namespace, labelled with the namespace, the pod and the interface. The first answers questions about a node link, and the second answers questions about a workload.

A counter only helps when you compute its rate. The function `rate()` returns the average increase per second over a range and handles counter resets. An aggregation such as `sum by (pod)` joins series, and `topk(1, ...)` keeps the highest one. Errors and drops are counters too: a rate above zero that lasts shows a fault on the link or an overloaded queue, and the share of lost packets in all packets shows how serious it is.

- A scrape is one pull from one target, and `up` is 1 when it works.
- Counter names end in `_total`, and the rate of a counter is its health signal.
- `container_network_receive_bytes_total` has the labels `namespace`, `pod` and `interface`.
- `node_network_receive_drop_total` counts dropped received packets for each `device`.
- A range for `rate()` needs at least two samples, and four scrape intervals is a good minimum.

<!-- astrona:playground:destroy -->
