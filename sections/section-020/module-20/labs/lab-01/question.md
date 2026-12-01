# Find The Slowest Request In Jaeger

The pod `caller` in `starfleet-087-020-02-01` sends `/status/200`, `/delay/1` and `/delay/3` in a loop through the Envoy proxies `edge` and `backend-proxy`, which report spans to Jaeger in `monitoring-087-020-02-01`. Users complain that some requests are slow; find one slow request through its trace.

1. Create the ConfigMap `latency-report` in `starfleet-087-020-02-01` with the key `slow-trace-id`: the trace ID of a trace in Jaeger that has a span of 2.9 seconds or longer.
2. Add the key `slow-path`: the request path of that trace, taken from its span attributes.
3. Add the key `slowest-service`: the service that owns the longest span of that trace.

Constraints: change no workload and no configuration; the only new object is the ConfigMap `latency-report`.
