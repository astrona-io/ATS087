---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Follow A Trace Context Through Two Proxies: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-04-01)"
```

## Step 1: Send the request

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' http://edge.starfleet.svc.cluster.local:8080/status/200
```

## Step 2: Check the trace

Wait a few seconds, because spans are exported in batches, then fetch the trace:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/5b8aa5a2d2c872e8321cf37308d69df2
```

The trace has spans for `edge` and `backend-proxy`. The span of `edge` has a reference to the span ID `051581bf3cb55c13`.

## Step 3: Save the report

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: propagation-report
  namespace: starfleet
data:
  trace-id: 5b8aa5a2d2c872e8321cf37308d69df2
  client-parent-span-id: 051581bf3cb55c13
  trace-flags: '01'
```

Save this as `propagation-report.yaml` and apply it:

```sh
kubectl apply -f propagation-report.yaml
```

Submit with `astrona submit -c sections/section-020/module-04/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-020-04-01`.

## Common pitfalls

> [!WARNING]
> Quote `01` in YAML, or it can be read as the number 1. Send the request before you submit, or Jaeger has no trace with the ID.
