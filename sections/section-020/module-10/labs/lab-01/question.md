---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Find A Trace By Its Trace ID

Solve this question on: `terminal`

A request to the `probe` web server in `starfleet` passes through two Envoy proxies: `edge` and then `backend-proxy`. Both proxies report their spans to Jaeger in the namespace `monitoring`. The platform team wants to see how one request travels through them. You choose the trace ID, so you can find the trace again.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-01-01)"
```

The pod `shuttle` in `starfleet` has `curl`. Send one request from it to `http://edge.starfleet.svc.cluster.local:8080/delay/1` with the HTTP header `traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01`. The path `/delay/1` makes `probe` wait one second before it answers. The Jaeger query API listens at `http://jaeger.monitoring.svc.cluster.local:16686`.

Create the ConfigMap `trace-report` in the namespace `starfleet` with these three keys:

1. `services`: the names of the services that have a span in the trace `4bf92f3577b34da6a3ce929d0e0e4736`, sorted alphabetically and separated by commas without spaces.
2. `span-count`: the number of spans in that trace.
3. `longest-service`: the name of the service that owns the span with the longest duration.

The grader reads the same trace from Jaeger and compares the values. Do not change any workload. The checks use `jq`, so install it on your machine.
