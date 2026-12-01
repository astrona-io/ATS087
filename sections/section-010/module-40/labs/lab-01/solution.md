# Add A Severity Label And A Duration To A Latency Alert — Solution

You solve this lab with one ConfigMap change and a reload of Prometheus. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the current rule file and the loaded rules:

```sh
kubectl -n monitoring-087-010-04-01 get configmap prometheus-rules -o yaml
kubectl -n starfleet-087-010-04-01 exec shuttle -- curl -s http://prometheus.monitoring-087-010-04-01.svc.cluster.local:9090/api/v1/rules
```

Then test the latency expression as a query. CoreDNS keeps the request duration as a histogram: one counter per bucket, with the upper limit of the bucket in the label `le`. `histogram_quantile` estimates a percentile from the rates of the buckets, so the sum must keep `le`:

```sh
kubectl -n starfleet-087-010-04-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-04-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=histogram_quantile(0.95, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m])))'
```

The value is the 95th percentile in seconds, far below 0.5 on this quiet cluster.

## Step 2: add the alert group (checks `alert-rule-loaded`, `alert-uses-quantile-of-dns-duration` and `alert-has-severity-and-duration`)

`for: 2m` keeps the alert `pending` until the expression has been true for 2 minutes, so a short spike does not page anyone. Alertmanager routes alerts by their labels, so `severity: page` is what sends this one to the on-call team. Keep the existing group, because the ConfigMap replaces the whole rule file.

Save this as `configmap-prometheus-rules.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-rules
  namespace: monitoring-087-010-04-01
data:
  starfleet.yml: |
    groups:
    - name: starfleet-baseline
      rules:
      - record: job:up:count
        expr: count by (job) (up)
    - name: dns-latency
      rules:
      - alert: DnsSlowAnswers
        expr: histogram_quantile(0.95, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m]))) > 0.5
        for: 2m
        labels:
          severity: page
```

Apply it:

```sh
kubectl apply -f configmap-prometheus-rules.yaml
```

## Step 3: reload Prometheus (check `alert-rule-loaded`)

The kubelet copies a changed ConfigMap into the pod volume after a short delay, usually under a minute. Prometheus reads its rule files only when it starts or reloads. Send the reload request from `shuttle`:

```sh
kubectl -n starfleet-087-010-04-01 exec shuttle -- curl -s -X POST http://prometheus.monitoring-087-010-04-01.svc.cluster.local:9090/-/reload
```

Then list the loaded rules:

```sh
kubectl -n starfleet-087-010-04-01 exec shuttle -- curl -s http://prometheus.monitoring-087-010-04-01.svc.cluster.local:9090/api/v1/rules
```

The **Prometheus** browser tab shows the same list on its **Alerts** and **Rules** pages. If the new rule is missing, the volume has not updated yet: wait 30 seconds and send the reload request again.

## Step 4: test the rule (check `alert-has-severity-and-duration`)

In the answer of `/api/v1/rules`, the rule `DnsSlowAnswers` has `"health":"ok"`, `"duration":120` and the label `"severity":"page"`. Its state stays `inactive`, because the DNS answers are fast.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> `sum by (pod)` or a plain `sum` drops the label `le`, and `histogram_quantile` then returns no value. Keep `le` in the sum.
>
> `0.95` is the 95th percentile; `95` is not a valid quantile.
>
> A changed ConfigMap alone does not change what Prometheus evaluates; it must reload. The rule file must still contain the group `starfleet-baseline`.
