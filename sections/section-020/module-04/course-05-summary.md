---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Summary

The `traceparent` header carries the version, the trace ID, the parent span ID and the flags of a request. The last bit of the flags is the sampled flag. The `tracestate` header carries vendor data and the `baggage` header carries application values, so no secret belongs in it.

A proxy continues the trace for the requests that pass through it, and it sets its own span as the parent of the next hop. It cannot connect a request that an application receives with the requests that the application sends. The application, or its OpenTelemetry library, must copy the context headers. When it does not, the trace splits into separate traces.

B3 is an older format with its own headers. Services that read different formats do not understand each other, so the propagators of every service must overlap. Envoy takes the tracing provider and the sampling percentage from its `tracing` block, and Istio sets them with the `Telemetry` resource.

A broken trace has a shape: one span, two traces for one request, no trace, or a missing parent. A request with a known trace ID finds the first service that is missing.

- `traceparent` has the form version, trace ID, parent span ID, flags.
- Flags `00` mean not sampled, and `01` mean sampled.
- Applications must forward `traceparent`, `tracestate`, `baggage` and `x-request-id`.

<!-- astrona:playground:destroy -->
