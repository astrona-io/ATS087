# Spans And The Traceparent Header

One request in a cluster can cross a client, an ingress proxy, a sidecar proxy and an application. Any one of them could be the slow one. To find it, you need one record for each hop, and a way to know that all these records belong to the same request.

On this page, you learn the data model that solves this. You see what a span is, how spans form a trace, and how the `traceparent` header links the hops. Then you send a request with a trace ID that you choose, and watch a proxy pass it on.

## Spans and traces

A span is the record of one unit of work, for example one proxy forwarding one request. It has these main fields:

- a trace ID, which identifies the whole request;
- a span ID, which identifies this span;
- a parent span ID, which names the span that caused this one (the first span of a trace has none);
- a name, such as `ingress` or `GET /delay/1`;
- a start time and a duration;
- tags, which are key and value pairs, such as the HTTP method or the response status code.

A trace is the set of all spans that share one trace ID. The parent links turn this set into a tree. The root span covers the whole request, and its child spans cover parts of it. When one service calls another, the span of the called service is a child of the span that made the call. So the tree shows which service waited for which.

![Diagram: the edge span contains the backend span, which contains the time spent waiting for probe](images/span-tree.svg)

The drawing shows the spans of one request in the playground. The outer span is always at least as long as the span inside it, because it waits for it.

## Context propagation

Two services cannot share a span in memory, so the request itself must carry the trace context. Passing the context on from hop to hop is called context propagation. The common standard for it is W3C Trace Context, which defines the HTTP header `traceparent`. Its value has four fields, split by hyphens:

```text
00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
```

- `00` is the version of the format.
- `4bf92f3577b34da6a3ce929d0e0e4736` is the trace ID: 32 hexadecimal characters.
- `00f067aa0ba902b7` is the parent span ID: 16 hexadecimal characters. It is the span ID of the caller.
- `01` holds the trace flags. The lowest bit is the sampled flag: `1` means that the caller records this trace.

A service that receives the header keeps the trace ID. It creates a new span whose parent is the parent span ID it received. Then it sends a new `traceparent` header, with its own span ID, to the next service. A service that receives no header starts a new trace with a random trace ID.

This is why every hop must forward the header. If one service drops it, the request splits into two separate traces, and you can no longer follow it end to end.

A client can also choose the trace ID itself. This is useful for testing, because you can find the trace again by a value you know. The flags field is only a hint to the next service. The next service may still apply its own sampling rule, which decides whether the trace is recorded at all.

## Spans from a proxy

Envoy can create spans for the requests it forwards, with no change to the application behind it. Envoy reads the incoming `traceparent` header and creates a span for the request. It adds tags for the method, the path and the response code, and it forwards a new `traceparent` header upstream.

Each Envoy reports its spans under a service name that you set in its tracing configuration. In this playground, the first proxy reports as `edge` and the second as `backend`. The `probe` application creates no spans itself. Its time shows up only as the part of the `backend` span that Envoy spends waiting for the answer.

A proxy span is a view from the outside, so it has a limit. Envoy measures the time from the first byte of the request to the last byte of the response. It cannot split that time into the time the application needed and the time the network needed.

Now watch this happen in the playground. Send a request through both proxies, with a trace ID that you choose. The `/delay/1` path makes `probe` wait one second before it answers:

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -w '%{http_code}\n' \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  http://edge.starfleet.svc.cluster.local:8080/delay/1
```

The command waits about one second and prints the status code. To see what the proxies forwarded, use the `/headers` path of podinfo. It answers with the request headers that reached `probe`:

```sh
kubectl -n starfleet exec shuttle -- curl -s \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  http://edge.starfleet.svc.cluster.local:8080/headers
```

Find the `Traceparent` header in the answer and compare it with the one you sent. The trace ID should be the same. The parent span ID should be different, because the proxies created their own spans and passed their own span IDs on.

Now send the same request without the header:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://edge.starfleet.svc.cluster.local:8080/headers
```

Check whether the answer has a `Traceparent` header, and compare its trace ID with the fixed one. If the proxy sampled the request, it started a new trace with a random trace ID. Whether the header is there at all depends on the sampling decision of the proxy.

You now know how the trace context moves from hop to hop. The spans themselves still have to reach a backend that stores them, so that you can read them later.

## Common pitfalls

> [!WARNING]
> A trace ID must be 32 hexadecimal characters and must not be all zeros, and a parent span ID must be 16 hexadecimal characters. If the header breaks this format, the proxy ignores it and quietly starts a new trace. If the sampled flag is `00`, the caller asks not to record the trace, and some systems then record nothing at all.
