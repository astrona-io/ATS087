---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Summary

CoreDNS answers every DNS query of the cluster and publishes metrics about them on port 9153. DNS health is a part of network health, because a slow or failing DNS server breaks applications even when the pod network works.

## What you learned

CoreDNS counts requests in `coredns_dns_requests_total` and answers in `coredns_dns_responses_total`, which carries the label `rcode`. NOERROR means a successful answer, NXDOMAIN means the name does not exist and SERVFAIL means the server failed. NXDOMAIN is common in Kubernetes because of search domains, so only a change in its rate matters.

A histogram stores cumulative bucket counters with the label `le`, plus a sum and a count. The function `histogram_quantile()` estimates a percentile from the rate of the buckets, summed by `le`, and the estimate is only as exact as the bucket bounds.

Prometheus evaluates rule groups from files. A recording rule stores the result of an expression as a new series. An alerting rule creates alerts from an expression, keeps them pending until the `for` duration has passed and then marks them firing. Prometheus loads a changed file when it receives a POST to `/-/reload`, which needs the lifecycle flag, and the rules are visible at `/api/v1/rules`.

- Sum bucket rates by `le` before you call `histogram_quantile()`.
- The `for` field keeps a short spike from firing an alert.
- A mounted ConfigMap changes with a delay, so wait before the reload.
- Check `health` and `state` in the rules API after every reload.

<!-- astrona:playground:destroy -->
