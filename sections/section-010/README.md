---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Analyzing Network Health Using Metrics

This section explains how to judge the health of a cluster network from metrics. It covers where network counters come from, how to turn a counter into a rate, how to read errors and drops, how CoreDNS reports DNS health and how a Prometheus rule turns a measurement into an alert.

Each module has a landing page, two reading parts and a summary. The readings use a private playground for hands-on steps. Each module has one graded lab, and the section ends with a capstone lab and a knowledge check.

## Modules

**Network Metrics From Nodes And Pods**

- Explain how Prometheus pulls metrics and what the `up` metric shows.
- Tell a counter, a gauge and a histogram apart.
- Name the exporters for node and pod network metrics.
- Write a PromQL query that turns a counter into a rate and groups it by pod.
- Read errors and drops and find the pod with the highest receive rate.

**DNS Metrics And Alert Rules**

- Name the CoreDNS metrics for requests, response codes and durations.
- Compute a latency quantile from a histogram.
- Write a recording rule and an alerting rule.
- Reload the rules of a running Prometheus server and check their state.

## Labs and quiz

The labs are marked UNTESTED: they passed static checks and have not been run. The capstone lab combines the skills of the section. The quiz has single-choice questions and a pass score of 70 percent.
