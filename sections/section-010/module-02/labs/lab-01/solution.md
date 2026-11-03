---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Alert On DNS Failures With A Prometheus Rule: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-02-01)"
```

## Step 1: Test the expression first

A rule that never runs correctly is hard to debug, so run the expression as a query before you put it in a rule. The query below sums the NXDOMAIN rate of all CoreDNS pods.

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum(rate(coredns_dns_responses_total{rcode="NXDOMAIN"}[1m]))'
```

The value is greater than 0 while `fetcher` runs, because every loop sends queries for a name that does not exist.

## Step 2: Add the rule group

Save this as `prometheus-rules.yaml`. It keeps the baseline group and adds the `dns-health` group.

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
      - alert: DnsNxdomainResponses
        expr: sum(rate(coredns_dns_responses_total{rcode="NXDOMAIN"}[1m])) > 0
        for: 1m
        labels:
          severity: warning
        annotations:
          summary: The cluster DNS server returns NXDOMAIN answers
```

Apply it:

```sh
kubectl apply -f prometheus-rules.yaml
```

## Step 3: Reload Prometheus

The kubelet copies a changed ConfigMap into the pod volume after a short delay, usually under a minute. Prometheus reads the files only when it reloads. Send the reload request from `shuttle`:

```sh
kubectl -n starfleet exec shuttle -- curl -s -X POST http://prometheus.monitoring.svc.cluster.local:9090/-/reload
```

Then check that Prometheus loaded the rule and that it is healthy:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/rules
```

Look for `DnsNxdomainResponses` and `"health":"ok"`. If the rule is missing, the volume has not updated yet: wait 30 seconds and send the reload request again. After one more minute the alert state changes from `pending` to `firing`.

Submit with `astrona submit -c sections/section-010/module-02/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-010-02-01`.

## Common pitfalls

> [!WARNING]
> Changing the ConfigMap alone does not change what Prometheus evaluates. It must reload. An expression with a syntax error makes the whole reload fail and Prometheus keeps the old rules, so test the expression as a query first. The YAML under `starfleet.yml: |` must keep its indentation.
