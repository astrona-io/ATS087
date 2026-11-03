---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Network Metrics From Nodes And Pods

A cluster network fails slowly more often than it fails completely. A node interface starts to drop packets, one pod pulls most of the bandwidth, or a counter of errors grows by a few every minute. Metrics are numbers that a monitoring system collects at fixed intervals, and they are the first place to see these changes. This module explains which network metrics a Kubernetes cluster exposes, who produces them, and how to turn raw counters into rates that show the health of the network.

Keep one sentence in mind: **a network counter only grows, so a rate over a time window is what shows the health of the network.** You will read the metrics of a node and the metrics of a pod from the same Prometheus server and compare them.

The module has two parts. The first part explains how Prometheus collects metrics and which exporters give network data for nodes and for pods. The second part explains how to query counters, how to read errors and drops, and how to find the pod that uses the most bandwidth.

## Learning objectives

After this module you can:

- Explain how Prometheus pulls metrics from targets and what a scrape, a target and the `up` metric are.
- Tell a counter, a gauge and a histogram apart and name the network metrics of each type.
- Name the exporter that provides node network metrics and the one that provides pod network metrics.
- Write a PromQL query that turns a counter into a rate and groups it by pod.
- Read the receive and transmit errors and drops of an interface and say what each one means.
- Find the pod with the highest network receive rate in a namespace.

## Before you start

You need Kubernetes basics: pods, Deployments, Services, namespaces and `kubectl exec`. You do not need to know PromQL. The module introduces it step by step.

Your playground is a single-node kind cluster running Kubernetes 1.35. A Service is a stable virtual address that forwards to a set of pods. Prometheus runs in the `monitoring` namespace and node-exporter runs next to it.

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Exports the network counters of each node |
| `starfleet` | Deployment `files` and Service `files` | An nginx web server that serves a 2 MiB file |
| `starfleet` | Deployment `fetcher` | A client that downloads the file every few seconds |
| `starfleet` | Pod `shuttle` | A client pod with `curl`, used to send queries to Prometheus |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
