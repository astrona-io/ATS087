# How Network Metrics Are Collected

A network has no screen that shows its health. Every packet that crosses an interface changes a counter in the kernel, and nobody sees the counter unless a program reads it. Before you can judge the health of a cluster network, you need to know which programs read these counters for nodes and for pods, how Prometheus collects what they publish, and what kinds of metric you get back.

## The pull model

Prometheus is a monitoring server that stores metrics as time series. A time series is a list of values for one metric name and one set of labels, each value with a time stamp. Prometheus does not wait for programs to send data. It pulls the data: every few seconds it sends an HTTP GET request to a fixed path of each target and reads the answer. One such request is a scrape, and the time between two scrapes is the scrape interval. A target is an address that Prometheus scrapes, and the program behind it is an exporter.

The answer of a scrape is plain text. Each line holds a metric name, optional labels in braces and a value. A label is a key and value pair that tells apart series with the same name, for example the network device or the pod name. After every scrape, Prometheus adds a synthetic metric named `up` for the target. The value is 1 when the scrape worked and 0 when it failed, so `up` is the first metric to check when data is missing.

![Diagram: Prometheus pulls metrics from node-exporter, from the kubelet cAdvisor endpoint through the API server, and from CoreDNS](images/prometheus-pull.svg)

The drawing shows that Prometheus starts every connection. The exporters only answer, and each scrape also produces one `up` sample for its target.

Prometheus decides what to pull, but each answer comes with a type that decides how you may read it.

## Metric types

Every metric has a type, and the type decides how you query it.

- A counter only grows, and it resets to zero when its program restarts. Bytes received on an interface are a counter. The name of a counter ends in `_total` by convention.
- A gauge goes up and down. The number of connections in the conntrack table, the connection tracking table of the Linux kernel, is a gauge.
- A histogram counts observations in buckets. It is used for durations, for example how long DNS queries take.

A counter alone says little: a value of 48,000,000 bytes could be one busy hour or one year of idle traffic. The useful number is how fast it grows. Network counters come from two programs in a cluster, one for nodes and one for pods.

## Node network metrics

node-exporter is an exporter that reads the counters of the Linux kernel on one node and publishes them. In Kubernetes it runs as a DaemonSet, so every node has one copy. The copy in this playground runs with `hostNetwork: true`, which means it uses the network namespace of the node and sees the real interfaces of the node, not the interface of its own pod.

Its network collector reads `/proc/net/dev` and publishes one series per interface. The label `device` holds the interface name. The main metrics are:

- `node_network_receive_bytes_total` and `node_network_transmit_bytes_total`: bytes received and sent.
- `node_network_receive_packets_total` and `node_network_transmit_packets_total`: packets received and sent.
- `node_network_receive_errs_total` and `node_network_transmit_errs_total`: packets that the interface marked as faulty.
- `node_network_receive_drop_total` and `node_network_transmit_drop_total`: packets that the kernel or the driver dropped.

These counters describe the whole node interface, which raises the question of which pod caused the traffic.

## Pod network metrics

node-exporter shows the total for an interface. It does not say which pod used the traffic. cAdvisor does. cAdvisor is a container metrics collector that is built into the kubelet, the agent that runs on every node. The kubelet publishes the cAdvisor metrics on the path `/metrics/cadvisor` of its secure port. Prometheus reaches that path through the Kubernetes API server in this playground.

For each pod, cAdvisor reads the counters of the pod's network namespace. The metrics carry the labels `namespace`, `pod` and `interface`. The main ones are `container_network_receive_bytes_total`, `container_network_transmit_bytes_total`, `container_network_receive_errors_total` and `container_network_receive_packets_dropped_total`.

## Reading the counters in the playground

Start with the targets. The commands send queries from the `shuttle` pod, which has `curl`, to the Prometheus Service.

Ask Prometheus which targets it scrapes and whether they are up:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=up'
```

Each result has a `job` label, such as `node-exporter` or `cadvisor`, and the value 1 or 0. A job with the value 0 cannot be scraped, and its metrics are missing.

Read the receive counter of the node interfaces:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=node_network_receive_bytes_total'
```

You get one series for each interface of the node. The values are large and keep growing, which is the nature of a counter. Run the same query twice, a minute apart, and compare the numbers.

Then read the pod counter for the `starfleet` namespace:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=container_network_receive_bytes_total{namespace="starfleet"}'
```

The result lists the pods `fetcher`, `files` and `shuttle` with the `interface` label. The same pod can appear with more than one interface, so a per-pod number needs the series added up.

You now know where the numbers come from: the kernel counts, node-exporter and cAdvisor publish, and Prometheus pulls. The open question is how to turn a growing counter into a number that tells you whether the network is healthy.

## Common pitfalls

> [!WARNING]
> A counter that restarts at zero is not a drop in traffic. It means the exporter or the pod restarted. Do not read a raw counter as the current traffic. If a query returns nothing, check `up` first: a failed scrape and a missing metric look the same in a graph.
