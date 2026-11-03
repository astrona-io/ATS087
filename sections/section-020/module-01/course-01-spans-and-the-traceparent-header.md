---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Spans And The Traceparent Header

A single request in a cluster can cross a client, an ingress proxy, a sidecar proxy and an application. Every one of them could be the slow one. To tell, you need one record per hop, and a way to know that the records belong to the same request. This part explains the data model that does that.

## Spans and traces

A span is the record of one unit of work with a start time and a duration. It has these main fields:

- A trace ID, which identifies the whole request.
- A span ID, which identifies this span.
- A parent span ID, which names the span that caused this one. The first span of a trace has none.
- A name, such as `ingress` or `GET /delay/1`.
- A start time and a duration.
- Tags, which are key and value pairs such as the HTTP method or the response status code.

A trace is the set of all spans that share one trace ID. The parent links turn the set into a tree. The root span covers the whole request, and its children cover the parts of it. A span that was caused by another service is a child of the span that made the call, so the tree shows which service waited for which.

```mermaid
flowchart TD
  R["edge span: whole request"] --> B["backend span: forwarded request"]
  B --> P["upstream time at probe"]
```

The diagram shows that the outer span is always at least as long as the span it contains, because it waits for it.

## Context propagation

Two services cannot share a span through memory, so the trace context is carried in the request itself. The standard for this is W3C Trace Context, which defines the HTTP header `traceparent`. Its value has four fields separated by hyphens:

```text
00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
```

- `00` is the version of the format.
- `4bf92f3577b34da6a3ce929d0e0e4736` is the trace ID, 32 hexadecimal characters.
- `00f067aa0ba902b7` is the parent span ID, 16 hexadecimal characters. It is the span ID of the caller.
- `01` holds the trace flags. The lowest bit is the sampled flag: 1 means that the caller records this trace.

A service that receives the header keeps the trace ID, creates a new span whose parent is the received parent span ID, and sends a new `traceparent` with its own span ID to the next service. A service that receives no header starts a new trace with a random trace ID. This is why a proxy has to forward the header on every hop and why a service that drops it breaks the trace into two traces.

A client can also choose the trace ID. That is useful for testing, because you can find the trace again by a value you know. The flags field is only a hint to the next service: a service may still apply its own sampling rule, which decides whether a trace is recorded at all.

## Spans from a proxy

Envoy can create spans for the requests it forwards, without any change to the application behind it. It reads the incoming `traceparent`, creates a span for the request, adds the tags for the method, the path and the response code, and forwards a new `traceparent` upstream. Each Envoy reports its spans under a service name that you set in the tracing configuration. In this playground the first proxy reports as `edge` and the second as `backend`. The application `probe` does not create spans itself, so its time is visible only as the part of the `backend` span that is spent waiting for it.

A proxy span is a view from the outside, so it has a limit. The proxy measures the time from the first byte of the request to the last byte of the answer, and it cannot separate the time the application needed from the time the network needed between the two.

Because a proxy sees the request from the outside, a proxy span has a limit. It shows how long the call took, but not what the application did during that time.

## Try it

Look at the headers that reach the web server. The `probe` application has a path that echoes the request headers.

<!-- astrona:playground:renew -->

Send a request through both proxies with a trace ID that you choose:

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -w '%{http_code}\n' \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  http://edge.starfleet.svc.cluster.local:8080/delay/1
```

The request waits about one second and the command prints the status code. Now ask the backend for its headers on the echo path of podinfo to see what the second proxy forwarded:

```sh
kubectl -n starfleet exec shuttle -- curl -s \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  http://edge.starfleet.svc.cluster.local:8080/headers
```

Look for the `Traceparent` header in the answer. Compare its trace ID with the one you sent, and compare its parent span ID with the one you sent. The trace ID should be the same, and the parent span ID should differ, because the proxy creates its own span and passes its own span ID on.

Send the same request without the header:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://edge.starfleet.svc.cluster.local:8080/headers
```

Check whether the answer contains a `Traceparent` header and compare its trace ID with the fixed one. If the proxy sampled the request, it started a new trace with its own random trace ID, which is not the fixed one. Whether the header is present depends on the sampling decision, which the next module explains. You now know how the context moves between hops. The spans themselves still have to reach a backend that stores them, which is the subject of the next part.

## Common pitfalls

> [!WARNING]
> A trace ID must be 32 hexadecimal characters and must not be all zeros, and the parent span ID must be 16 hexadecimal characters. A header that does not follow this format is ignored and the proxy starts a new trace, which is easy to miss. If the sampled flag is `00` the caller asks not to record the trace, and some systems then record nothing.
