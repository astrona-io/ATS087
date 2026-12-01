---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Add A Severity Label And A Duration To A Latency Alert: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-04-01)"
```

## Step 1: Test the expression

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=histogram_quantile(0.95, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m]))) > 0.5'
```

The result is empty when the answer time is below 0.5 seconds. That is correct. The goal is that the syntax works.

## Step 2: Add the rule group

Save this as `prometheus-rules.yaml`:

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
    - name: dns-latency
      rules:
      - alert: DnsSlowAnswers
        expr: histogram_quantile(0.95, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m]))) > 0.5
        for: 2m
        labels:
          severity: page
        annotations:
          summary: The 95th percentile of DNS answers is above 0.5 seconds
```

Apply it:

```sh
kubectl apply -f prometheus-rules.yaml
```

## Step 3: Reload Prometheus

```sh
kubectl -n starfleet exec shuttle -- curl -s -X POST http://prometheus.monitoring.svc.cluster.local:9090/-/reload
```

Check the loaded rule. If it is missing, wait 30 seconds for the kubelet to update the volume and send the reload again:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/rules
```

Submit with `astrona submit -c sections/section-010/module-40/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-010-04-01`.

## Common pitfalls

> [!WARNING]
> The ConfigMap change alone does nothing until Prometheus reloads. Keep the indentation under `starfleet.yml: |`, and keep the baseline group, because the replacement of the file removes anything you leave out.
