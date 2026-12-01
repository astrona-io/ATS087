# Summary

A span records one unit of work. It has a trace ID, a span ID, a parent span ID, a name, a start time, a duration and tags. All spans of one request share a trace ID. The parent links form a tree, in which an outer span contains the spans below it.

The trace context moves from hop to hop in the W3C `traceparent` header. The header has four fields: the version, the 32-character trace ID, the 16-character parent span ID and the flags. A proxy that receives the header joins the trace. A proxy that receives no header starts a new trace. A client can choose the trace ID, so that it can find the trace again later.

Envoy creates spans for the requests it forwards with the `envoy.tracers.opentelemetry` provider, and exports them over OTLP to port 4317. Envoy reads its tracing configuration at start, so a change needs a restart of the proxy. Jaeger stores the spans and answers on port 16686. The path `/api/v3/services` lists the services, and `/api/traces/<trace-id>` returns one trace, with durations in microseconds and service names in the `processes` map.

Key facts to remember:

- A span's duration includes the time of its child spans.
- The outermost span is always the longest, so compare a parent with its child to find the slow hop.
- Spans reach the backend in batches, so a new trace can take a few seconds to appear.
- An in-memory store loses all traces when the pod restarts.

<!-- astrona:playground:destroy -->
