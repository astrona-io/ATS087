# Recording And Alerting Rules

A query that you run by hand shows the state at one moment, and only while you look. A rule makes Prometheus run the query again and again and keep the result. Prometheus knows two kinds of rule, and both live in the same kind of file, which Prometheus must load before anything happens.

## Rule groups

Prometheus reads rules from files that the main configuration lists under `rule_files`. A file holds a list of groups. A group has a name, an optional `interval` and a list of rules. Prometheus evaluates the rules of one group one after another at the group interval, which defaults to the global evaluation interval. In this playground the rule file is stored in the ConfigMap `prometheus-rules` and mounted into the Prometheus pod.

A group can hold either kind of rule. The simpler kind only stores a result.

## Recording rules

A recording rule evaluates an expression and stores the result as a new time series with the name you choose. It is useful for an expensive query that many dashboards or alerts use, because the work happens once. By convention the name has the form `level:metric:operations`, for example `pod:network_receive_bytes:rate1m`.

```yaml
groups:
- name: starfleet-network
  rules:
  - record: pod:network_receive_bytes:rate1m
    expr: sum by (pod) (rate(container_network_receive_bytes_total[1m]))
```

A recording rule never tells anyone anything. For that, you need the second kind.

## Alerting rules

An alerting rule evaluates an expression and creates an alert for every series that the expression returns. An expression returns a series only where the condition is true, so a comparison such as `> 0` acts as the condition. An alert has a state:

- inactive: the expression returns nothing.
- pending: the expression returns a series, but the `for` duration has not passed yet.
- firing: the condition has been true for at least the `for` duration.

![Diagram: an alert moves from inactive to pending when the expression returns a series, from pending to firing when the for duration has passed, and back to inactive when the expression returns nothing](images/alert-states.svg)

The drawing shows that a pending alert goes back to inactive, without firing, when the condition stops before the `for` duration ends.

The `for` field keeps a short spike from firing the alert. The fields `labels` and `annotations` add data to the alert, such as a severity or a text for a person. Prometheus also exposes each pending or firing alert as the series `ALERTS`, with the labels `alertname` and `alertstate`.

```yaml
groups:
- name: dns-health
  rules:
  - alert: DnsServfailResponses
    expr: sum(rate(coredns_dns_responses_total{rcode="SERVFAIL"}[1m])) > 0
    for: 2m
    labels:
      severity: warning
    annotations:
      summary: CoreDNS is returning SERVFAIL answers
```

Prometheus itself only evaluates the alert. Sending a notification to a person is the job of Alertmanager, a separate program that Prometheus pushes firing alerts to. This playground does not run Alertmanager, so the alert state in Prometheus is what you check.

## Loading a changed rule file

Prometheus reads the rule files at start. To load a change without a restart, send an HTTP POST to the path `/-/reload`. The path only works when Prometheus runs with the flag `--web.enable-lifecycle`, which the playground uses. A ConfigMap that is mounted as a volume is updated by the kubelet after a delay of up to about a minute, so a reload sent right after the change can still read the old file. If the new file has an error, Prometheus keeps the old rules and answers the reload with an error.

A reload that succeeds still does not prove that the new rule is there.

You can read the loaded rules from `/api/v1/rules`. Each rule shows its `health`, which is `ok` when the last evaluation worked, and for alerting rules its `state`.

## Loading a DNS alert in the playground

The example saves a new rule group in the ConfigMap, reloads Prometheus and reads the state. It keeps the existing group.

Show the rule file that is loaded now:

```sh
kubectl -n monitoring get configmap prometheus-rules -o yaml
```

Save this as `dns-rules.yaml`. It keeps the existing group `starfleet-baseline` and adds a new group:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-rules
  namespace: monitoring
data:
  starfleet.yml: |
    groups:
    - name: starfleet-baseline
      rules:
      - record: job:up:count
        expr: count by (job) (up)
    - name: dns-health
      rules:
      - alert: DnsNxdomainExample
        expr: sum(rate(coredns_dns_responses_total{rcode="NXDOMAIN"}[1m])) > 0
        for: 1m
```

The data key `starfleet.yml` matches the file name that Prometheus loads through the `rule_files` pattern. Apply it:

```sh
kubectl apply -f dns-rules.yaml
```

Wait about a minute for the kubelet to refresh the mounted file, then reload Prometheus:

```sh
kubectl -n starfleet exec shuttle -- curl -s -X POST http://prometheus.monitoring.svc.cluster.local:9090/-/reload
```

Then check the result:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/rules
```

Look for the alert name, `"health":"ok"` and the state. The alert is `pending` for the first minute and then `firing`, because `fetcher` produces NXDOMAIN answers all the time. You can also query the alert series:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=ALERTS'
```

You have now closed the loop from a counter in CoreDNS to an alert state in Prometheus. The measurement, the rate and the rule together are the full metrics workflow for network health.

## Common pitfalls

> [!WARNING]
> The `kubectl apply` of a ConfigMap does not reach the running pod at once, and a reload that comes too early loads the old file and still answers success. Always read `/api/v1/rules` after the reload. A rule that is not valid YAML or not valid PromQL stops the whole file from loading. Replacing the ConfigMap data also removes any group you did not copy into the new file.
