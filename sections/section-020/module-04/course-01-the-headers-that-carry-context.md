---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# The Headers That Carry Context

A request that crosses four services creates four spans, and the back end must know that they belong together. The only link is data that travels inside the requests. This part explains the three HTTP headers that carry it.

## traceparent

The W3C Trace Context standard defines the `traceparent` header. It has four fields, separated by dashes: the version, the trace ID, the parent span ID and the flags. For example, `00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01` means version `00`, a 16-byte trace ID in 32 hex characters, the 8-byte ID of the calling span in 16 hex characters, and the flags `01`. The last bit of the flags is the sampled flag: `01` means that the trace is recorded, and `00` means that it is not.

## tracestate

The `tracestate` header carries extra data for one vendor, as a list of `key=value` pairs. A tracing system can add its own values and pass the rest on. Most services only copy it.

## baggage

The `baggage` header is separate from tracing. It carries application values, such as a customer tier, to every service in the request path. A service can read the values and add them to its own spans. Because every hop sends the header on, do not put secrets in it.

## Try it

<!-- astrona:playground:renew -->

Send a request with a known trace ID:

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' http://edge.starfleet.svc.cluster.local:8080/status/200
```

Fetch the trace from Jaeger a few seconds later:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/5b8aa5a2d2c872e8321cf37308d69df2
```

The spans of `edge` and `backend-proxy` carry the trace ID that you sent. The span of `edge` has a reference to the parent span ID `051581bf3cb55c13` from your header.

You now know what the context looks like on the wire. The next question is who is responsible for passing it on.

## Common pitfalls

> [!WARNING]
> A trace ID must be 32 hex characters and not all zeros, and the span ID must be 16 hex characters and not all zeros. A header that breaks these rules is ignored, and the proxy starts a new trace.
