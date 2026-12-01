# Proxy, Conntrack And Saturation Metrics

A network can be clean on every error counter and still be slow. A link can be full, a queue can be long, or a kernel table can be out of space. Saturation metrics show how close a resource is to its limit, and they often explain a slow network when nothing else does.

Three words guide this module. Utilization says how busy a resource is. Saturation says that work is waiting. Errors say that work failed. This checklist is called the USE method, and you apply it to a node network from the interface up to the kernel tables that Kubernetes Services depend on.

In this module, you also read the TCP counters of a node, watch the connection tracking table, and learn which metrics kube-proxy publishes and why Prometheus often cannot reach them.

## What you will learn

After this module, you can:

- apply the USE method (utilization, saturation, errors) to a network interface;
- compute link utilization from a byte rate and the link speed;
- explain what a TCP retransmission is and compute the retransmission ratio;
- read the usage of the conntrack table and say what happens when it is full;
- name the metrics that kube-proxy publishes and say how to reach its metrics endpoint.

## How the module is laid out

You start with **The USE Method For A Network Interface**, which checks one node interface for utilization, saturation and errors. **TCP Retransmissions And Segment Counters** looks one layer higher, at the segments that TCP has to send again. **The Conntrack Table** explains the kernel table that remembers every connection, and what happens when it is full. **Metrics Of kube-proxy** ends the module with the component that programs Service routing on each node.

A lab follows the last part, so you can record the saturation signals of a node yourself.

## Before you start

You should be able to write a PromQL query with `rate()` and `sum by`. Each part explains its new metrics before it uses them.

## Your playground

Your playground is a `kind` cluster that runs Kubernetes v1.35 on a single node. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Publishes the network counters of each node |
| `starfleet` | Deployment `files`, Deployment `fetcher`, Pod `shuttle` | A web server, a client that downloads from it, and a pod with `curl` for sending queries |

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
