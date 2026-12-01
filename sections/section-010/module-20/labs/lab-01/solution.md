# Alert On DNS Failures With A Prometheus Rule — Solution

You solve this lab with one ConfigMap change and a reload of Prometheus. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the current rule file and the rules that Prometheus has loaded:

```sh
kubectl -n monitoring-087-010-02-01 get configmap prometheus-rules -o yaml
kubectl -n starfleet-087-010-02-01 exec shuttle -- curl -s http://prometheus.monitoring-087-010-02-01.svc.cluster.local:9090/api/v1/rules
```

Prometheus has one group, `starfleet-baseline`, with the recording rule `job:up:count`.

Before you write the rule, run its expression as a query. A rule whose expression fails is hard to debug, and a query shows the value at once:

```sh
kubectl -n starfleet-087-010-02-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-02-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum(rate(coredns_dns_responses_total{rcode="NXDOMAIN"}[1m]))'
```

The value is greater than 0 while `fetcher` runs, because every loop asks for a name that does not exist.

## Step 2: add the alert group (checks `alert-rule-loaded`, `alert-uses-nxdomain-metric` and `alert-is-active`)

An alerting rule has a name (`alert`), an expression (`expr`) and a duration (`for`). The alert is `pending` while the expression has been true for less than the duration, and `firing` after that. Keep the existing group in the file, because the ConfigMap replaces the whole rule file.

Save this as `configmap-prometheus-rules.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-rules
  namespace: monitoring-087-010-02-01
data:
  starfleet.yml: |
    groups:
    - name: starfleet-baseline
      rules:
      - record: job:up:count
        expr: count by (job) (up)
    - name: dns-health
      rules:
      - alert: DnsNxdomainResponses
        expr: sum(rate(coredns_dns_responses_total{rcode="NXDOMAIN"}[1m])) > 0
        for: 1m
```

Apply it:

```sh
kubectl apply -f configmap-prometheus-rules.yaml
```

## Step 3: reload Prometheus (check `alert-rule-loaded`)

The kubelet copies a changed ConfigMap into the pod volume after a short delay, usually under a minute. Prometheus reads its rule files only when it starts or reloads. Send the reload request from `shuttle`:

```sh
kubectl -n starfleet-087-010-02-01 exec shuttle -- curl -s -X POST http://prometheus.monitoring-087-010-02-01.svc.cluster.local:9090/-/reload
```

Then list the loaded rules:

```sh
kubectl -n starfleet-087-010-02-01 exec shuttle -- curl -s http://prometheus.monitoring-087-010-02-01.svc.cluster.local:9090/api/v1/rules
```

The **Prometheus** browser tab shows the same list on its **Alerts** and **Rules** pages. If the new rule is missing, the volume has not updated yet: wait 30 seconds and send the reload request again.

## Step 4: test the alert (check `alert-is-active`)

Prometheus evaluates the rules every 15 seconds. Ask for the alert series:

```sh
kubectl -n starfleet-087-010-02-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-02-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=ALERTS{alertname="DnsNxdomainResponses"}'
```

The answer has the label `alertstate` with the value `pending`. After one more minute it changes to `firing`.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> A changed ConfigMap alone does not change what Prometheus evaluates; it must reload.
>
> An expression with a syntax error makes the whole reload fail, and Prometheus keeps the old rules. Test the expression as a query first.
>
> The rule file under `starfleet.yml: |` must keep its indentation, and it must still contain the group `starfleet-baseline`.
