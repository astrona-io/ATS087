---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# DNS Metrics And Alert Rules

Almost every connection in a cluster starts with a DNS query. DNS, the Domain Name System, translates a service name into an IP address, and in Kubernetes the cluster DNS server is CoreDNS. When DNS answers slowly or answers with errors, every application that depends on it slows down or fails, even though the pod network itself is healthy. CoreDNS publishes metrics about every query it handles, so DNS health can be measured, and a rule can watch the measurement for you.

Keep one sentence in mind: **a metric becomes an alert when a rule compares its rate or quantile with a threshold and Prometheus reloads that rule.** In this module you read the CoreDNS metrics, learn how histograms give latency percentiles, and write an alerting rule.

The module has two parts. The first part explains the CoreDNS metrics and how a histogram works. The second part explains recording rules, alerting rules and how Prometheus loads them.

## Learning objectives

After this module you can:

- Name the CoreDNS metrics for request counts, response codes and request duration.
- Explain what a response code such as NOERROR or NXDOMAIN means and why NXDOMAIN is common in Kubernetes.
- Read a histogram and compute a latency quantile with `histogram_quantile()`.
- Write a recording rule and an alerting rule in a Prometheus rule file.
- Reload the rules of a running Prometheus server and check their state through the HTTP API.

## Before you start

You need the PromQL basics of rate and aggregation. A Service is a stable virtual address that forwards to a set of pods, and a ConfigMap is an object that stores configuration files for pods.

Your playground is a single-node kind cluster running Kubernetes 1.35. Prometheus scrapes the CoreDNS pods in `kube-system` on port 9153.

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The cluster DNS server, exposing metrics on port 9153 |
| `monitoring` | Deployment `prometheus` | Prometheus with the lifecycle API enabled |
| `monitoring` | ConfigMap `prometheus-rules` | The rule file that Prometheus loads |
| `starfleet` | Deployment `fetcher` | A client that looks up the missing name `nosuch` in a loop |
| `starfleet` | Pod `shuttle` | A client pod with `curl`, used to query Prometheus |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
