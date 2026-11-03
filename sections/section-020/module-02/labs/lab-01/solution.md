---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Find The Slowest Request In Jaeger: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-02-01)"
```

## Step 1: Search for slow traces

The Jaeger search API filters traces by service and by minimum duration. The values `2500ms` and `1h` are a duration and a look-back window. The command saves the result in a file that you read with `jq`.

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/traces \
  --data-urlencode service=edge --data-urlencode minDuration=2500ms \
  --data-urlencode lookback=1h --data-urlencode limit=5 > slow.json
jq -r '.data[0].traceID' slow.json
```

The first value is the trace ID. Every trace in this result belongs to the path `/delay/3`, because the backend waits three seconds there.

## Step 2: Read the path and the longest span

The span tags of an Envoy span hold the request URL. The next filters print the tags that contain the path, and the service with the longest span.

```sh
jq -r '.data[0].spans[].tags[] | select(.value | tostring | contains("/delay/")) | .value' slow.json
jq -r '.data[0] as $trace | $trace.spans | max_by(.duration) | $trace.processes[.processID].serviceName' slow.json
```

The `edge` span wraps the whole request, so it is the longest. The `backend-proxy` span starts later and ends earlier.

## Step 3: Save the report

Replace the three placeholders with the values from the filters. The path value is `/delay/3`. Save this as `latency-report.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: latency-report
  namespace: starfleet
data:
  slow-trace-id: <TRACE_ID>
  slow-path: /delay/3
  slowest-service: <SERVICE>
```

Apply it:

```sh
kubectl apply -f latency-report.yaml
```

Submit with `astrona submit -c sections/section-020/module-02/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-020-02-01`.

## Common pitfalls

> [!WARNING]
> Duration filters use units: `2500ms` or `2.5s`, never a bare number. If the search returns an empty list, the `caller` pod has not sent a `/delay/3` request since the start, or the look-back window is too short. A parent span is always at least as long as its children, so the longest span alone does not show where the time is spent.
