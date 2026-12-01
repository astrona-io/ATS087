---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Find The Slowest Request In Jaeger

Solve this question on: `terminal`

The pod `caller` in `starfleet` sends three kinds of request in a loop to the Envoy proxy `edge`: `/status/200`, `/delay/1` and `/delay/3`. The path decides how long the backend `probe` waits before it answers. Users complain that some requests are slow. Both Envoy proxies on the path (`edge` and `backend-proxy`) send their spans to Jaeger in the namespace `monitoring`. Find a slow request through its trace.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-02-01)"
```

The Jaeger query API listens at `http://jaeger.monitoring.svc.cluster.local:16686`, and the pod `shuttle` in `starfleet` has `curl`. Wait a few minutes after the start so that the traces of all three paths exist.

Create the ConfigMap `latency-report` in the namespace `starfleet` with these three keys:

1. `slow-trace-id`: the trace ID of one trace that has a span longer than 2.9 seconds.
2. `slow-path`: the request path of that trace, taken from the span tags.
3. `slowest-service`: the name of the service that owns the longest span of that trace.

The grader reads the trace from Jaeger and compares the values. Do not change any workload. The checks use `jq`, so install it on your machine.
