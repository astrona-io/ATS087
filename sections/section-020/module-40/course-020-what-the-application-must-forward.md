# What The Application Must Forward

A proxy sees every request that passes through it. What it cannot see is cause and effect inside an application: it does not know that the request an application sends was caused by the request the application received. That gap is where most real traces break.

On this page, you learn why the application must forward the context, what it must copy, and why proxies in a chain do not need any help. Then you check the parent of each span in a real trace.

## The gap in the middle

Take a chain where a client calls service A, and service A calls service B to answer. The proxy in front of A receives the first request and creates a span with the context from the client. Service A then opens a new connection to B. The proxy next to A sees this as a new request with no context, so it starts a new trace with a new trace ID.

The result is two traces that belong together but have no link. The trace of the client ends at A, and a second trace starts at A. The delay of B does not show in the first trace.

![Diagram: the client request reaches service A with traceparent; A calls B without copying the header, so the proxy starts a new trace and the chain splits into trace 1 and trace 2](images/broken-chain.svg)

The drawing shows the split: the request with the context ends at A, and the call to B begins a trace of its own.

## What to copy

The fix is in the application code or in its tracing library. An application must copy the context headers from the incoming request to every outgoing request that it causes. The usual list is:

- `traceparent`;
- `tracestate`;
- `baggage`;
- `x-request-id`;
- the B3 headers, when the system uses them.

The OpenTelemetry libraries do this copying when they are set up for the language of the application. Adding such a library to an application is called instrumentation.

## Proxies that start spans

An Envoy proxy that has tracing turned on creates its own span for every request. It writes a new parent span ID into the outgoing `traceparent` header, so the next hop links to the span of the proxy. In the playground, `edge` calls `backend-proxy`, and the span of `backend-proxy` has the span of `edge` as its parent. No application code is needed there, because the proxy forwards the request itself.

You can check this chain. Send a request with a known trace ID:

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' http://edge.starfleet.svc.cluster.local:8080/status/200
```

Wait a few seconds and fetch the trace. In the JSON from Jaeger, each span has a `references` list with the field `spanID` of its parent:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/5b8aa5a2d2c872e8321cf37308d69df2
```

The span of `edge` points to the span ID that you sent. The span of `backend-proxy` points to the span of `edge`. The chain is complete because each proxy forwards the request itself.

You now know the one place where traces break in real systems. The open question is what happens when two hops do forward the context, but in different formats.

## Common pitfalls

> [!WARNING]
> A new trace for each service is the main sign that an application does not forward the headers. Do not fix it in the proxy. A proxy cannot know which outgoing request belongs to which incoming one.
