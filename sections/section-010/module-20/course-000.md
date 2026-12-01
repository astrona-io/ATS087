# DNS Metrics And Alert Rules

Almost every connection in a cluster starts with a DNS query. DNS, the Domain Name System, turns a name such as `files` into an IP address. In Kubernetes, the cluster DNS server is CoreDNS. When CoreDNS answers slowly or with errors, every application that depends on it slows down or fails, even though the pod network itself is healthy.

CoreDNS publishes metrics about every query it handles, so DNS health can be measured like any other part of the network. A measurement alone still needs someone to look at it. A Prometheus rule does the looking for you: it compares a rate or a percentile with a threshold, again and again, and marks an alert when the threshold is crossed.

In this module, you read the CoreDNS metrics, use a histogram to get a latency percentile, and write rules that Prometheus loads and evaluates.

## What you will learn

After this module, you can:

- name the CoreDNS metrics for request counts, response codes and request duration;
- explain what the response codes NOERROR, NXDOMAIN and SERVFAIL mean, and why NXDOMAIN is common in Kubernetes;
- read a histogram and compute a latency percentile with `histogram_quantile()`;
- write a recording rule and an alerting rule in a Prometheus rule file;
- reload the rules of a running Prometheus server and check their state through the HTTP API.

## How the module is laid out

You start with **CoreDNS Metrics And Histograms**, which follows a DNS query from a pod to CoreDNS and explains the metrics it leaves behind. **Recording And Alerting Rules** then puts a query into a rule file, loads it into Prometheus and follows the alert from `pending` to `firing`.

Two labs follow the second part, so you can write and load an alerting rule and a recording rule right away.

## Before you start

You should know how to turn a counter into a rate with `rate()` and how to group the result with `sum by`. You should also know that a ConfigMap is a Kubernetes object that stores configuration files for pods.

## Your playground

Your playground is a `kind` cluster that runs Kubernetes v1.37 on a single node. Prometheus scrapes the CoreDNS pods in `kube-system` on port 9153. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The cluster DNS server, with metrics on port 9153 |
| `monitoring` | Deployment `prometheus` | Prometheus with the lifecycle API turned on |
| `monitoring` | ConfigMap `prometheus-rules` | The rule file that Prometheus loads |
| `starfleet` | Deployment `fetcher` | A client that looks up the missing name `nosuch` in a loop |
| `starfleet` | Pod `shuttle` | A client pod with `curl`, used to send queries to Prometheus |

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
