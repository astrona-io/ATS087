# Golden Signals, SLO Alerts And Alertmanager

Metrics help only when someone reads them at the right time. Alerts do that job, but a bad alert wakes people for nothing, and a missing alert lets an outage pass unseen. A good alert says that users are affected, and it carries the labels that decide who is told.

This module shows how to get there. You pick a short list of signals to watch for a service, write alerts with durations and labels, and replace guessed thresholds with a service level objective. Last, you follow a firing alert into Alertmanager, the server that decides who receives it.

The cluster DNS server, CoreDNS, is the example service on every page, because every pod in the cluster depends on it.

## What you will learn

After this module, you can:

- name the four golden signals and the CoreDNS metric for each;
- write an alert rule with a `for` duration, labels and annotations;
- explain a service level objective, an error budget and a burn rate;
- describe how Alertmanager groups, routes, silences and inhibits alerts;
- read the state of an alert from the Prometheus API.

## How the module is laid out

You start with **The Four Golden Signals**, which maps latency, traffic, errors and saturation to CoreDNS metrics. **Alert Rules With Labels And Durations** turns one signal into an alert with a `for` duration and a severity label. **Service Level Objectives And Burn Rates** explains how to choose a threshold from a target. **Routing Alerts With Alertmanager** follows the alert after Prometheus marks it as firing.

A lab in this module asks you to add a severity label and a duration to a DNS latency alert yourself.

## Before you start

You should be able to write PromQL queries with `rate()`, `sum by` and `histogram_quantile()`, and you should know the format of a Prometheus rule file.

## Your playground

Your playground is a `kind` cluster that runs Kubernetes v1.35 on a single node. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `prometheus` and Service `prometheus` | The Prometheus server on port 9090 |
| `monitoring` | DaemonSet `node-exporter` | Publishes the network counters of each node |
| `starfleet` | Deployment `files`, Deployment `fetcher`, Pod `shuttle` | A web server, a client that downloads from it, and a pod with `curl` for sending queries |
| `kube-system` | Deployment `coredns` | The cluster DNS server, with metrics on port 9153 |

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
