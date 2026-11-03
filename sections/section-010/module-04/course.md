---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Golden Signals, SLO Alerts And Alertmanager

Metrics are only useful when someone reads them at the right time. Alerts do that, but a bad alert wakes people for nothing and a missing alert misses an outage. This module explains the four golden signals for a network service, how to write an alert that states a service level objective, and how Alertmanager groups, routes, silences and inhibits the alerts that Prometheus sends.

Keep one sentence in mind: **an alert should say that users are affected, and carry the labels that decide who is told.**

The module has four parts: the golden signals, alert rules with labels and durations, error budgets and burn rates, and the routing in Alertmanager.

## Learning objectives

After this module you can:

- Name the four golden signals and the CoreDNS metric for each.
- Write an alert rule with a `for` duration, labels and annotations.
- Explain a service level objective, an error budget and a burn rate.
- Describe how Alertmanager groups, routes, silences and inhibits alerts.
- Read the state of an alert from the Prometheus API.

## Before you start

You need the basics of PromQL and rule files. CoreDNS metrics are the example in every part.

Your playground is a single-node kind cluster running Kubernetes 1.35.

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Exports the network counters of each node |
| `starfleet` | Deployment `files`, Deployment `fetcher`, Pod `shuttle` | A web server, a client that downloads from it, and a pod with `curl` for sending queries |
| `kube-system` | Deployment `coredns` | The cluster DNS server, with metrics on port 9153 |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
