# Follow A Trace Context Through Two Proxies

The Envoy proxy `edge` in `starfleet-087-020-04-01` forwards requests to `backend-proxy`, and both report spans to Jaeger in `monitoring-087-020-04-01`. The platform team wants proof that a trace context sent by a client stays in one trace through both proxies.

1. From the pod `shuttle`, send one request to `http://edge.starfleet-087-020-04-01.svc.cluster.local:8080/status/200` with the header `traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01`, so that Jaeger holds that trace with spans from `edge` and `backend`.
2. Create the ConfigMap `propagation-report` in `starfleet-087-020-04-01` with the key `trace-id`: the trace ID of that header.
3. Add the key `client-parent-span-id`: the span ID that the `edge` span names as its parent.
4. Add the key `trace-flags`: the flags field of the header.

Constraints: change no workload and no configuration; the only new object is the ConfigMap `propagation-report`.
