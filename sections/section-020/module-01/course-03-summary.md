---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Summary

A span records one unit of work with a start time, a duration, tags, a span ID and a parent span ID. All spans of one request share a trace ID, and the parent links form a tree in which the outer span contains the inner ones.

## What you learned

The trace context moves between hops in the W3C `traceparent` header. It has four fields: the version, the 32-character trace ID, the 16-character parent span ID and the flags. A proxy that receives the header joins the trace, and a proxy that does not receive it starts a new trace. A client can choose the trace ID to find the trace later.

Envoy creates spans for the requests it forwards, using the `envoy.tracers.opentelemetry` provider, and exports them over OTLP on port 4317. Envoy reads the tracing configuration at start, so a change needs a restart. Jaeger stores the spans and answers on port 16686. The path `/api/services` lists services and `/api/traces/<trace-id>` returns one trace, with durations in microseconds and service names in the `processes` map.

- A span has a duration that includes the time of its children.
- The outermost span is always the longest, so compare parent and child to find the slow hop.
- Spans reach the backend in batches, so a new trace can take a few seconds to appear.
- An in-memory store loses all traces when the pod restarts.

<!-- astrona:playground:destroy -->
