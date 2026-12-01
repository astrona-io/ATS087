# Network Metrics From Nodes And Pods

A cluster network fails slowly more often than it fails completely. A node interface starts to drop packets, one pod pulls most of the bandwidth, or an error counter grows by a few every minute. None of this shows in `kubectl get pods`.

Metrics show it. A metric is a number that a program publishes and a monitoring server collects at fixed intervals. Kubernetes nodes and pods publish network counters, and Prometheus, the monitoring server in this module, collects them.

A network counter only grows, so its raw value says little about the network now. The health of the network shows in the rate of a counter over a time window. In this module, you read the counters of a node and of its pods from the same Prometheus server and turn them into rates.

## What you will learn

After this module, you can:

- explain how Prometheus pulls metrics from targets, and what a scrape, a target and the `up` metric are;
- tell a counter, a gauge and a histogram apart, and name a network metric of each type;
- name the exporter that publishes node network metrics and the one that publishes pod network metrics;
- write a PromQL query that turns a counter into a rate and groups it by pod;
- read the receive and transmit errors and drops of an interface, and say what each one means;
- find the pod with the highest network receive rate in a namespace.

## How the module is laid out

You start with **How Network Metrics Are Collected**, which explains how Prometheus pulls data and which programs publish the network counters of nodes and pods. **Reading Rates, Errors And Drops** then turns those counters into rates, ranks pods by traffic and compares lost packets with all packets.

A lab follows the second part, so you can practise the queries right away.

## Before you start

You should know the Kubernetes basics: pods, Deployments, Services, namespaces and `kubectl exec`. You do not need to know PromQL, the query language of Prometheus. The module introduces it step by step.

## Your playground

Your playground is a `kind` cluster that runs Kubernetes v1.35 on a single node. Prometheus runs in the `monitoring` namespace, and node-exporter runs next to it. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Publishes the network counters of each node |
| `starfleet` | Deployment `files` and Service `files` | An nginx web server that serves a 2 MiB file |
| `starfleet` | Deployment `fetcher` | A client that downloads the file every few seconds |
| `starfleet` | Pod `shuttle` | A client pod with `curl`, used to send queries to Prometheus |

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
