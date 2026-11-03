---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Summary

The duration of a span includes its children, so the slow hop is the span with a large own time, which is the duration minus the durations of its direct children. The outermost span is always the longest and is not a diagnosis by itself.

## What you learned

A tracing backend is searched by service, duration and time. In Jaeger the `/api/traces` path accepts `service`, `minDuration`, `maxDuration`, `lookback`, `limit` and `tags`. The tags of a span carry the request path and the status, and their names depend on the tracer, so you print them before you use them. A slow trace that carries the same path every time points to the path and not to the network.

Sampling decides how many requests become traces. In head-based sampling the first service decides and passes the decision in the `traceparent` flags. Envoy sets the rate with `random_sampling`, where 100 records every request and 0 records none. Envoy reads the setting at start, so a changed ConfigMap needs a restart of the pods. A rate of zero looks the same as a broken backend.

- Subtract the child duration from the parent to find the own time.
- Search with `minDuration` on the service you suspect.
- A tag name must be checked on a real span before it is used.
- A change to sampling needs `kubectl rollout restart`.

<!-- astrona:playground:destroy -->
