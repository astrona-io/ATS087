# Analyzing Network Health Using Metrics

Picture a cluster where every pod is running and every Service has endpoints, yet users say the application is slow. Nothing is broken in a way that `kubectl get pods` can show. A node interface may drop packets, the connection tracking table may be almost full, or the cluster DNS server may answer more slowly than before.

Metrics show these problems. A metric is a number that a program publishes and a monitoring server collects at fixed intervals. Prometheus is the monitoring server in this course. It collects network counters from the nodes, the pods and CoreDNS, the cluster DNS server, and it can raise an alert when a value goes wrong.

Network counters are easy to misread. A counter only grows, so its raw value says little about the network now. A good health check turns counters into rates, compares losses with traffic, and states in a rule when a value is bad enough to tell a person. In this section, you learn to do that.

## What you will learn

The section moves from one counter to an alert that reaches the right person:

- **Network Metrics From Nodes And Pods.** How Prometheus collects metrics, which exporters publish the network counters of a node and of a pod, and how PromQL turns a counter into a rate, a ranking and a loss ratio.
- **DNS Metrics And Alert Rules.** The metrics that CoreDNS publishes about every query, how a histogram gives a latency percentile, and how recording rules and alerting rules make Prometheus watch a value for you.
- **Proxy, Conntrack And Saturation Metrics.** How to check a node network for utilization, saturation and errors, how to read TCP retransmissions, how to watch the conntrack table, and where the metrics of kube-proxy come from.
- **Golden Signals, SLO Alerts And Alertmanager.** The four signals to watch for any service, how to write an alert from a service level objective, and how Alertmanager groups, routes, silences and inhibits alerts.

## How this section works

Each module has its own playground: a private `kind` cluster that runs Kubernetes v1.37 with Prometheus already installed. Start it from the first page of the module and keep it running while you read, because every page has queries to try.

When a page teaches a skill you can be graded on, a lab comes right after it. A lab gives you a short task in a fresh cluster and checks your result. Each module ends with a summary and a short knowledge check, and the section ends with a capstone lab that combines the skills.

## By the end of this section

You will be able to:

- explain how Prometheus pulls metrics and use the `up` metric to find a failed scrape;
- turn a network counter into a rate with `rate()`, group it with `sum by` and rank it with `topk`;
- read the errors and drops of an interface and compare them with the traffic;
- compute a DNS latency percentile from a CoreDNS histogram;
- write a recording rule and an alerting rule, reload Prometheus and read the alert state;
- judge a node network by utilization, saturation, TCP retransmissions and conntrack usage;
- write an alert from a service level objective and route it with Alertmanager.
