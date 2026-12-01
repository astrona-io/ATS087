# Summary

The duration of a span includes the time of its children. So the slow hop is the span with a large own time: its duration minus the durations of its direct children. The outermost span is always the longest, so its length alone tells you nothing. When children overlap, use the longest child instead of the sum.

A tracing backend is searched by service, duration and time. In Jaeger 2, the `/api/v3/traces` path accepts `query.serviceName`, a required time window in `query.startTimeMin` and `query.startTimeMax`, `query.durationMin`, `query.durationMax`, `query.searchDepth` and `query.attributes`, and the web interface offers the same search. The tags of a span carry the request path and the status code. Their names depend on the tracer, so print them before you use them. When every slow trace has the same path, the path is the cause, not the network.

Sampling decides how many requests become traces. In head-based sampling, the first service decides and passes the decision on in the flags of the `traceparent` header. Envoy sets the rate with `random_sampling`, where `100` records every request and `0` records none. Envoy reads the setting only at start, so a changed ConfigMap needs a restart of the pods. A rate of zero looks the same as a broken backend.

Key facts to remember:

- Subtract the child duration from the parent to find the own time.
- Search with `query.durationMin` on the service you suspect.
- Check a tag name on a real span before you use it.
- A change to sampling needs `kubectl rollout restart`.
- A count of traces is a count of sampled requests; use metrics for rates.

<!-- astrona:playground:destroy -->
