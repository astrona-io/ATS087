---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# What The Application Must Forward

A proxy sees every request that passes through it. It does not know that the request that an application sends was caused by the request that the application received. This part explains why the application must forward the context, and what happens when it does not.

## The gap in the middle

Take a chain: a client calls service A, and service A calls service B to answer. The proxy in front of A receives the first request and creates a span with the context from the client. Service A then opens a new connection to B. The proxy next to A sees this as a new request with no context. It starts a new trace with a new trace ID.

The result is two traces that belong together but have no link. The trace of the client ends at A, and a second trace starts at A. The delay of B does not show in the first trace.

## What to copy

The fix is in the application code or in its tracing library. An application must copy the context headers from the incoming request to every outgoing request that it causes. The usual list is `traceparent`, `tracestate`, `baggage`, `x-request-id`, and the B3 headers when the system uses them. The OpenTelemetry libraries do this when they are set up for the language of the application. This is called instrumentation.

## Proxies that start spans

An Envoy proxy that has tracing on creates its own span for every request. It sets a new parent span ID in the outgoing `traceparent` header, so the next hop links to the span of the proxy. In the playground, `edge` calls `backend-proxy`, and the span of `backend-proxy` has the span of `edge` as its parent. No application code is needed there, because the proxy forwards the request itself.

## Try it

<!-- astrona:playground:renew -->

Send a request and fetch its trace by ID, using the commands of the first part. Then compare the parent of each span. In the JSON from Jaeger, each span has a `references` list with the field `spanID` of its parent:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/5b8aa5a2d2c872e8321cf37308d69df2
```

The span of `edge` points to the span ID that you sent. The span of `backend-proxy` points to the span of `edge`. The chain is complete because each proxy forwards the request itself.

You now know the one place where traces break in real systems. The next part covers formats that differ.

## Common pitfalls

> [!WARNING]
> A new trace for each service is the main sign that an application does not forward the headers. Do not fix it in the proxy. A proxy cannot know which outgoing request belongs to which incoming one.
