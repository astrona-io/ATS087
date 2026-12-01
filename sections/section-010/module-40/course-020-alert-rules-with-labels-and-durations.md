# Alert Rules With Labels And Durations

An alert rule is an expression plus rules for when it counts. Without those rules, one slow answer sends a message. A few fields of the rule decide how often an alert fires and who receives it, and they matter as much as the expression.

## The fields

An alerting rule in a Prometheus rule file has these fields:

- `alert`: the name of the alert.
- `expr`: a PromQL expression. The alert is active for every series that the expression returns.
- `for`: how long the expression must stay true before the alert changes from `pending` to `firing`. Without `for`, the alert fires at the first evaluation.
- `labels`: extra labels on the alert. The label `severity` is the usual way to decide who receives it.
- `annotations`: text for people, such as `summary` and `description`. Annotations can use templates such as `{{ $value }}`.

The `for` field links the rule to the state of the alert.

## States

An alert is `inactive` when the expression returns nothing. It is `pending` while the expression is true but the `for` time has not passed, and `firing` after that. Prometheus sends only firing alerts to Alertmanager. With the fields and the states in place, a full latency alert takes only a few lines.

## A latency alert

The 95th percentile of the CoreDNS answer time is `histogram_quantile(0.95, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m])))`. An alert on a value above 0.5 seconds for two minutes uses the `for` field to ignore short peaks.

## Checking a latency alert in the playground

Run the expression as a query first, as you would before you save a rule:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=histogram_quantile(0.95, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m])))'
```

Then list the alerts that Prometheus knows now, with their states:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/alerts
```

The answer is a JSON document. Each alert has its labels, its annotations and a `state`. An empty list means that no alert is pending or firing.

You can now describe an alert in full. The open question is how to choose the threshold: how much failure is acceptable.

## Common pitfalls

> [!WARNING]
> A `for` time shorter than the evaluation interval has no effect, and a very long `for` hides a real outage. Also remember that the rule file only takes effect after a Prometheus reload. A rule with an expression error stops the whole reload.
