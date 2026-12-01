# Service Level Objectives And Burn Rates

A threshold such as "alert above 0.5 seconds" is a guess. A service level objective (SLO) replaces the guess with a promise: a target for a measurement over a period, for example 99.9 percent of DNS queries answered without a server error over 30 days. Two numbers make that promise measurable: the error budget and the burn rate.

## SLI, SLO and error budget

A service level indicator (SLI) is the measurement itself, written as a ratio of good events to all events. The SLO is the target for the SLI. The error budget is the part that the target allows to fail. For 99.9 percent over 30 days, the budget is 0.1 percent of the requests. Knowing the size of the budget is not enough for an alert; what matters is how fast it goes.

## Burn rate

The burn rate says how fast the budget is used. A burn rate of 1 uses the whole budget exactly at the end of the period. A burn rate of 14.4 uses 2 percent of a 30-day budget in one hour. Alerts on burn rate fire when the budget goes fast, and they stay quiet for small, slow losses.

For the DNS example, the error ratio over one hour is `sum(rate(coredns_dns_responses_total{rcode="SERVFAIL"}[1h])) / sum(rate(coredns_dns_responses_total[1h]))`. For a 99.9 percent SLO, an alert fires when this ratio is above 14.4 times 0.001, which is 0.0144.

## Two windows

A common design uses a long window and a short window together. The long window, such as one hour, shows that the loss is real. The short window, such as five minutes, shows that it is still happening. The alert needs both to be true, so it stops soon after the problem ends.

The error ratio of CoreDNS is the SLI behind such an alert, and you can compute it now.

## Computing the error ratio in the playground

Compute the SERVFAIL ratio over five minutes:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum(rate(coredns_dns_responses_total{rcode="SERVFAIL"}[5m])) / sum(rate(coredns_dns_responses_total[5m]))'
```

If CoreDNS has returned no `SERVFAIL`, the numerator has no series and the result is empty. That is a healthy state for this SLI. Write the same query with `or vector(0)` on the numerator if you want a value of zero:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=(sum(rate(coredns_dns_responses_total{rcode="SERVFAIL"}[5m])) or vector(0)) / sum(rate(coredns_dns_responses_total[5m]))'
```

You can now state how much failure is acceptable and how fast it is being used. What is still open is what happens after Prometheus decides that an alert fires.

## Common pitfalls

> [!WARNING]
> An SLO needs traffic. When the request rate is very low, one failed request is a large ratio, and the alert flaps. Add a minimum traffic condition to the expression, for example `and sum(rate(coredns_dns_requests_total[5m])) > 1`.
