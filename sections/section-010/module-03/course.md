---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Proxy, Conntrack And Saturation Metrics

A network can be healthy on every error counter and still be slow, because a link, a queue or a table is full. Saturation metrics show how close a resource is to its limit. This module explains how to judge a node network with the USE method, how to read TCP retransmissions, how to watch the connection tracking table, and which metrics kube-proxy publishes.

Keep one sentence in mind: **utilization says how busy a resource is, saturation says that work is waiting, and errors say that work failed.**

The module has four parts: the USE method for a node interface, retransmissions and the TCP counters, the conntrack table, and the metrics of kube-proxy.

## Learning objectives

After this module you can:

- Apply the USE method (utilization, saturation, errors) to a network interface.
- Compute link utilization from a byte rate and the link speed.
- Explain what a TCP retransmission is and compute the retransmission ratio.
- Read the usage of the conntrack table and say what happens when it is full.
- Name the metrics that kube-proxy publishes and how to reach its metrics endpoint.

## Before you start

You need the basics of Prometheus queries: `rate()` and `sum by`. Each part explains the new metrics before it uses them.

Your playground is a single-node kind cluster running Kubernetes 1.35.

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Exports the network counters of each node |
| `starfleet` | Deployment `files`, Deployment `fetcher`, Pod `shuttle` | A web server, a client that downloads from it, and a pod with `curl` for sending queries |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
