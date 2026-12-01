# The Headers That Carry Context

A request that crosses four services creates four spans, and the backend must know that they belong together. The only link between them is data that travels inside the requests themselves.

On this page, you learn the three HTTP headers that carry this data and what each field means. Then you send a request with a trace ID that you chose and find it again in Jaeger.

## The traceparent header

The W3C Trace Context standard defines the `traceparent` header. It has four fields, separated by dashes:

- the version, `00` today;
- the trace ID, 16 bytes written as 32 hexadecimal characters;
- the parent span ID, the 8-byte ID of the calling span written as 16 hexadecimal characters;
- the flags, 1 byte written as 2 hexadecimal characters.

For example, `00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01` has version `00`, trace ID `5b8aa5a2d2c872e8321cf37308d69df2`, parent span ID `051581bf3cb55c13` and flags `01`. The last bit of the flags is the sampled flag. `01` means that the trace is recorded, and `00` means that it is not.

![Diagram: the request from shuttle to edge carries traceparent with the parent span ID 051581bf3cb55c13; edge creates its own span and sends a new traceparent to backend-proxy with the same trace ID and the span ID of edge as parent](images/context-hops.svg)

The drawing shows that the trace ID stays the same at every hop, while the parent span ID changes to the span of the hop that sent the request.

## The tracestate header

The `tracestate` header carries extra data for one tracing vendor, as a list of `key=value` pairs. A tracing system can add its own values and pass the rest on. Most services only copy it unchanged.

## The baggage header

The `baggage` header is separate from tracing. It carries application values, such as a customer tier, to every service in the request path. A service can read the values and add them to its own spans. Because every hop sends the header on, and some hops may call outside services, never put secrets in it.

## A trace ID you chose

Now see the header at work. Send a request to `edge` with a `traceparent` header that you wrote yourself:

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' http://edge.starfleet.svc.cluster.local:8080/status/200
```

Spans are exported in batches, so wait a few seconds. Then fetch the trace from Jaeger by its ID:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/5b8aa5a2d2c872e8321cf37308d69df2
```

The spans of `edge` and `backend-proxy` carry the trace ID that you sent. The span of `edge` has a reference to the parent span ID `051581bf3cb55c13` from your header. In the Jaeger tab of the browser, you can paste the trace ID into the search field at the top to see the same trace as a timeline.

You now know what the context looks like on the wire. The open question is who is responsible for passing it on at each hop.

## Common pitfalls

> [!WARNING]
> A trace ID must be 32 hex characters and not all zeros, and the span ID must be 16 hex characters and not all zeros. A header that breaks these rules is ignored, and the proxy starts a new trace.
